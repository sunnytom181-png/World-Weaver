import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import 'model_provider.dart';
import 'provider_profile_secrets.dart';

abstract class HttpModelProviderBase implements ModelProviderAdapter {
  HttpModelProviderBase({
    required this.id,
    required this.displayName,
    required this.baseUrl,
    required this.apiKey,
    Map<String, String> customHeaders = const {},
    Dio? dio,
  }) : customHeaders = Map.unmodifiable(customHeaders),
       dio = dio ?? Dio() {
    for (final entry in customHeaders.entries) {
      validateCustomHeader(entry.key, entry.value);
    }
  }

  @override
  final String id;
  @override
  final String displayName;
  final String baseUrl;
  final String? apiKey;
  final Map<String, String> customHeaders;
  final Dio dio;
  final Map<String, CancelToken> _cancelTokens = {};

  CancelToken tokenFor(String requestId) {
    final token = CancelToken();
    _cancelTokens[requestId] = token;
    return token;
  }

  void finish(String requestId) {
    _cancelTokens.remove(requestId);
  }

  @override
  void cancel(String requestId) {
    final matchingIds = _cancelTokens.keys
        .where(
          (activeId) =>
              activeId == requestId || activeId.startsWith('$requestId.'),
        )
        .toList(growable: false);
    for (final activeId in matchingIds) {
      _cancelTokens.remove(activeId)?.cancel('用户取消');
    }
  }

  Future<Response<T>> cancellableGet<T>(
    String url, {
    required Options options,
    String? requestId,
  }) async {
    final cancelToken = requestId == null ? null : tokenFor(requestId);
    try {
      return await dio.get<T>(url, options: options, cancelToken: cancelToken);
    } finally {
      if (requestId != null) finish(requestId);
    }
  }

  Map<String, String> requestHeaders([
    Map<String, String> managedHeaders = const {},
  ]) {
    final headers = Map<String, String>.from(customHeaders);
    for (final managedHeader in managedHeaders.entries) {
      headers.removeWhere(
        (name, value) => name.toLowerCase() == managedHeader.key.toLowerCase(),
      );
      headers[managedHeader.key] = managedHeader.value;
    }
    return Map.unmodifiable(headers);
  }

  @override
  Future<ModelUsage> estimateUsage(ModelRequest request) async {
    final input = StringBuffer(request.systemPrompt);
    for (final message in request.messages) {
      input
        ..write('\n')
        ..write(message.content);
    }
    if (request.responseSchema != null) {
      input.write(jsonEncode(request.responseSchema));
    }
    final inputTokens = _estimateTokens(input.toString());
    return ModelUsage(
      inputTokens: inputTokens,
      outputTokens: request.maxOutputTokens,
      totalTokens: inputTokens + request.maxOutputTokens,
    );
  }

  @override
  Future<StructuredModelResult> generateStructured(ModelRequest request) async {
    var currentRequest = request;
    final repairContext = _structuredRepairContext(request);
    Object? lastError;
    var totalUsage = const ModelUsage();
    var hasReportedUsage = false;
    for (var attempt = 0; attempt <= 2; attempt++) {
      final buffer = StringBuffer();
      ModelUsage? attemptUsage;
      String? finishReason;
      await for (final delta in streamText(currentRequest)) {
        buffer.write(delta.text);
        request.onProgress?.call(
          ModelGenerationProgress(
            phase: attempt == 0
                ? ModelGenerationPhase.generating
                : ModelGenerationPhase.repairing,
            outputCharacters: delta.text.runes.length,
            reasoningCharacters: delta.reasoningText.runes.length,
            usage: delta.usage,
            done: delta.done,
          ),
        );
        if (delta.finishReason != null) {
          finishReason = delta.finishReason;
        }
        if (delta.usage != null) {
          attemptUsage = _mergeReportedUsage(attemptUsage, delta.usage!);
        }
      }
      if (attemptUsage != null) {
        totalUsage += attemptUsage;
        hasReportedUsage = true;
      }
      final raw = buffer.toString();
      try {
        final value = parseJsonObject(raw);
        final schema = request.responseSchema;
        if (schema != null) validateJsonSchema(value, schema);
        request.onProgress?.call(
          ModelGenerationProgress(
            phase: ModelGenerationPhase.complete,
            usage: hasReportedUsage ? totalUsage : null,
            done: true,
          ),
        );
        return StructuredModelResult(
          value: value,
          rawText: raw,
          repairAttempts: attempt,
          usage: hasReportedUsage ? totalUsage : null,
        );
      } on FormatException catch (error) {
        final finishReasonError = _structuredFinishReasonError(finishReason);
        if (finishReasonError != null) throw finishReasonError;
        lastError = error;
        if (attempt == 2) break;
        currentRequest = ModelRequest(
          requestId: '${request.requestId}.repair.${attempt + 1}',
          model: request.model,
          systemPrompt:
              '你是结构化结果修复器。你的任务不仅是让 JSON 合法，还要忠实完成原任务。'
              '必须依据提供的原始系统指令和对话恢复真实内容，不得丢失角色、世界背景、'
              '行动目标或上下文。只输出一个有效 JSON 对象，不要输出 Markdown、解释或额外文本。'
              '严禁用 Hello、test、This is a test message、'
              'This is a valid JSON response、Output fixed 等测试占位文字填充字段；'
              '如果待修复输出缺少内容，应根据原任务重新生成有实际意义的字段值。',
          messages: [
            ModelMessage(
              role: ModelRole.user,
              content:
                  '原任务及对话上下文：\n'
                  '$repairContext\n\n'
                  '以下输出无法通过解析或结构校验：\n'
                  '$raw\n\n'
                  '错误：$error\n'
                  '必须符合的 JSON Schema：'
                  '${jsonEncode(request.responseSchema ?? const {})}',
            ),
          ],
          temperature: 0,
          maxOutputTokens: request.maxOutputTokens,
          responseSchema: request.responseSchema,
          reasoningMode: currentRequest.reasoningMode,
          onProgress: request.onProgress,
        );
      }
    }
    throw FormatException('结构化输出在两次修复后仍然无效：$lastError');
  }

