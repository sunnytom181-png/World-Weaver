import 'model_provider.dart';

class ProviderPreset {
  const ProviderPreset({
    required this.id,
    required this.name,
    required this.protocol,
    required this.baseUrl,
    this.suggestedModels = const [],
    this.requiresApiKey = true,
    this.note = '',
  });

  final String id;
  final String name;
  final ProviderProtocol protocol;
  final String baseUrl;
  final List<String> suggestedModels;
  final bool requiresApiKey;
  final String note;
}

enum ProviderKeyDetectionConfidence { confident, ambiguous, unknown }

class ProviderKeyDetection {
  const ProviderKeyDetection({
    required this.confidence,
    this.providerId,
    required this.message,
  });

  final ProviderKeyDetectionConfidence confidence;
  final String? providerId;
  final String message;
}

abstract final class ProviderCatalog {
  static const presets = <ProviderPreset>[
    ProviderPreset(
      id: 'openai',
      name: 'OpenAI',
      protocol: ProviderProtocol.openAiResponses,
      baseUrl: 'https://api.openai.com/v1',
    ),
    ProviderPreset(
      id: 'anthropic',
      name: 'Anthropic Claude',
      protocol: ProviderProtocol.anthropicMessages,
      baseUrl: 'https://api.anthropic.com',
    ),
    ProviderPreset(
      id: 'gemini',
      name: 'Google Gemini',
      protocol: ProviderProtocol.geminiGenerateContent,
      baseUrl: 'https://generativelanguage.googleapis.com',
    ),
    ProviderPreset(
      id: 'deepseek',
      name: 'DeepSeek',
      protocol: ProviderProtocol.openAiCompatible,
      baseUrl: 'https://api.deepseek.com',
      suggestedModels: ['deepseek-v4-flash', 'deepseek-v4-pro'],
    ),
    ProviderPreset(
      id: 'qwen',
      name: '通义千问',
      protocol: ProviderProtocol.openAiCompatible,
      baseUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1',
    ),
    ProviderPreset(
      id: 'doubao',
      name: '豆包 / 火山方舟',
      protocol: ProviderProtocol.openAiCompatible,
      baseUrl: 'https://ark.cn-beijing.volces.com/api/v3',
      note: '模型字段填写方舟推理接入点 ID',
    ),
    ProviderPreset(
      id: 'zhipu',
      name: '智谱 GLM',
      protocol: ProviderProtocol.openAiCompatible,
      baseUrl: 'https://open.bigmodel.cn/api/paas/v4',
    ),
    ProviderPreset(
      id: 'moonshot',
      name: 'Moonshot / Kimi',
      protocol: ProviderProtocol.openAiCompatible,
      baseUrl: 'https://api.moonshot.cn/v1',
    ),
    ProviderPreset(
      id: 'minimax',
      name: 'MiniMax',
      protocol: ProviderProtocol.openAiCompatible,
      baseUrl: 'https://api.minimax.chat/v1',
    ),
    ProviderPreset(
      id: 'xai',
      name: 'xAI Grok',
      protocol: ProviderProtocol.openAiCompatible,
      baseUrl: 'https://api.x.ai/v1',
    ),
    ProviderPreset(
      id: 'mistral',
      name: 'Mistral',
      protocol: ProviderProtocol.openAiCompatible,
      baseUrl: 'https://api.mistral.ai/v1',
    ),
    ProviderPreset(
      id: 'openrouter',
      name: 'OpenRouter',
      protocol: ProviderProtocol.openAiCompatible,
      baseUrl: 'https://openrouter.ai/api/v1',
    ),
    ProviderPreset(
      id: 'siliconflow',
      name: '硅基流动',
      protocol: ProviderProtocol.openAiCompatible,
      baseUrl: 'https://api.siliconflow.cn/v1',
    ),
    ProviderPreset(
      id: 'ollama',
      name: 'Ollama 本地模型',
      protocol: ProviderProtocol.ollamaChat,
      baseUrl: 'http://127.0.0.1:11434',
      requiresApiKey: false,
      note: '手机端连接桌面 Ollama 时需填写局域网地址',
    ),
    ProviderPreset(
      id: 'custom_openai',
      name: '自定义 OpenAI 兼容接口',
      protocol: ProviderProtocol.openAiCompatible,
      baseUrl: '',
      requiresApiKey: false,
      note: 'API 密钥可选；自定义请求头的值会单独保存在系统安全存储中。',
    ),
  ];

  static ProviderPreset byId(String id) {
    return presets.firstWhere(
      (preset) => preset.id == id,
      orElse: () => presets.last,
    );
  }

  /// Uses only well-known key prefixes. A plain `sk-` key is deliberately
  /// treated as ambiguous because several providers use that format.
  static ProviderKeyDetection detectKey(String rawKey) {
    final key = rawKey.trim();
    if (key.isEmpty) {
      return const ProviderKeyDetection(
        confidence: ProviderKeyDetectionConfidence.unknown,
        message: '',
      );
    }
    if (key.startsWith('sk-ant-')) {
      return const ProviderKeyDetection(
        confidence: ProviderKeyDetectionConfidence.confident,
        providerId: 'anthropic',
        message: '看起来是 Anthropic 密钥，已替你选好服务商。',
      );
    }
    if (key.startsWith('AIza')) {
      return const ProviderKeyDetection(
        confidence: ProviderKeyDetectionConfidence.confident,
        providerId: 'gemini',
        message: '看起来是 Google Gemini 密钥，已替你选好服务商。',
      );
    }
    if (key.startsWith('sk-or-')) {
      return const ProviderKeyDetection(
        confidence: ProviderKeyDetectionConfidence.confident,
        providerId: 'openrouter',
        message: '看起来是 OpenRouter 密钥，已替你选好服务商。',
      );
    }
    if (key.startsWith('xai-')) {
      return const ProviderKeyDetection(
        confidence: ProviderKeyDetectionConfidence.confident,
        providerId: 'xai',
        message: '看起来是 xAI 密钥，已替你选好服务商。',
      );
    }
    if (key.startsWith('sk-')) {
      return const ProviderKeyDetection(
        confidence: ProviderKeyDetectionConfidence.ambiguous,
        message: '不少服务商都使用 sk- 开头的密钥。请先选服务商，再读取它提供的模型。',
      );
    }
    return const ProviderKeyDetection(
      confidence: ProviderKeyDetectionConfidence.unknown,
      message: '无法只凭密钥格式判断服务商。请选择服务商后再验证。',
    );
  }
}
