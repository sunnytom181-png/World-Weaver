import 'dart:convert';

enum ModelRole { user, assistant }

enum ModelReasoningMode { automatic, enabled, disabled }

enum ModelGenerationPhase { thinking, generating, repairing, complete }

class ModelGenerationProgress {
  const ModelGenerationProgress({
    required this.phase,
    this.outputCharacters = 0,
    this.reasoningCharacters = 0,
    this.usage,
    this.done = false,
  });

  final ModelGenerationPhase phase;
  final int outputCharacters;
  final int reasoningCharacters;
  final ModelUsage? usage;
  final bool done;
}

enum ProviderProtocol {
  openAiResponses,
  openAiCompatible,
  anthropicMessages,
  geminiGenerateContent,
  ollamaChat,
}

class ProviderCapabilities {
  const ProviderCapabilities({
    this.streaming = true,
    this.structuredOutput = false,
    this.modelListing = true,
    this.usageReporting = false,
    this.toolCalling = false,
    this.vision = false,
  });

  final bool streaming;
  final bool structuredOutput;
  final bool modelListing;
  final bool usageReporting;
  final bool toolCalling;
  final bool vision;
}

class ModelMessage {
  const ModelMessage({required this.role, required this.content});

  final ModelRole role;
  final String content;
}

class ModelRequest {
  const ModelRequest({
    required this.requestId,
    required this.model,
    required this.systemPrompt,
    required this.messages,
    this.temperature = 0.8,
    this.maxOutputTokens = 1200,
    this.responseSchema,
    this.reasoningMode = ModelReasoningMode.automatic,
    this.onProgress,
  });

  final String requestId;
  final String model;
  final String systemPrompt;
  final List<ModelMessage> messages;
  final double temperature;
  final int maxOutputTokens;
  final Map<String, Object?>? responseSchema;
  final ModelReasoningMode reasoningMode;
  final void Function(ModelGenerationProgress progress)? onProgress;
}

class ModelUsage {
  const ModelUsage({
    this.inputTokens = 0,
    this.outputTokens = 0,
    this.totalTokens = 0,
  });

  final int inputTokens;
  final int outputTokens;
  final int totalTokens;

  ModelUsage operator +(ModelUsage other) => ModelUsage(
    inputTokens: inputTokens + other.inputTokens,
    outputTokens: outputTokens + other.outputTokens,
    totalTokens: totalTokens + other.totalTokens,
  );

  ModelUsage scaled(int factor) => ModelUsage(
    inputTokens: inputTokens * factor,
    outputTokens: outputTokens * factor,
    totalTokens: totalTokens * factor,
  );
}

class ModelDelta {
  const ModelDelta({
    this.text = '',
    this.reasoningText = '',
    this.done = false,
    this.usage,
    this.finishReason,
  });

  final String text;
  final String reasoningText;
  final bool done;
  final ModelUsage? usage;
  final String? finishReason;
}

class ProviderConnectionResult {
  const ProviderConnectionResult({
    required this.success,
    required this.message,
    this.models = const [],
  });

  final bool success;
  final String message;
  final List<String> models;
}

class StructuredModelResult {
  const StructuredModelResult({
    required this.value,
    required this.rawText,
    required this.repairAttempts,
    this.usage,
  });

  final Map<String, Object?> value;
  final String rawText;
  final int repairAttempts;
  final ModelUsage? usage;
}

abstract interface class ModelProviderAdapter {
  String get id;
  String get displayName;
  ProviderProtocol get protocol;
  ProviderCapabilities get capabilities;

  Future<ProviderConnectionResult> testConnection({String? requestId});

  Future<List<String>> listModels({String? requestId});

  Stream<ModelDelta> streamText(ModelRequest request);

  Future<StructuredModelResult> generateStructured(ModelRequest request);

  Future<ModelUsage> estimateUsage(ModelRequest request);

  void cancel(String requestId);
}

Map<String, Object?> parseJsonObject(String rawText) {
  var normalized = rawText.trim();
  if (normalized.startsWith('```')) {
    normalized = normalized.replaceFirst(
      RegExp(r'^```(?:json)?\s*', caseSensitive: false),
      '',
    );
    normalized = normalized.replaceFirst(RegExp(r'\s*```$'), '');
  }
  Object? decoded;
  try {
    decoded = jsonDecode(normalized);
  } on FormatException {
    final candidate = _extractJsonObject(normalized);
    if (candidate == null) {
      throw const FormatException('模型返回中没有完整的 JSON 对象');
    }
    decoded = jsonDecode(candidate);
  }
  if (decoded is! Map<Object?, Object?>) {
    throw const FormatException('模型返回的结构化结果不是 JSON 对象');
  }
  return decoded.map((key, value) => MapEntry(key.toString(), value));
}

void validateJsonSchema(
  Object? value,
  Map<String, Object?> schema, {
  String path = r'$',
}) {
  final expectedType = schema['type'];
  if (expectedType is String && !_matchesType(value, expectedType)) {
    throw FormatException('$path 应为 $expectedType');
  }
  final enumValues = schema['enum'];
  if (enumValues is List<Object?> && !enumValues.contains(value)) {
    throw FormatException('$path 不在允许的枚举值中');
  }
  if (value is Map<Object?, Object?>) {
    final normalized = value.map((key, item) => MapEntry(key.toString(), item));
    final required = schema['required'];
    if (required is List<Object?>) {
      for (final key in required.whereType<String>()) {
        if (!normalized.containsKey(key)) {
          throw FormatException('$path 缺少必填字段 $key');
        }
      }
    }
    final properties = schema['properties'];
    if (properties is Map<Object?, Object?>) {
      for (final entry in properties.entries) {
        final key = entry.key.toString();
        if (!normalized.containsKey(key)) continue;
        final propertySchema = entry.value;
        if (propertySchema is Map<Object?, Object?>) {
          validateJsonSchema(
            normalized[key],
            propertySchema.map(
              (schemaKey, item) => MapEntry(schemaKey.toString(), item),
            ),
            path: '$path.$key',
          );
        }
      }
    }
  }
  if (value is List<Object?>) {
    final itemSchema = schema['items'];
    if (itemSchema is Map<Object?, Object?>) {
      final normalizedSchema = itemSchema.map(
        (key, item) => MapEntry(key.toString(), item),
      );
      for (var index = 0; index < value.length; index++) {
        validateJsonSchema(
          value[index],
          normalizedSchema,
          path: '$path[$index]',
        );
      }
    }
  }
}

bool _matchesType(Object? value, String expectedType) {
  return switch (expectedType) {
    'object' => value is Map<Object?, Object?>,
    'array' => value is List<Object?>,
    'string' => value is String,
    'number' => value is num,
    'integer' => value is int,
    'boolean' => value is bool,
    'null' => value == null,
    _ => true,
  };
}

String? _extractJsonObject(String value) {
  var start = -1;
  var depth = 0;
  var inString = false;
  var escaped = false;
  for (var index = 0; index < value.length; index++) {
    final character = value[index];
    if (inString) {
      if (escaped) {
        escaped = false;
      } else if (character == '\\') {
        escaped = true;
      } else if (character == '"') {
        inString = false;
      }
      continue;
    }
    if (character == '"') {
      inString = true;
      continue;
    }
    if (character == '{') {
      if (depth == 0) start = index;
      depth++;
    } else if (character == '}' && depth > 0) {
      depth--;
      if (depth == 0 && start >= 0) {
        return value.substring(start, index + 1);
      }
    }
  }
  return null;
}