  @override
  Future<ProviderConnectionResult> testConnection({String? requestId}) async {
    try {
      final models = await listModels(requestId: requestId);
      return ProviderConnectionResult(
        success: true,
        message: models.isEmpty ? '连接成功' : '连接成功，发现 ${models.length} 个模型',
        models: models,
      );
    } on Object catch (error) {
      return ProviderConnectionResult(
        success: false,
        message: _friendlyError(error),
      );
    }
  }

  Stream<String> responseLines(ResponseBody body) {
    return body.stream
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter());
  }

  String _friendlyError(Object error) {
    if (error is DioException) {
      if (error.type == DioExceptionType.cancel) return '连接已取消';
      final status = error.response?.statusCode;
      if (status == 401 || status == 403) return '凭据无效或没有访问权限';
      if (status == 429) return '请求过于频繁或额度不足';
      if (status != null) return '服务返回 HTTP $status';
      return error.message ?? '网络连接失败';
    }
    return error.toString();
  }
}

String _structuredRepairContext(
  ModelRequest request, {
  int maxCharacters = 16000,
}) {
  final buffer = StringBuffer()
    ..writeln('系统指令：')
    ..writeln(request.systemPrompt)
    ..writeln('对话：');
  for (final message in request.messages) {
    buffer
      ..writeln(message.role == ModelRole.user ? '[用户]' : '[助手]')
      ..writeln(message.content);
  }
  final value = buffer.toString();
  if (value.length <= maxCharacters) return value;
  final half = maxCharacters ~/ 2;
  return '${value.substring(0, half)}\n'
      '……（中间上下文因长度省略）……\n'
      '${value.substring(value.length - half)}';
}

FormatException? _structuredFinishReasonError(String? finishReason) {
  return switch (finishReason) {
    'length' => const FormatException(
      '模型输出达到长度上限，结构化内容被截断。请缩小生成范围，或换用输出上限更高的模型。',
    ),
    'content_filter' => const FormatException('模型服务拦截了本次生成内容。请调整设定中的敏感表述后重试。'),
    'insufficient_system_resource' => const FormatException(
      '模型服务当前推理资源不足。请稍后重试，或暂时改用 DeepSeek Flash。',
    ),
    _ => null,
  };
}

int _estimateTokens(String value) {
  var cjkCharacters = 0;
  var otherCharacters = 0;
  for (final rune in value.runes) {
    if ((rune >= 0x3400 && rune <= 0x9fff) ||
        (rune >= 0x3040 && rune <= 0x30ff) ||
        (rune >= 0xac00 && rune <= 0xd7af)) {
      cjkCharacters++;
    } else {
      otherCharacters++;
    }
  }
  return cjkCharacters + (otherCharacters / 4).ceil();
}

