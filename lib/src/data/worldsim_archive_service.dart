import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:cryptography/cryptography.dart';

import 'app_database.dart';
import 'project_snapshot.dart';

class WorldsimArchiveException implements Exception {
  const WorldsimArchiveException(this.message);

  final String message;

  @override
  String toString() => message;
}

class WorldsimArchiveService {
  WorldsimArchiveService(
    this.database, {
    this.kdfMemory = 19456,
    this.kdfIterations = 2,
    this.kdfParallelism = 1,
  });

  static const formatVersion = 1;
  static const maxEncryptedBytes = 512 * 1024 * 1024;
  static const maxExpandedBytes = 1024 * 1024 * 1024;

  final AppDatabase database;
  final int kdfMemory;
  final int kdfIterations;
  final int kdfParallelism;

  Future<Uint8List> exportProject({
    required String projectId,
    required String password,
  }) async {
    if (password.length < 8) {
      throw const WorldsimArchiveException('导出口令至少需要 8 个字符');
    }
    _validateKdfParameters(
      memory: kdfMemory,
      iterations: kdfIterations,
      parallelism: kdfParallelism,
      hashLength: 32,
    );
    final snapshot = await database.exportProjectSnapshot(projectId);
    final project = snapshot['project'] as Map<String, Object?>;
    final exportedAt = DateTime.now().toUtc().toIso8601String();
    final archive = Archive()
      ..addFile(
        ArchiveFile.string(
          'manifest.json',
          jsonEncode({
            'format': 'worldsim',
            'formatVersion': formatVersion,
            'snapshotVersion': snapshot['snapshotVersion'],
            'projectName': project['name'],
            'exportedAt': exportedAt,
            'credentialsIncluded': false,
          }),
        ),
      )
      ..addFile(ArchiveFile.string('project.json', jsonEncode(snapshot)));
    final compressed = ZipEncoder().encode(archive);

    final salt = _randomBytes(16);
    final cipher = AesGcm.with256bits();
    final nonce = cipher.newNonce();
    final secretKey = await _deriveKey(
      password: password,
      salt: salt,
      memory: kdfMemory,
      iterations: kdfIterations,
      parallelism: kdfParallelism,
      hashLength: 32,
    );
    final aad = _associatedData(
      version: formatVersion,
      memory: kdfMemory,
      iterations: kdfIterations,
      parallelism: kdfParallelism,
      hashLength: 32,
    );
    final secretBox = await cipher.encrypt(
      compressed,
      secretKey: secretKey,
      nonce: nonce,
      aad: aad,
    );
    final envelope = {
      'format': 'worldsim-encrypted',
      'envelopeVersion': formatVersion,
      'kdf': {
        'name': 'argon2id',
        'salt': base64Encode(salt),
        'memoryKiB': kdfMemory,
        'iterations': kdfIterations,
        'parallelism': kdfParallelism,
        'hashLength': 32,
      },
      'cipher': {
        'name': 'aes-256-gcm',
        'nonce': base64Encode(secretBox.nonce),
        'mac': base64Encode(secretBox.mac.bytes),
      },
      'payload': base64Encode(secretBox.cipherText),
    };
    final result = Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
    if (result.length > maxEncryptedBytes) {
      throw const WorldsimArchiveException('导出文件超过 512 MiB 限制');
    }
    return result;
  }

