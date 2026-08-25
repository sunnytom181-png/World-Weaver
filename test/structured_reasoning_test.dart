import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/models/model_provider.dart';
import 'package:world_weaver/src/models/structured_reasoning.dart';

void main() {
  const schema = <String, Object?>{
    'type': 'object',
    'required': ['name'],
    'properties': {
      'name': {'type': 'string'},
    },
  };
  const request = ModelRequest(
    requestId: 'structured',
    model: 'reasoning-model',
    systemPrompt: 'create a government',
    messages: [ModelMessage(role: ModelRole.user, content: 'brief')],
    maxOutputTokens: 2000,
    responseSchema: schema,
  );

  test('deep planning separates reasoning from final JSON', () async {
    final delegate = _RecordingAdapter();
    final adapter = StructuredReasoningAdapter(
      delegate: delegate,
      providerKind: 'custom_openai',
      strategy: StructuredReasoningStrategy.deliberate,
    );

    final result = await adapter.generateStructured(request);

    expect(result.value['name'], '北境议会');
    expect(result.usage?.inputTokens, 13);
    expect(result.usage?.outputTokens, 7);
    expect(delegate.plainRequests, hasLength(1));
    expect(delegate.structuredRequests, hasLength(1));
    final planning = delegate.plainRequests.single;
    final finalRequest = delegate.structuredRequests.single;
    expect(planning.requestId, 'structured.plan');
    expect(planning.reasoningMode, ModelReasoningMode.enabled);
    expect(planning.responseSchema, isNull);
    expect(planning.maxOutputTokens, 1000);
    expect(finalRequest.requestId, 'structured.final');
    expect(finalRequest.reasoningMode, ModelReasoningMode.disabled);
    expect(finalRequest.responseSchema, schema);
    expect(finalRequest.messages, hasLength(3));
    expect(finalRequest.messages[1].content, contains('保留边境矛盾'));
    expect(finalRequest.messages.last.role, ModelRole.user);
  });

  test('automatic strategy uses two passes for DeepSeek', () async {
    final delegate = _RecordingAdapter();
    final adapter = StructuredReasoningAdapter(
      delegate: delegate,
      providerKind: 'deepseek',
      strategy: StructuredReasoningStrategy.automatic,
    );

    await adapter.generateStructured(request);

    expect(delegate.plainRequests, hasLength(1));
    expect(delegate.structuredRequests, hasLength(1));
  });

  test('automatic strategy keeps DeepSeek flash on one pass', () async {
    final delegate = _RecordingAdapter();
    final adapter = StructuredReasoningAdapter(
      delegate: delegate,
      providerKind: 'deepseek',
      strategy: StructuredReasoningStrategy.automatic,
    );
    const flashRequest = ModelRequest(
      requestId: 'flash-structured',
      model: 'deepseek-v4-flash',
      systemPrompt: 'create a government',
      messages: [ModelMessage(role: ModelRole.user, content: 'brief')],
      maxOutputTokens: 2000,
      responseSchema: schema,
    );

    await adapter.generateStructured(flashRequest);

    expect(delegate.plainRequests, isEmpty);
    expect(delegate.structuredRequests, hasLength(1));
    expect(delegate.structuredRequests.single.requestId, 'flash-structured');
  });

  test(
    'native reasoning can carry planning when final plan text is empty',
    () async {
      final delegate = _RecordingAdapter(
        planningText: '',
        nativeReasoningText: '先保留边境矛盾，再区分议会内部派系。',
      );
      final adapter = StructuredReasoningAdapter(
        delegate: delegate,
        providerKind: 'deepseek',
        strategy: StructuredReasoningStrategy.automatic,
      );

      await adapter.generateStructured(request);

      expect(
        delegate.structuredRequests.single.messages[1].content,
        contains('先保留边境矛盾'),
      );
    },
  );

  test(
    'automatic strategy keeps native one-pass reasoning elsewhere',
    () async {
      final delegate = _RecordingAdapter();
      final adapter = StructuredReasoningAdapter(
        delegate: delegate,
        providerKind: 'openai',
        strategy: StructuredReasoningStrategy.automatic,
      );

      await adapter.generateStructured(request);

      expect(delegate.plainRequests, isEmpty);
      expect(
        delegate.structuredRequests.single.reasoningMode,
        ModelReasoningMode.automatic,
      );
    },
  );

  test(
    'direct strategy explicitly disables compatible reasoning toggles',
    () async {
      final delegate = _RecordingAdapter();
      final adapter = StructuredReasoningAdapter(
        delegate: delegate,
        providerKind: 'deepseek',
        strategy: StructuredReasoningStrategy.direct,
      );

      await adapter.generateStructured(request);

      expect(delegate.plainRequests, isEmpty);
      expect(
        delegate.structuredRequests.single.reasoningMode,
        ModelReasoningMode.disabled,
      );
      expect(
        delegate.structuredRequests.single.systemPrompt,
        contains('不要展开额外分析'),
      );
    },
  );

  test('strategy settings are backward compatible and round-trip', () {
    expect(
      structuredReasoningStrategyFromSettings(const {'protocol': 'x'}),
      StructuredReasoningStrategy.automatic,
    );
    final saved = settingsWithStructuredReasoningStrategy(
      settings: const {'protocol': 'x'},
      strategy: StructuredReasoningStrategy.deliberate,
    );
    expect(
      structuredReasoningStrategyFromSettings(saved),
      StructuredReasoningStrategy.deliberate,
    );
    expect(saved['protocol'], 'x');
  });
}

class _RecordingAdapter implements ModelProviderAdapter {
  _RecordingAdapter({
    this.planningText = '保留边境矛盾，明确议会内部派系。',
    this.nativeReasoningText = '',
  });

  final String planningText;
  final String nativeReasoningText;
  final List<ModelRequest> plainRequests = [];
  final List<ModelRequest> structuredRequests = [];

  @override
  String get id => 'recording';

  @override
  String get displayName => 'Recording';

  @override
  ProviderProtocol get protocol => ProviderProtocol.openAiCompatible;

  @override
  ProviderCapabilities get capabilities =>
      const ProviderCapabilities(structuredOutput: true);

  @override
  Future<ProviderConnectionResult> testConnection({String? requestId}) async {
    return const ProviderConnectionResult(success: true, message: 'ok');
  }

  @override
  Future<List<String>> listModels({String? requestId}) async {
    return const ['reasoning-model'];
  }

  @override
  Stream<ModelDelta> streamText(ModelRequest request) async* {
    plainRequests.add(request);
    yield ModelDelta(text: planningText, reasoningText: nativeReasoningText);
    yield const ModelDelta(
      done: true,
      usage: ModelUsage(inputTokens: 5, outputTokens: 3, totalTokens: 8),
    );
  }

  @override
  Future<StructuredModelResult> generateStructured(ModelRequest request) async {
    structuredRequests.add(request);
    return const StructuredModelResult(
      value: {'name': '北境议会'},
      rawText: '{"name":"北境议会"}',
      repairAttempts: 0,
      usage: ModelUsage(inputTokens: 8, outputTokens: 4, totalTokens: 12),
    );
  }

  @override
  Future<ModelUsage> estimateUsage(ModelRequest request) async {
    return ModelUsage(
      inputTokens: request.messages.length,
      outputTokens: request.maxOutputTokens,
      totalTokens: request.messages.length + request.maxOutputTokens,
    );
  }

  @override
  void cancel(String requestId) {}
}