ModelUsage _mergeReportedUsage(ModelUsage? current, ModelUsage next) {
  final inputTokens = current == null
      ? next.inputTokens
      : (current.inputTokens > next.inputTokens
            ? current.inputTokens
            : next.inputTokens);
  final outputTokens = current == null
      ? next.outputTokens
      : (current.outputTokens > next.outputTokens
            ? current.outputTokens
            : next.outputTokens);
  final reportedTotal = current == null
      ? next.totalTokens
      : (current.totalTokens > next.totalTokens
            ? current.totalTokens
            : next.totalTokens);
  final componentTotal = inputTokens + outputTokens;
  return ModelUsage(
    inputTokens: inputTokens,
    outputTokens: outputTokens,
    totalTokens: reportedTotal > componentTotal
        ? reportedTotal
        : componentTotal,
  );
}

class OpenAiCompatibleAdapter extends HttpModelProviderBase {
  OpenAiCompatibleAdapter({
    required super.id,
    required super.displayName,
    required super.baseUrl,
    required super.apiKey,
    this.supportsThinkingToggle = false,
    super.customHeaders,
    super.dio,
  });

  final bool supportsThinkingToggle;

  @override
  ProviderProtocol get protocol => ProviderProtocol.openAiCompatible;

  @override
  ProviderCapabilities get capabilities =>
      const ProviderCapabilities(structuredOutput: true, usageReporting: true);

  @override
  Future<List<String>> listModels({String? requestId}) async {
    final response = await cancellableGet<Map<String, Object?>>(
      '$baseUrl/models',
      options: Options(headers: _headers),
      requestId: requestId,
    );
    final data = response.data?['data'];
    if (data is! List<Object?>) return const [];
    return data
        .whereType<Map<String, Object?>>()
        .map((item) => item['id'])
        .whereType<String>()
        .toList(growable: false);
  }

  @override
  Stream<ModelDelta> streamText(ModelRequest request) async* {
    final cancelToken = tokenFor(request.requestId);
    try {
      final messages = <Map<String, Object?>>[
        if (request.systemPrompt.isNotEmpty)
          {'role': 'system', 'content': request.systemPrompt},
        ...request.messages.map(
          (message) => {
            'role': message.role == ModelRole.user ? 'user' : 'assistant',
            'content': message.content,
          },
        ),
      ];
      if (request.responseSchema != null) {
        messages.insert(1, {
          'role': 'system',
          'content':
              '只输出符合以下 JSON Schema 的 JSON 对象：'
              '${jsonEncode(request.responseSchema)}',
        });
      }

      final response = await dio.post<ResponseBody>(
        '$baseUrl/chat/completions',
        data: {
          'model': request.model,
          'messages': messages,
          'temperature': request.temperature,
          'max_tokens': request.maxOutputTokens,
          'stream': true,
          'stream_options': {'include_usage': true},
          if (request.responseSchema != null)
            'response_format': {'type': 'json_object'},
          if (supportsThinkingToggle &&
              request.reasoningMode != ModelReasoningMode.automatic)
            'thinking': {
              'type': request.reasoningMode == ModelReasoningMode.enabled
                  ? 'enabled'
                  : 'disabled',
            },
          if (supportsThinkingToggle &&
              request.reasoningMode == ModelReasoningMode.enabled)
            'reasoning_effort': 'high',
        },
        options: Options(headers: _headers, responseType: ResponseType.stream),
        cancelToken: cancelToken,
      );
      final body = response.data;
      if (body == null) throw const FormatException('模型没有返回数据流');
      await for (final line in responseLines(body)) {
        if (!line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload == '[DONE]') {
          yield const ModelDelta(done: true);
          break;
        }
        final json = jsonDecode(payload);
        if (json is! Map<String, Object?>) continue;
        final choices = json['choices'];
        if (choices is List<Object?> && choices.isNotEmpty) {
          final choice = choices.first;
          if (choice is Map<String, Object?>) {
            final delta = choice['delta'];
            if (delta is Map<String, Object?>) {
              final reasoningContent = delta['reasoning_content'];
              if (reasoningContent is String && reasoningContent.isNotEmpty) {
                yield ModelDelta(reasoningText: reasoningContent);
              }
              final content = delta['content'];
              if (content is String && content.isNotEmpty) {
                yield ModelDelta(text: content);
              }
            }
            final finishReason = choice['finish_reason'];
            if (finishReason is String) {
              yield ModelDelta(finishReason: finishReason);
            }
          }
        }
        final usage = json['usage'];
        if (usage is Map<String, Object?>) {
          yield ModelDelta(
            usage: ModelUsage(
              inputTokens: (usage['prompt_tokens'] as num?)?.toInt() ?? 0,
              outputTokens: (usage['completion_tokens'] as num?)?.toInt() ?? 0,
              totalTokens: (usage['total_tokens'] as num?)?.toInt() ?? 0,
            ),
          );
        }
      }
    } finally {
      finish(request.requestId);
    }
  }

