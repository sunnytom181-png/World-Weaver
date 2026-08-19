import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/models/adapter_factory.dart';
import 'package:world_weaver/src/models/http_adapters.dart';
import 'package:world_weaver/src/models/model_failover.dart';
import 'package:world_weaver/src/models/model_provider.dart';
import 'package:world_weaver/src/models/provider_catalog.dart';

void main() {
  const request = ModelRequest(
    requestId: 'contract-request',
    model: 'contract-model',
    systemPrompt: 'system',
    messages: [ModelMessage(role: ModelRole.user, content: 'act')],
    maxOutputTokens: 64,
  );

  test(
    'OpenAI compatible recorded stream preserves text, usage and headers',
    () async {
      final http = _RecordedHttpAdapter(
        (_) => _fixtureResponse('openai_compatible.sse'),
      );
      final adapter = OpenAiCompatibleAdapter(
        id: 'openai-compatible',
        displayName: 'OpenAI compatible',
        baseUrl: 'https://gateway.example/v1',
        apiKey: 'managed-key',
        customHeaders: const {
          'X-World-Weaver': 'contract',
          'authorization': 'must-not-override-managed-key',
        },
        dio: Dio()..httpClientAdapter = http,
      );

      final deltas = await adapter.streamText(request).toList();

      expect(_textOf(deltas), '北境推进');
      expect(deltas.last.done, isTrue);
      expect(
        deltas
            .map((delta) => delta.usage)
            .whereType<ModelUsage>()
            .single
            .totalTokens,
        15,
      );
      expect(http.requests.single.uri.path, '/v1/chat/completions');
      expect(http.requests.single.headers['X-World-Weaver'], 'contract');
      expect(
        http.requests.single.headers['Authorization'],
        'Bearer managed-key',
      );
      expect(
        http.requests.single.headers.keys.where(
          (name) => name.toLowerCase() == 'authorization',
        ),
        hasLength(1),
      );
    },
  );

  test(
    'DeepSeek follows explicit reasoning mode for structured requests',
    () async {
      final http = _RecordedHttpAdapter(
        (_) => _fixtureResponse('openai_compatible.sse'),
      );
      final adapter = OpenAiCompatibleAdapter(
        id: 'deepseek',
        displayName: 'DeepSeek',
        baseUrl: 'https://api.deepseek.com',
        apiKey: 'managed-key',
        supportsThinkingToggle: true,
        dio: Dio()..httpClientAdapter = http,
      );

      await adapter
          .streamText(
            const ModelRequest(
              requestId: 'deepseek-structured',
              model: 'deepseek-v4-pro',
              systemPrompt: 'system',
              messages: [
                ModelMessage(role: ModelRole.user, content: 'generate'),
              ],
              responseSchema: {
                'type': 'object',
                'properties': {
                  'name': {'type': 'string'},
                },
              },
              reasoningMode: ModelReasoningMode.disabled,
            ),
          )
          .toList();

      final payload = http.requests.single.data! as Map<String, Object?>;
      expect(payload['thinking'], {'type': 'disabled'});
      expect(payload['response_format'], {'type': 'json_object'});
    },
  );

  test('DeepSeek planning requests enable high-effort thinking', () async {
    final http = _RecordedHttpAdapter(
      (_) => ResponseBody.fromString(
        'data: {"choices":[{"delta":{"reasoning_content":"先比较约束"}}]}\n\n'
        'data: {"choices":[{"delta":{"content":"形成规划"}}]}\n\n'
        'data: {"choices":[{"delta":{},"finish_reason":"stop"}]}\n\n'
        'data: [DONE]\n\n',
        200,
        headers: {
          Headers.contentTypeHeader: ['text/event-stream'],
        },
      ),
    );
    final adapter = OpenAiCompatibleAdapter(
      id: 'deepseek',
      displayName: 'DeepSeek',
      baseUrl: 'https://api.deepseek.com',
      apiKey: 'managed-key',
      supportsThinkingToggle: true,
      dio: Dio()..httpClientAdapter = http,
    );

    final deltas = await adapter
        .streamText(
          const ModelRequest(
            requestId: 'deepseek-plan',
            model: 'deepseek-v4-pro',
            systemPrompt: 'plan',
            messages: [ModelMessage(role: ModelRole.user, content: 'generate')],
            reasoningMode: ModelReasoningMode.enabled,
          ),
        )
        .toList();

    expect(deltas.map((delta) => delta.reasoningText).join(), '先比较约束');
    expect(_textOf(deltas), '形成规划');
    final payload = http.requests.single.data! as Map<String, Object?>;
    expect(payload['thinking'], {'type': 'enabled'});
    expect(payload['reasoning_effort'], 'high');
    expect(payload, isNot(contains('response_format')));
  });

  test(
    'DeepSeek factory enables structured thinking override only for DeepSeek',
    () {
      final deepSeek = ModelAdapterFactory.create(
        preset: ProviderCatalog.byId('deepseek'),
        profileId: 'deepseek-profile',
        displayName: 'DeepSeek',
        baseUrl: '',
        apiKey: 'key',
      );
      final compatible = ModelAdapterFactory.create(
        preset: ProviderCatalog.byId('custom_openai'),
        profileId: 'compatible-profile',
        displayName: 'Compatible',
        baseUrl: 'https://compatible.test/v1',
        apiKey: 'key',
      );

      expect(
        (deepSeek as OpenAiCompatibleAdapter).supportsThinkingToggle,
        isTrue,
      );
      expect(
        (compatible as OpenAiCompatibleAdapter).supportsThinkingToggle,
        isFalse,
      );
    },
  );

  test('OpenAI Responses recorded stream preserves completion usage', () async {
    final http = _RecordedHttpAdapter(
      (_) => _fixtureResponse('openai_responses.sse'),
    );
    final adapter = OpenAiResponsesAdapter(
      id: 'openai',
      displayName: 'OpenAI',
      baseUrl: 'https://api.openai.test/v1',
      apiKey: 'key',
      dio: Dio()..httpClientAdapter = http,
    );

    final deltas = await adapter.streamText(request).toList();

    expect(_textOf(deltas), '城门开启');
    expect(deltas.last.done, isTrue);
    expect(deltas.last.usage?.totalTokens, 11);
    expect(http.requests.single.uri.path, '/v1/responses');
    final payload = http.requests.single.data! as Map<String, Object?>;
    expect(payload['store'], isFalse);
  });

  test('Anthropic recorded stream preserves finish reason and usage', () async {
    final http = _RecordedHttpAdapter(
      (_) => _fixtureResponse('anthropic_messages.sse'),
    );
    final adapter = AnthropicMessagesAdapter(
      id: 'anthropic',
      displayName: 'Anthropic',
      baseUrl: 'https://anthropic.test',
      apiKey: 'key',
      dio: Dio()..httpClientAdapter = http,
    );

    final deltas = await adapter.streamText(request).toList();

    expect(_textOf(deltas), '议会表决');
    expect(deltas.last.done, isTrue);
    expect(deltas.last.finishReason, 'end_turn');
    expect(deltas.last.usage?.outputTokens, 4);
    expect(http.requests.single.uri.path, '/v1/messages');
    expect(http.requests.single.headers['anthropic-version'], '2023-06-01');
  });

  test('Gemini recorded stream preserves candidate usage', () async {
    final http = _RecordedHttpAdapter((_) => _fixtureResponse('gemini.sse'));
    final adapter = GeminiAdapter(
      id: 'gemini',
      displayName: 'Gemini',
      baseUrl: 'https://gemini.test',
      apiKey: 'key',
      dio: Dio()..httpClientAdapter = http,
    );

    final deltas = await adapter.streamText(request).toList();

    expect(_textOf(deltas), '舰队返航');
    expect(deltas.where((delta) => delta.done).single.finishReason, 'STOP');
    expect(deltas.last.usage?.totalTokens, 10);
    expect(
      http.requests.single.uri.path,
      '/v1beta/models/contract-model:streamGenerateContent',
    );
    expect(http.requests.single.uri.queryParameters['alt'], 'sse');
  });

  test('Ollama recorded JSONL stream preserves local usage', () async {
    final http = _RecordedHttpAdapter(
      (_) => _fixtureResponse('ollama.jsonl', eventStream: false),
    );
    final adapter = OllamaAdapter(
      id: 'ollama',
      displayName: 'Ollama',
      baseUrl: 'http://127.0.0.1:11434',
      dio: Dio()..httpClientAdapter = http,
    );

    final deltas = await adapter.streamText(request).toList();

    expect(_textOf(deltas), '商队抵达');
    expect(deltas.last.done, isTrue);
    expect(deltas.last.usage?.inputTokens, 7);
    expect(deltas.last.usage?.outputTokens, 2);
    expect(http.requests.single.uri.path, '/api/chat');
  });

  test(
    'connection contract translates rate limits without leaking body',
    () async {
      final http = _RecordedHttpAdapter(
        (_) => ResponseBody.fromString(
          '{"error":{"message":"private upstream diagnostic"}}',
          429,
          headers: _jsonHeaders,
        ),
      );
      final adapter = OpenAiCompatibleAdapter(
        id: 'limited',
        displayName: 'Limited',
        baseUrl: 'https://limited.test/v1',
        apiKey: 'secret',
        dio: Dio()..httpClientAdapter = http,
      );

      final result = await adapter.testConnection();

      expect(result.success, isFalse);
      expect(result.message, '请求过于频繁或额度不足');
      expect(result.message, isNot(contains('private upstream diagnostic')));
      expect(result.message, isNot(contains('secret')));
    },
  );

  test(
    'stream cancellation reaches the transport and never yields output',
    () async {
      final transportCancelled = Completer<void>();
      final http = _RecordedHttpAdapter((options) async {
        await options.cancelFuture;
        transportCancelled.complete();
        throw DioException(
          requestOptions: options.request,
          type: DioExceptionType.cancel,
        );
      });
      final adapter = OpenAiCompatibleAdapter(
        id: 'cancel',
        displayName: 'Cancel',
        baseUrl: 'https://cancel.test/v1',
        apiKey: null,
        dio: Dio()..httpClientAdapter = http,
      );
      final iterator = adapter.streamText(request).listen(null);
      final done = Completer<void>();
      iterator.onDone(() {
        if (!done.isCompleted) done.complete();
      });
      iterator.onError((Object error, StackTrace stackTrace) {
        expect(classifyModelFailure(error), ModelFailureKind.cancelled);
        if (!done.isCompleted) done.complete();
      });

      while (http.requests.isEmpty) {
        await Future<void>.delayed(Duration.zero);
      }
      adapter.cancel(request.requestId);
      await done.future;
      await transportCancelled.future;

      expect(transportCancelled.isCompleted, isTrue);
    },
  );

  test('connection-test cancellation reaches the transport', () async {
    final transportCancelled = Completer<void>();
    final http = _RecordedHttpAdapter((options) async {
      await options.cancelFuture;
      transportCancelled.complete();
      throw DioException(
        requestOptions: options.request,
        type: DioExceptionType.cancel,
      );
    });
    final adapter = OpenAiCompatibleAdapter(
      id: 'connection-cancel',
      displayName: 'Connection cancel',
      baseUrl: 'https://cancel.test/v1',
      apiKey: null,
      dio: Dio()..httpClientAdapter = http,
    );

    final resultFuture = adapter.testConnection(
      requestId: 'connection-request',
    );
    while (http.requests.isEmpty) {
      await Future<void>.delayed(Duration.zero);
    }
    adapter.cancel('connection-request');
    final result = await resultFuture;
    await transportCancelled.future;

    expect(result.success, isFalse);
    expect(result.message, '连接已取消');
    expect(transportCancelled.isCompleted, isTrue);
  });
}

