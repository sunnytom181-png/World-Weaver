import 'model_provider.dart';

const structuredReasoningStrategySettingKey = 'structuredReasoningStrategy';

enum StructuredReasoningStrategy { automatic, deliberate, direct }

extension StructuredReasoningStrategyPresentation
    on StructuredReasoningStrategy {
  String get label => switch (this) {
    StructuredReasoningStrategy.automatic => '自动（推荐）',
    StructuredReasoningStrategy.deliberate => '深度规划',
    StructuredReasoningStrategy.direct => '快速直出',
  };

  String get description => switch (this) {
    StructuredReasoningStrategy.automatic =>
      '按厂商能力自动选择；DeepSeek 会先规划再整理，其他模型保留原生思考。',
    StructuredReasoningStrategy.deliberate =>
      '先生成简洁规划摘要，再单独输出结构化结果。质量更稳，但会增加一次调用。',
    StructuredReasoningStrategy.direct => '直接生成结构化结果。速度和费用更低，复杂设定可能不够充分。',
  };
}

StructuredReasoningStrategy structuredReasoningStrategyFromSettings(
  Map<String, Object?> settings,
) {
  final stored = settings[structuredReasoningStrategySettingKey];
  return StructuredReasoningStrategy.values.firstWhere(
    (value) => value.name == stored,
    orElse: () => StructuredReasoningStrategy.automatic,
  );
}

Map<String, Object?> settingsWithStructuredReasoningStrategy({
  required Map<String, Object?> settings,
  required StructuredReasoningStrategy strategy,
}) {
  return Map<String, Object?>.from(settings)
    ..[structuredReasoningStrategySettingKey] = strategy.name;
}

class StructuredReasoningAdapter implements ModelProviderAdapter {
  StructuredReasoningAdapter({
    required this.delegate,
    required this.providerKind,
    required this.strategy,
  });

  final ModelProviderAdapter delegate;
  final String providerKind;
  final StructuredReasoningStrategy strategy;

  @override
  String get id => delegate.id;

  @override
  String get displayName => delegate.displayName;

  @override
  ProviderProtocol get protocol => delegate.protocol;

  @override
  ProviderCapabilities get capabilities => delegate.capabilities;

  @override
  Future<ProviderConnectionResult> testConnection({String? requestId}) {
    return delegate.testConnection(requestId: requestId);
  }

  @override
  Future<List<String>> listModels({String? requestId}) {
    return delegate.listModels(requestId: requestId);
  }

  @override
  Stream<ModelDelta> streamText(ModelRequest request) {
    return delegate.streamText(request);
  }

  @override
  Future<StructuredModelResult> generateStructured(ModelRequest request) async {
    if (request.responseSchema == null || !_shouldPlan(request.model)) {
      return delegate.generateStructured(_directRequest(request));
    }

    final planningRequest = _planningRequest(request);
    final planningBuffer = StringBuffer();
    final nativeReasoningBuffer = StringBuffer();
    ModelUsage? planningUsage;
    String? finishReason;
    await for (final delta in delegate.streamText(planningRequest)) {
      planningBuffer.write(delta.text);
      nativeReasoningBuffer.write(delta.reasoningText);
      request.onProgress?.call(
        ModelGenerationProgress(
          phase: ModelGenerationPhase.thinking,
          outputCharacters: delta.text.runes.length,
          reasoningCharacters: delta.reasoningText.runes.length,
          usage: delta.usage,
          done: delta.done,
        ),
      );
      if (delta.usage != null) planningUsage = delta.usage;
      if (delta.finishReason != null) finishReason = delta.finishReason;
    }
    final visiblePlanningSummary = planningBuffer.toString().trim();
    final planningSummary = visiblePlanningSummary.isNotEmpty
        ? visiblePlanningSummary
        : _boundedPlanningSummary(nativeReasoningBuffer.toString());
    if (planningSummary.isEmpty) {
      throw FormatException(
        finishReason == null
            ? '模型在规划阶段没有返回可用内容'
            : '模型在规划阶段没有返回可用内容（$finishReason）',
      );
    }

    final result = await delegate.generateStructured(
      _finalRequest(request, planningSummary),
    );
    return StructuredModelResult(
      value: result.value,
      rawText: result.rawText,
      repairAttempts: result.repairAttempts,
      usage: planningUsage == null
          ? result.usage
          : planningUsage + (result.usage ?? const ModelUsage()),
    );
  }

