import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/models/http_adapters.dart';
import 'package:world_weaver/src/models/model_provider.dart';

void main() {
  const schema = <String, Object?>{
    'type': 'object',
    'required': ['intent', 'visibility', 'targets'],
    'properties': {
      'intent': {'type': 'string'},
      'visibility': {
        'type': 'string',
        'enum': ['private', 'public'],
      },
      'targets': {
        'type': 'array',
        'items': {'type': 'string'},
      },
    },
  };

  test('extracts a JSON object from surrounding model prose', () {
    final result = parseJsonObject(
      '结果如下：{"intent":"包含 } 字符","visibility":"public",'
      '"targets":["a"]} 请确认。',
    );

    expect(result['intent'], '包含 } 字符');
    expect(result['targets'], ['a']);
    expect(() => validateJsonSchema(result, schema), returnsNormally);
  });

  test('repairs invalid structured output at most twice', () async {
    final adapter = _FakeAdapter([
      '这不是 JSON',
      '{"intent":"缺少字段"}',
      '{"intent":"推进谈判","visibility":"private","targets":["nation-b"]}',
    ]);
    final result = await adapter.generateStructured(
      const ModelRequest(
        requestId: 'request-1',
        model: 'fake-model',
        systemPrompt: 'submit action',
        messages: [ModelMessage(role: ModelRole.user, content: '行动')],
        responseSchema: schema,
      ),
    );

    expect(result.repairAttempts, 2);
    expect(result.value['intent'], '推进谈判');
    expect(result.usage?.inputTokens, 3);
    expect(result.usage?.outputTokens, 6);
    expect(result.usage?.totalTokens, 9);
    expect(adapter.requests.map((request) => request.requestId), [
      'request-1',
      'request-1.repair.1',
      'request-1.repair.2',
    ]);
    expect(adapter.requests[1].temperature, 0);
    expect(adapter.requests[1].systemPrompt, contains('严禁用 Hello'));
    expect(
      adapter.requests[1].messages.single.content,
      contains('必须符合的 JSON Schema'),
    );
    expect(
      adapter.requests[1].messages.single.content,
      allOf(contains('submit action'), contains('行动')),
    );
  });

  test('fails safely after two unsuccessful repairs', () async {
    final adapter = _FakeAdapter([
      'bad response one',
      'bad response two',
      '{"intent":3,"visibility":"secret","targets":"none"}',
    ]);

    await expectLater(
      adapter.generateStructured(
        const ModelRequest(
          requestId: 'request-2',
          model: 'fake-model',
          systemPrompt: '',
          messages: [],
          responseSchema: schema,
        ),
      ),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('两次修复后仍然无效'),
        ),
      ),
    );
    expect(adapter.requests, hasLength(3));
  });

  test(
    'reports truncated structured output without paid repair retries',
    () async {
      final adapter = _FakeAdapter(
        const ['{"intent":"推进谈判"'],
        finishReasons: const ['length'],
      );

      await expectLater(
        adapter.generateStructured(
          const ModelRequest(
            requestId: 'request-truncated',
            model: 'fake-model',
            systemPrompt: '',
            messages: [],
            responseSchema: schema,
          ),
        ),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('达到长度上限'),
          ),
        ),
      );
      expect(adapter.requests, hasLength(1));
    },
  );

  test(
    'reports temporary server resource exhaustion without repairs',
    () async {
      final adapter = _FakeAdapter(
        const [''],
        finishReasons: const ['insufficient_system_resource'],
      );

      await expectLater(
        adapter.generateStructured(
          const ModelRequest(
            requestId: 'request-resource-exhausted',
            model: 'fake-model',
            systemPrompt: '',
            messages: [],
            responseSchema: schema,
          ),
        ),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('推理资源不足'),
          ),
        ),
      );
      expect(adapter.requests, hasLength(1));
    },
  );

  test('estimates bounded input and maximum output usage', () async {
    final adapter = _FakeAdapter(const []);
    final estimate = await adapter.estimateUsage(
      const ModelRequest(
        requestId: 'estimate',
        model: 'fake-model',
        systemPrompt: '你是主持人',
        messages: [ModelMessage(role: ModelRole.user, content: 'hello world')],
        maxOutputTokens: 500,
      ),
    );

    expect(estimate.inputTokens, greaterThan(4));
    expect(estimate.outputTokens, 500);
    expect(estimate.totalTokens, estimate.inputTokens + estimate.outputTokens);
  });
}

class _FakeAdapter extends HttpModelProviderBase {
  _FakeAdapter(this.responses, {this.finishReasons = const []})
    : super(
        id: 'fake',
        displayName: 'Fake',
        baseUrl: 'https://invalid.example',
        apiKey: null,
      );

  final List<String> responses;
  final List<String?> finishReasons;
  final List<ModelRequest> requests = [];

  @override
  ProviderCapabilities get capabilities =>
      const ProviderCapabilities(structuredOutput: false);

  @override
  ProviderProtocol get protocol => ProviderProtocol.openAiCompatible;

  @override
  Future<List<String>> listModels({String? requestId}) async => const [
    'fake-model',
  ];

  @override
  Stream<ModelDelta> streamText(ModelRequest request) async* {
    requests.add(request);
    final response = responses[requests.length - 1];
    final split = response.length ~/ 2;
    yield ModelDelta(text: response.substring(0, split));
    yield ModelDelta(
      text: response.substring(split),
      done: true,
      finishReason: requests.length <= finishReasons.length
          ? finishReasons[requests.length - 1]
          : null,
      usage: const ModelUsage(inputTokens: 1, outputTokens: 2, totalTokens: 3),
    );
  }
}