const _jsonHeaders = {
  Headers.contentTypeHeader: ['application/json'],
};

String _textOf(List<ModelDelta> deltas) =>
    deltas.map((delta) => delta.text).join();

ResponseBody _fixtureResponse(String name, {bool eventStream = true}) {
  final body = File('test/fixtures/model_contracts/$name').readAsStringSync();
  return ResponseBody.fromString(
    body,
    200,
    headers: {
      Headers.contentTypeHeader: [
        eventStream ? 'text/event-stream' : 'application/x-ndjson',
      ],
    },
  );
}

typedef _RecordedHandler =
    FutureOr<ResponseBody> Function(_RecordedRequest options);

class _RecordedRequest {
  const _RecordedRequest({required this.request, required this.cancelFuture});

  final RequestOptions request;
  final Future<void> cancelFuture;

  String get path => request.uri.path;
  Map<String, dynamic> get headers => request.headers;
  Map<String, dynamic> get queryParameters => request.queryParameters;
  Object? get data => request.data;
}

class _RecordedHttpAdapter implements HttpClientAdapter {
  _RecordedHttpAdapter(this.handler);

  final _RecordedHandler handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(
      _RecordedRequest(
        request: options,
        cancelFuture: cancelFuture ?? Completer<void>().future,
      ),
    );
  }

  @override
  void close({bool force = false}) {}
}
