import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class CredentialStore {
  Future<void> write(String alias, String secret);
  Future<String?> read(String alias);
  Future<void> delete(String alias);
}

class SecureCredentialStore implements CredentialStore {
  SecureCredentialStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<void> write(String alias, String secret) {
    return _storage.write(key: _key(alias), value: secret);
  }

  @override
  Future<String?> read(String alias) {
    return _storage.read(key: _key(alias));
  }

  @override
  Future<void> delete(String alias) {
    return _storage.delete(key: _key(alias));
  }

  String _key(String alias) => 'world_weaver.provider.$alias';
}

class MemoryCredentialStore implements CredentialStore {
  final Map<String, String> _values = {};

  @override
  Future<void> write(String alias, String secret) async {
    _values[alias] = secret;
  }

  @override
  Future<String?> read(String alias) async => _values[alias];

  @override
  Future<void> delete(String alias) async {
    _values.remove(alias);
  }
}