  @override
  Future<ModelUsage> estimateUsage(ModelRequest request) async {
    if (request.responseSchema == null || !_shouldPlan(request.model)) {
      return delegate.estimateUsage(_directRequest(request));
    }
    final planning = await delegate.estimateUsage(_planningRequest(request));
    final finalOutput = await delegate.estimateUsage(
      _finalRequest(request, '规划摘要将在第一次调用后填入。'),
    );
    return planning + finalOutput;
  }

  @override
  void cancel(String requestId) {
    delegate
      ..cancel(requestId)
      ..cancel('$requestId.plan')
      ..cancel('$requestId.final');
  }

  bool _shouldPlan(String model) {
    return switch (strategy) {
      StructuredReasoningStrategy.deliberate => true,
      StructuredReasoningStrategy.direct => false,
      StructuredReasoningStrategy.automatic =>
        providerKind == 'deepseek' && !_isFastDirectModel(model),
    };
  }

  bool _isFastDirectModel(String model) {
    final normalized = model.trim().toLowerCase();
    return normalized.contains('flash') ||
        normalized.contains('chat') ||
        normalized.contains('lite') ||
        normalized.contains('turbo');
  }

  ModelRequest _directRequest(ModelRequest request) {
    if (strategy != StructuredReasoningStrategy.direct) return request;
    return ModelRequest(
      requestId: request.requestId,
      model: request.model,
      systemPrompt:
          '${request.systemPrompt}\n'
          '直接给出最终结果，不要展开额外分析。',
      messages: request.messages,
      temperature: request.temperature,
      maxOutputTokens: request.maxOutputTokens,
      responseSchema: request.responseSchema,
      reasoningMode: ModelReasoningMode.disabled,
      onProgress: request.onProgress,
    );
  }

  ModelRequest _planningRequest(ModelRequest request) {
    final planningTokens = (request.maxOutputTokens ~/ 2)
        .clamp(800, 2400)
        .toInt();
    return ModelRequest(
      requestId: '${request.requestId}.plan',
      model: request.model,
      systemPrompt:
          '${request.systemPrompt}\n'
          '这是规划阶段。请检查约束、冲突、遗漏和应当保留的关键前提，'
          '只输出一份简洁的规划摘要。不要输出 JSON，不要展示逐步思维过程。',
      messages: request.messages,
      temperature: request.temperature,
      maxOutputTokens: planningTokens,
      reasoningMode: ModelReasoningMode.enabled,
      onProgress: request.onProgress,
    );
  }

  ModelRequest _finalRequest(ModelRequest request, String planningSummary) {
    return ModelRequest(
      requestId: '${request.requestId}.final',
      model: request.model,
      systemPrompt:
          '${request.systemPrompt}\n'
          '规划已经完成。现在只根据规划摘要生成最终结构化结果，'
          '不要重新展开分析，不要提及规划过程。',
      messages: [
        ...request.messages,
        ModelMessage(
          role: ModelRole.assistant,
          content: '规划摘要：\n$planningSummary',
        ),
        const ModelMessage(role: ModelRole.user, content: '现在只输出符合要求的最终结构化结果。'),
      ],
      temperature: request.temperature,
      maxOutputTokens: request.maxOutputTokens,
      responseSchema: request.responseSchema,
      reasoningMode: ModelReasoningMode.disabled,
      onProgress: request.onProgress,
    );
  }
}

String _boundedPlanningSummary(String value) {
  final normalized = value.trim();
  const maximumCharacters = 12000;
  if (normalized.length <= maximumCharacters) return normalized;
  return normalized.substring(normalized.length - maximumCharacters);
}