  Map<String, String> get _headers => requestHeaders({
    'Content-Type': 'application/json',
    if (apiKey != null && apiKey!.isNotEmpty) 'Authorization': 'Bearer $apiKey',
  });
}

class OpenAiResponsesAdapter extends HttpModelProviderBase {
  OpenAiResponsesAdapter({
    required super.id,
    required super.displayName,
    required super.baseUrl,
    required super.apiKey,
    super.customHeaders,
    super.dio,
  });

  @override
  ProviderProtocol get protocol => ProviderProtocol.openAiResponses;

  @override
  ProviderCapabilities get capabilities => const ProviderCapabilities(
    structuredOutput: true,
    usageReporting: true,
    vision: true,
  );

  Map<String, String> get _headers => requestHeaders({
    'Content-Type': 'application/json',
    if (apiKey != null && apiKey!.isNotEmpty) 'Authorization': 'Bearer $apiKey',
  });

  @override
  Future<List<String>> listModels({String? requestId}) async {
    final response = await cancellableGet<Map<String, Object?>>(
      '$baseUrl/models',
      options: Options(headers: _headers),
      requestId: requestId,
    );
    final data = response.data?['data'];
    if (data is! List<Object?>) return const [];
    return data
        .whereType<Map<String, Object?>>()
        .map((item) => item['id'])
        .whereType<String>()
        .toList(growable: false);
  }

  @override
  Stream<ModelDelta> streamText(ModelRequest request) async* {
    final cancelToken = tokenFor(request.requestId);
    try {
      final response = await dio.post<ResponseBody>(
        '$baseUrl/responses',
        data: {
          'model': request.model,
          'instructions': request.systemPrompt,
          'input': request.messages
              .map(
                (message) => {
                  'role': message.role == ModelRole.user ? 'user' : 'assistant',
                  'content': message.content,
                },
              )
              .toList(growable: false),
          'max_output_tokens': request.maxOutputTokens,
          'temperature': request.temperature,
          'stream': true,
          'store': false,
          if (request.responseSchema != null)
            'text': {
              'format': {
                'type': 'json_schema',
                'name': 'world_weaver_output',
                'schema': request.responseSchema,
                'strict': true,
              },
            },
        },
        options: Options(headers: _headers, responseType: ResponseType.stream),
        cancelToken: cancelToken,
      );
      final body = response.data;
      if (body == null) throw const FormatException('模型没有返回数据流');
      await for (final line in responseLines(body)) {
        if (!line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload.isEmpty || payload == '[DONE]') continue;
        final json = jsonDecode(payload);
        if (json is! Map<String, Object?>) continue;
        switch (json['type']) {
          case 'response.output_text.delta':
            final delta = json['delta'];
            if (delta is String) yield ModelDelta(text: delta);
          case 'response.completed':
            final responseValue = json['response'];
            if (responseValue is Map<String, Object?>) {
              final usage = responseValue['usage'];
              if (usage is Map<String, Object?>) {
                yield ModelDelta(
                  done: true,
                  usage: ModelUsage(
                    inputTokens: (usage['input_tokens'] as num?)?.toInt() ?? 0,
                    outputTokens:
                        (usage['output_tokens'] as num?)?.toInt() ?? 0,
                    totalTokens: (usage['total_tokens'] as num?)?.toInt() ?? 0,
                  ),
                );
              } else {
                yield const ModelDelta(done: true);
              }
            }
          case 'response.failed':
            throw StateError('模型服务拒绝或未能生成响应');
        }
      }
    } finally {
      finish(request.requestId);
    }
  }
}

class AnthropicMessagesAdapter extends HttpModelProviderBase {
  AnthropicMessagesAdapter({
    required super.id,
    required super.displayName,
    required super.baseUrl,
    required super.apiKey,
    super.customHeaders,
    super.dio,
  });

  @override
  ProviderProtocol get protocol => ProviderProtocol.anthropicMessages;

  @override
  ProviderCapabilities get capabilities =>
      const ProviderCapabilities(usageReporting: true, vision: true);

  Map<String, String> get _headers => requestHeaders({
    'Content-Type': 'application/json',
    'anthropic-version': '2023-06-01',
    if (apiKey != null && apiKey!.isNotEmpty) 'x-api-key': apiKey!,
  });