  Future<String> importProject({
    required List<int> bytes,
    required String password,
  }) async {
    if (bytes.isEmpty || bytes.length > maxEncryptedBytes) {
      throw const WorldsimArchiveException('文件为空或超过 512 MiB 限制');
    }
    try {
      final envelope = _jsonMap(jsonDecode(utf8.decode(bytes)), '加密文件');
      if (envelope['format'] != 'worldsim-encrypted') {
        throw const WorldsimArchiveException('这不是有效的 .worldsim 文件');
      }
      final envelopeVersion = (envelope['envelopeVersion'] as num?)?.toInt();
      if (envelopeVersion != formatVersion) {
        throw const WorldsimArchiveException('文件版本过新或不受支持');
      }
      final kdf = _jsonMap(envelope['kdf'], 'KDF 参数');
      final cipherConfig = _jsonMap(envelope['cipher'], '加密参数');
      if (kdf['name'] != 'argon2id' || cipherConfig['name'] != 'aes-256-gcm') {
        throw const WorldsimArchiveException('文件使用了不受支持的加密算法');
      }
      final memory = (kdf['memoryKiB'] as num?)?.toInt() ?? 0;
      final iterations = (kdf['iterations'] as num?)?.toInt() ?? 0;
      final parallelism = (kdf['parallelism'] as num?)?.toInt() ?? 0;
      final hashLength = (kdf['hashLength'] as num?)?.toInt() ?? 0;
      _validateKdfParameters(
        memory: memory,
        iterations: iterations,
        parallelism: parallelism,
        hashLength: hashLength,
      );
      final salt = _base64(kdf['salt'], 'Argon2id salt');
      final nonce = _base64(cipherConfig['nonce'], 'AES-GCM nonce');
      final mac = _base64(cipherConfig['mac'], 'AES-GCM MAC');
      final cipherText = _base64(envelope['payload'], '加密负载');
      if (salt.length < 16 || nonce.length != 12 || mac.length != 16) {
        throw const WorldsimArchiveException('加密参数长度无效');
      }

      final secretKey = await _deriveKey(
        password: password,
        salt: salt,
        memory: memory,
        iterations: iterations,
        parallelism: parallelism,
        hashLength: hashLength,
      );
      final cipher = AesGcm.with256bits();
      final clearBytes = await cipher.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(mac)),
        secretKey: secretKey,
        aad: _associatedData(
          version: envelopeVersion!,
          memory: memory,
          iterations: iterations,
          parallelism: parallelism,
          hashLength: hashLength,
        ),
      );
      final archive = ZipDecoder().decodeBytes(clearBytes, verify: true);
      var expandedBytes = 0;
      for (final file in archive.files) {
        if (!file.isFile ||
            file.isSymbolicLink ||
            file.name.contains('..') ||
            file.name.startsWith('/')) {
          throw const WorldsimArchiveException('压缩包包含不安全的文件路径');
        }
        expandedBytes += file.size;
        if (expandedBytes > maxExpandedBytes) {
          throw const WorldsimArchiveException('解压后项目超过 1 GiB 限制');
        }
      }
      final manifestFile = archive.findFile('manifest.json');
      final projectFile = archive.findFile('project.json');
      if (manifestFile == null || projectFile == null) {
        throw const WorldsimArchiveException('项目清单或数据文件缺失');
      }
      final manifest = _jsonMap(
        jsonDecode(utf8.decode(manifestFile.content)),
        '项目清单',
      );
      if (manifest['format'] != 'worldsim' ||
          (manifest['formatVersion'] as num?)?.toInt() != formatVersion) {
        throw const WorldsimArchiveException('项目清单版本不受支持');
      }
      if (manifest['credentialsIncluded'] != false) {
        throw const WorldsimArchiveException('项目清单的凭据边界无效');
      }
      final snapshot = _jsonMap(
        jsonDecode(utf8.decode(projectFile.content)),
        '项目数据',
      );
      _validateSnapshotSize(snapshot);
      return database.importProjectSnapshot(snapshot);
    } on WorldsimArchiveException {
      rethrow;
    } on SecretBoxAuthenticationError {
      throw const WorldsimArchiveException('口令错误或文件已损坏');
    } on Object {
      throw const WorldsimArchiveException('文件已损坏或格式无效');
    }
  }

  Future<SecretKey> _deriveKey({
    required String password,
    required List<int> salt,
    required int memory,
    required int iterations,
    required int parallelism,
    required int hashLength,
  }) {
    return Argon2id(
      parallelism: parallelism,
      memory: memory,
      iterations: iterations,
      hashLength: hashLength,
    ).deriveKeyFromPassword(password: password, nonce: salt);
  }
}

void _validateKdfParameters({
  required int memory,
  required int iterations,
  required int parallelism,
  required int hashLength,
}) {
  if (memory < 1024 ||
      memory > 262144 ||
      iterations < 1 ||
      iterations > 10 ||
      parallelism < 1 ||
      parallelism > 8 ||
      hashLength != 32) {
    throw const WorldsimArchiveException('Argon2id 参数超出安全范围');
  }
}

List<int> _associatedData({
  required int version,
  required int memory,
  required int iterations,
  required int parallelism,
  required int hashLength,
}) {
  return utf8.encode(
    'worldsim|$version|argon2id|$memory|$iterations|'
    '$parallelism|$hashLength|aes-256-gcm',
  );
}

Uint8List _randomBytes(int length) {
  final random = Random.secure();
  return Uint8List.fromList(
    List<int>.generate(length, (_) => random.nextInt(256)),
  );
}

Map<String, Object?> _jsonMap(Object? value, String label) {
  if (value is! Map<Object?, Object?>) {
    throw WorldsimArchiveException('$label不是 JSON 对象');
  }
  return value.map((key, item) => MapEntry(key.toString(), item));
}

List<int> _base64(Object? value, String label) {
  if (value is! String) {
    throw WorldsimArchiveException('$label 缺失');
  }
  try {
    return base64Decode(value);
  } on FormatException {
    throw WorldsimArchiveException('$label 无效');
  }
}

void _validateSnapshotSize(Map<String, Object?> snapshot) {
  const limits = {
    'branches': 10000,
    'canonDocuments': 10000,
    'entityTypes': 10000,
    'entities': 100000,
    'relations': 500000,
    'rules': 100000,
    'simulationRuns': 100000,
    'actions': 1000000,
    'events': 1000000,
    'knowledge': 2000000,
  };
  final snapshotVersion = (snapshot['snapshotVersion'] as num?)?.toInt();
  for (final entry in limits.entries) {
    final value = snapshot[entry.key];
    if (entry.key == 'simulationRuns' &&
        snapshotVersion == 1 &&
        value == null) {
      continue;
    }
    if (value is! List<Object?> || value.length > entry.value) {
      throw WorldsimArchiveException('${entry.key} 数量无效或超过限制');
    }
  }
}
