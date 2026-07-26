import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/models/provider_catalog.dart';

void main() {
  group('ProviderCatalog.detectKey', () {
    test('recognizes only distinctive provider prefixes', () {
      expect(
        ProviderCatalog.detectKey('sk-ant-example').providerId,
        'anthropic',
      );
      expect(ProviderCatalog.detectKey('AIza-example').providerId, 'gemini');
      expect(
        ProviderCatalog.detectKey('sk-or-example').providerId,
        'openrouter',
      );
      expect(ProviderCatalog.detectKey('xai-example').providerId, 'xai');
    });

    test('does not guess a provider for generic sk keys', () {
      final result = ProviderCatalog.detectKey('sk-example');

      expect(result.confidence, ProviderKeyDetectionConfidence.ambiguous);
      expect(result.providerId, isNull);
      expect(result.message, contains('请先选服务商'));
    });

    test('does not retain or echo the supplied key', () {
      const key = 'secret-format-without-known-prefix';
      final result = ProviderCatalog.detectKey(key);

      expect(result.confidence, ProviderKeyDetectionConfidence.unknown);
      expect(result.message, isNot(contains(key)));
    });
  });
}
