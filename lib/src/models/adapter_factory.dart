import 'http_adapters.dart';
import 'model_provider.dart';
import 'provider_catalog.dart';

abstract final class ModelAdapterFactory {
  static ModelProviderAdapter create({
    required ProviderPreset preset,
    required String profileId,
    required String displayName,
    required String baseUrl,
    required String? apiKey,
    Map<String, String> customHeaders = const {},
  }) {
    final resolvedUrl = baseUrl.trim().isEmpty
        ? preset.baseUrl
        : baseUrl.trim();
    return switch (preset.protocol) {
      ProviderProtocol.openAiResponses => OpenAiResponsesAdapter(
        id: profileId,
        displayName: displayName,
        baseUrl: resolvedUrl,
        apiKey: apiKey,
        customHeaders: customHeaders,
      ),
      ProviderProtocol.anthropicMessages => AnthropicMessagesAdapter(
        id: profileId,
        displayName: displayName,
        baseUrl: resolvedUrl,
        apiKey: apiKey,
        customHeaders: customHeaders,
      ),
      ProviderProtocol.geminiGenerateContent => GeminiAdapter(
        id: profileId,
        displayName: displayName,
        baseUrl: resolvedUrl,
        apiKey: apiKey,
        customHeaders: customHeaders,
      ),
      ProviderProtocol.ollamaChat => OllamaAdapter(
        id: profileId,
        displayName: displayName,
        baseUrl: resolvedUrl,
        customHeaders: customHeaders,
      ),
      ProviderProtocol.openAiCompatible => OpenAiCompatibleAdapter(
        id: profileId,
        displayName: displayName,
        baseUrl: resolvedUrl,
        apiKey: apiKey,
        customHeaders: customHeaders,
        supportsThinkingToggle: preset.id == 'deepseek',
      ),
    };
  }
}