  @override
  Future<List<String>> listModels({String? requestId}) async {
    final response = await cancellableGet<Map<String, Object?>>(
      '$baseUrl/v1/models',
      options: Options(headers: _headers),
      requestId: requestId,
    );
    final data = response.data?['data'];
    if (data is! List<Object?>) return const [];
    return data
        .whereType<Map<String, Object?>>()
        .map((item) => item['id'])
        .whereType<String>()
        .toList(growable: false);
  }

  @override
  Stream<ModelDelta> streamText(ModelRequest request) async* {
    final cancelToken = tokenFor(request.requestId);
    try {
      final structuredInstruction = request.responseSchema == null
          ? ''
          : '\n只输出符合此 JSON Schema 的 JSON 对象：'
                '${jsonEncode(request.responseSchema)}';
      final response = await dio.post<ResponseBody>(
        '$baseUrl/v1/messages',
        data: {
          'model': request.model,
          'system': '${request.systemPrompt}$structuredInstruction',
          'messages': request.messages
              .map(
                (message) => {
                  'role': message.role == ModelRole.user ? 'user' : 'assistant',
                  'content': message.content,
                },
              )
              .toList(growable: false),
          'temperature': request.temperature,
          'max_tokens': request.maxOutputTokens,
          'stream': true,
        },
        options: Options(headers: _headers, responseType: ResponseType.stream),
        cancelToken: cancelToken,
      );
      final body = response.data;
      if (body == null) throw const FormatException('模型没有返回数据流');
      await for (final line in responseLines(body)) {
        if (!line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload.isEmpty || payload == '[DONE]') continue;
        final json = jsonDecode(payload);
        if (json is! Map<String, Object?>) continue;
        if (json['type'] == 'content_block_delta') {
          final delta = json['delta'];
          if (delta is Map<String, Object?> && delta['text'] is String) {
            yield ModelDelta(text: delta['text']! as String);
          }
        }
        if (json['type'] == 'message_delta') {
          final usage = json['usage'];
          final delta = json['delta'];
          yield ModelDelta(
            done: delta is Map<String, Object?> && delta['stop_reason'] != null,
            finishReason: delta is Map<String, Object?>
                ? delta['stop_reason'] as String?
                : null,
            usage: usage is Map<String, Object?>
                ? ModelUsage(
                    outputTokens:
                        (usage['output_tokens'] as num?)?.toInt() ?? 0,
                  )
                : null,
          );
        }
      }
    } finally {
      finish(request.requestId);
    }
  }
}

class GeminiAdapter extends HttpModelProviderBase {
  GeminiAdapter({
    required super.id,
    required super.displayName,
    required super.baseUrl,
    required super.apiKey,
    super.customHeaders,
    super.dio,
  });

  @override
  ProviderProtocol get protocol => ProviderProtocol.geminiGenerateContent;

  @override
  ProviderCapabilities get capabilities => const ProviderCapabilities(
    structuredOutput: true,
    usageReporting: true,
    vision: true,
  );

  Map<String, String> get _headers => requestHeaders({
    'Content-Type': 'application/json',
    if (apiKey != null && apiKey!.isNotEmpty) 'x-goog-api-key': apiKey!,
  });

  @override
  Future<List<String>> listModels({String? requestId}) async {
    final response = await cancellableGet<Map<String, Object?>>(
      '$baseUrl/v1beta/models',
      options: Options(headers: _headers),
      requestId: requestId,
    );
    final models = response.data?['models'];
    if (models is! List<Object?>) return const [];
    return models
        .whereType<Map<String, Object?>>()
        .map((item) => item['name'])
        .whereType<String>()
        .map((name) => name.replaceFirst('models/', ''))
        .toList(growable: false);
  }

