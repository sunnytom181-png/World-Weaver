import '../data/app_database.dart';
import 'adapter_factory.dart';
import 'credential_store.dart';
import 'model_provider.dart';
import 'provider_catalog.dart';
import 'provider_profile_secrets.dart';
import 'structured_reasoning.dart';

typedef ModelAdapterBuilder =
    ModelProviderAdapter Function({
      required ProviderPreset preset,
      required String profileId,
      required String displayName,
      required String baseUrl,
      required String? apiKey,
      required Map<String, String> customHeaders,
    });

class ProviderRuntime {
  const ProviderRuntime({required this.profile, required this.adapter});

  final ProviderProfileRecord profile;
  final ModelProviderAdapter adapter;
}

Future<ProviderRuntime> resolveProviderRuntime({
  required ProviderProfileRecord profile,
  required CredentialStore credentials,
  ModelAdapterBuilder adapterBuilder = ModelAdapterFactory.create,
}) async {
  if (!profile.enabled) {
    throw StateError('模型配置“${profile.name}”已停用');
  }
  final apiKey = profile.credentialAlias == null
      ? null
      : await credentials.read(profile.credentialAlias!);
  if (profile.credentialAlias != null && apiKey == null) {
    throw StateError('模型配置“${profile.name}”的 API 密钥已丢失');
  }
  final settings = decodeProviderSettings(profile.settingsJson);
  final customHeaders = await resolveCustomHeaders(
    credentials: credentials,
    settings: settings,
  );
  final adapter = adapterBuilder(
    preset: ProviderCatalog.byId(profile.providerKind),
    profileId: profile.id,
    displayName: profile.name,
    baseUrl: profile.baseUrl,
    apiKey: apiKey,
    customHeaders: customHeaders,
  );
  return ProviderRuntime(
    profile: profile,
    adapter: StructuredReasoningAdapter(
      delegate: adapter,
      providerKind: profile.providerKind,
      strategy: structuredReasoningStrategyFromSettings(settings),
    ),
  );
}
