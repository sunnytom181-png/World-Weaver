import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/models/credential_store.dart';
import 'package:world_weaver/src/models/provider_profile_secrets.dart';

void main() {
  test('stores custom header values only in secure storage aliases', () async {
    final credentials = MemoryCredentialStore();
    const secret = 'Bearer private-header-token';
    final references = await storeCustomHeaders(
      credentials: credentials,
      profileId: 'profile-1',
      headers: const [
        PendingCustomHeader(name: 'Authorization', value: secret),
        PendingCustomHeader(name: 'X-Organization', value: 'org-private'),
      ],
    );
    final settings = settingsWithCustomHeaders(
      settings: const {'protocol': 'openAiCompatible'},
      references: references,
    );
    final serializedSettings = jsonEncode(settings);

    expect(serializedSettings, isNot(contains(secret)));
    expect(serializedSettings, isNot(contains('org-private')));
    expect(serializedSettings, contains('credentialAlias'));

    final resolved = await resolveCustomHeaders(
      credentials: credentials,
      settings: settings,
    );
    expect(resolved['Authorization'], secret);
    expect(resolved['X-Organization'], 'org-private');
  });

  test('rejects duplicate, injected and transport-owned headers', () {
    expect(
      () => parseCustomHeaderLines('X-Test: one\nx-test: two'),
      throwsFormatException,
    );
    expect(
      () => parseCustomHeaderLines('Host: proxy.example'),
      throwsFormatException,
    );
    expect(
      () => parseCustomHeaderLines('X-Test: safe\rvalue'),
      throwsFormatException,
    );
    expect(
      () => parseCustomHeaderLines('missing separator'),
      throwsFormatException,
    );
  });

  test('fails closed when a referenced secure value is missing', () async {
    final credentials = MemoryCredentialStore();
    final settings = {
      providerCustomHeadersSettingKey: [
        {'name': 'X-Private', 'credentialAlias': 'missing-header-alias'},
      ],
    };

    await expectLater(
      resolveCustomHeaders(credentials: credentials, settings: settings),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('安全值已丢失'),
        ),
      ),
    );
  });

  test('deleting references removes every stored header value', () async {
    final credentials = MemoryCredentialStore();
    final references = await storeCustomHeaders(
      credentials: credentials,
      profileId: 'profile-2',
      headers: const [
        PendingCustomHeader(name: 'X-One', value: 'first'),
        PendingCustomHeader(name: 'X-Two', value: 'second'),
      ],
    );

    await deleteCustomHeaders(credentials: credentials, references: references);

    for (final reference in references) {
      expect(await credentials.read(reference.credentialAlias), isNull);
    }
  });
}