  @override
  Stream<ModelDelta> streamText(ModelRequest request) async* {
    final cancelToken = tokenFor(request.requestId);
    try {
      final response = await dio.post<ResponseBody>(
        '$baseUrl/v1beta/models/${request.model}:streamGenerateContent'
        '?alt=sse',
        data: {
          'systemInstruction': {
            'parts': [
              {'text': request.systemPrompt},
            ],
          },
          'contents': request.messages
              .map(
                (message) => {
                  'role': message.role == ModelRole.user ? 'user' : 'model',
                  'parts': [
                    {'text': message.content},
                  ],
                },
              )
              .toList(growable: false),
          'generationConfig': {
            'temperature': request.temperature,
            'maxOutputTokens': request.maxOutputTokens,
            if (request.responseSchema != null) ...{
              'responseMimeType': 'application/json',
              'responseJsonSchema': request.responseSchema,
            },
          },
        },
        options: Options(headers: _headers, responseType: ResponseType.stream),
        cancelToken: cancelToken,
      );
      final body = response.data;
      if (body == null) throw const FormatException('模型没有返回数据流');
      await for (final line in responseLines(body)) {
        if (!line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload.isEmpty) continue;
        final json = jsonDecode(payload);
        if (json is! Map<String, Object?>) continue;
        final candidates = json['candidates'];
        if (candidates is List<Object?> && candidates.isNotEmpty) {
          final candidate = candidates.first;
          if (candidate is Map<String, Object?>) {
            final content = candidate['content'];
            if (content is Map<String, Object?>) {
              final parts = content['parts'];
              if (parts is List<Object?>) {
                for (final part in parts.whereType<Map<String, Object?>>()) {
                  final text = part['text'];
                  if (text is String) yield ModelDelta(text: text);
                }
              }
            }
            final finishReason = candidate['finishReason'];
            if (finishReason is String) {
              yield ModelDelta(done: true, finishReason: finishReason);
            }
          }
        }
        final usage = json['usageMetadata'];
        if (usage is Map<String, Object?>) {
          yield ModelDelta(
            usage: ModelUsage(
              inputTokens: (usage['promptTokenCount'] as num?)?.toInt() ?? 0,
              outputTokens:
                  (usage['candidatesTokenCount'] as num?)?.toInt() ?? 0,
              totalTokens: (usage['totalTokenCount'] as num?)?.toInt() ?? 0,
            ),
          );
        }
      }
    } finally {
      finish(request.requestId);
    }
  }
}

class OllamaAdapter extends HttpModelProviderBase {
  OllamaAdapter({
    required super.id,
    required super.displayName,
    required super.baseUrl,
    super.customHeaders,
    super.dio,
  }) : super(apiKey: null);

  @override
  ProviderProtocol get protocol => ProviderProtocol.ollamaChat;

  @override
  ProviderCapabilities get capabilities =>
      const ProviderCapabilities(structuredOutput: true, usageReporting: true);

  @override
  Future<List<String>> listModels({String? requestId}) async {
    final response = await cancellableGet<Map<String, Object?>>(
      '$baseUrl/api/tags',
      options: Options(headers: requestHeaders()),
      requestId: requestId,
    );
    final models = response.data?['models'];
    if (models is! List<Object?>) return const [];
    return models
        .whereType<Map<String, Object?>>()
        .map((item) => item['name'])
        .whereType<String>()
        .toList(growable: false);
  }

  @override
  Stream<ModelDelta> streamText(ModelRequest request) async* {
    final cancelToken = tokenFor(request.requestId);
    try {
      final response = await dio.post<ResponseBody>(
        '$baseUrl/api/chat',
        data: {
          'model': request.model,
          'stream': true,
          'messages': [
            if (request.systemPrompt.isNotEmpty)
              {'role': 'system', 'content': request.systemPrompt},
            ...request.messages.map(
              (message) => {
                'role': message.role == ModelRole.user ? 'user' : 'assistant',
                'content': message.content,
              },
            ),
          ],
          'options': {
            'temperature': request.temperature,
            'num_predict': request.maxOutputTokens,
          },
          if (request.responseSchema != null) 'format': request.responseSchema,
        },
        options: Options(
          headers: requestHeaders({'Content-Type': 'application/json'}),
          responseType: ResponseType.stream,
        ),
        cancelToken: cancelToken,
      );
      final body = response.data;
      if (body == null) throw const FormatException('模型没有返回数据流');
      await for (final line in responseLines(body)) {
        if (line.trim().isEmpty) continue;
        final json = jsonDecode(line);
        if (json is! Map<String, Object?>) continue;
        final message = json['message'];
        if (message is Map<String, Object?> && message['content'] is String) {
          yield ModelDelta(text: message['content']! as String);
        }
        if (json['done'] == true) {
          final input = (json['prompt_eval_count'] as num?)?.toInt() ?? 0;
          final output = (json['eval_count'] as num?)?.toInt() ?? 0;
          yield ModelDelta(
            done: true,
            usage: ModelUsage(
              inputTokens: input,
              outputTokens: output,
              totalTokens: input + output,
            ),
          );
        }
      }
    } finally {
      finish(request.requestId);
    }
  }
}
