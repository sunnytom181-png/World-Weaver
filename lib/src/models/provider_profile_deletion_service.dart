import '../data/app_database.dart';
import 'credential_store.dart';
import 'provider_profile_secrets.dart';

class ProviderProfileDeletionResult {
  const ProviderProfileDeletionResult({
    required this.impact,
    required this.credentialCleanupFailureCount,
  });

  final ProviderProfileDeletionImpact impact;
  final int credentialCleanupFailureCount;

  bool get credentialsFullyRemoved => credentialCleanupFailureCount == 0;
}

class ProviderProfileDeletionService {
  const ProviderProfileDeletionService({
    required this.database,
    required this.credentials,
  });

  final AppDatabase database;
  final CredentialStore credentials;

  Future<ProviderProfileDeletionImpact> inspect(String profileId) {
    return database.inspectProviderProfileDeletion(profileId);
  }

  Future<ProviderProfileDeletionResult> delete(String profileId) async {
    final profile = await database.findProviderProfile(profileId);
    if (profile == null) throw StateError('待删除的模型服务不存在');

    final aliases = <String>{};
    final primaryAlias = profile.credentialAlias;
    if (primaryAlias != null) aliases.add(primaryAlias);
    try {
      final settings = decodeProviderSettings(profile.settingsJson);
      aliases.addAll(
        customHeaderReferencesFromSettings(
          settings,
        ).map((reference) => reference.credentialAlias),
      );
    } on FormatException {
      // A damaged non-secret settings payload must not prevent profile removal.
      // The primary API key alias is still removed above.
    }

    final impact = await database.deleteProviderProfile(profileId);
    var cleanupFailureCount = 0;
    for (final alias in aliases) {
      try {
        await credentials.delete(alias);
      } on Object {
        cleanupFailureCount += 1;
      }
    }
    return ProviderProfileDeletionResult(
      impact: impact,
      credentialCleanupFailureCount: cleanupFailureCount,
    );
  }
}
