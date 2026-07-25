import 'dart:convert';

import 'package:uuid/uuid.dart';

import 'credential_store.dart';

const providerCustomHeadersSettingKey = 'customHeaders';

class PendingCustomHeader {
  const PendingCustomHeader({required this.name, required this.value});

  final String name;
  final String value;
}

class ProviderCustomHeaderReference {
  const ProviderCustomHeaderReference({
    required this.name,
    required this.credentialAlias,
  });

  final String name;
  final String credentialAlias;

  Map<String, Object?> toJson() => {
    'name': name,
    'credentialAlias': credentialAlias,
  };

  factory ProviderCustomHeaderReference.fromJson(Map<String, Object?> json) {
    final name = json['name'];
    final alias = json['credentialAlias'];
    if (name is! String || alias is! String) {
      throw const FormatException('自定义请求头配置不完整');
    }
    validateCustomHeader(name, 'placeholder');
    if (alias.trim().isEmpty) {
      throw const FormatException('自定义请求头的安全存储别名为空');
    }
    return ProviderCustomHeaderReference(name: name, credentialAlias: alias);
  }
}

Map<String, Object?> decodeProviderSettings(String rawSettings) {
  final decoded = jsonDecode(rawSettings);
  if (decoded is! Map<Object?, Object?>) {
    throw const FormatException('模型服务设置不是 JSON 对象');
  }
  return decoded.map((key, value) => MapEntry(key.toString(), value));
}

List<ProviderCustomHeaderReference> customHeaderReferencesFromSettings(
  Map<String, Object?> settings,
) {
  final rawHeaders = settings[providerCustomHeadersSettingKey];
  if (rawHeaders == null) return const [];
  if (rawHeaders is! List<Object?>) {
    throw const FormatException('自定义请求头配置不是列表');
  }
  final references = rawHeaders
      .map((rawHeader) {
        if (rawHeader is! Map<Object?, Object?>) {
          throw const FormatException('自定义请求头配置项不是对象');
        }
        return ProviderCustomHeaderReference.fromJson(
          rawHeader.map((key, value) => MapEntry(key.toString(), value)),
        );
      })
      .toList(growable: false);
  _ensureUniqueHeaderNames(references.map((reference) => reference.name));
  return references;
}

List<PendingCustomHeader> parseCustomHeaderLines(String rawHeaders) {
  final headers = <PendingCustomHeader>[];
  for (final entry in rawHeaders.split('\n').indexed) {
    final lineNumber = entry.$1 + 1;
    final line = entry.$2.trim();
    if (line.isEmpty) continue;
    final separator = line.indexOf(':');
    if (separator <= 0) {
      throw FormatException('第 $lineNumber 行应使用“请求头名称: 值”格式');
    }
    final name = line.substring(0, separator).trim();
    final value = line.substring(separator + 1).trim();
    try {
      validateCustomHeader(name, value);
    } on FormatException catch (error) {
      throw FormatException('第 $lineNumber 行：${error.message}');
    }
    headers.add(PendingCustomHeader(name: name, value: value));
  }
  if (headers.length > 20) {
    throw const FormatException('自定义请求头最多 20 项');
  }
  _ensureUniqueHeaderNames(headers.map((header) => header.name));
  return headers;
}

void validateCustomHeader(String name, String value) {
  final normalizedName = name.trim();
  if (normalizedName.isEmpty ||
      !RegExp(r"^[!#$%&'*+\-.^_`|~0-9A-Za-z]+$").hasMatch(normalizedName)) {
    throw const FormatException('请求头名称包含非法字符');
  }
  const blockedNames = {
    'connection',
    'content-length',
    'host',
    'proxy-connection',
    'transfer-encoding',
  };
  if (blockedNames.contains(normalizedName.toLowerCase())) {
    throw FormatException('不允许自定义 $normalizedName 请求头');
  }
  if (value.isEmpty) {
    throw const FormatException('请求头值不能为空');
  }
  if (value.length > 4096) {
    throw const FormatException('单个请求头值不能超过 4096 个字符');
  }
  if (value.contains('\r') || value.contains('\n')) {
    throw const FormatException('请求头值不能包含换行符');
  }
}

Future<List<ProviderCustomHeaderReference>> storeCustomHeaders({
  required CredentialStore credentials,
  required String profileId,
  required List<PendingCustomHeader> headers,
  Uuid uuid = const Uuid(),
}) async {
  final stored = <ProviderCustomHeaderReference>[];
  try {
    for (final header in headers) {
      validateCustomHeader(header.name, header.value);
      final alias = '$profileId.header.${uuid.v4()}';
      await credentials.write(alias, header.value);
      stored.add(
        ProviderCustomHeaderReference(
          name: header.name,
          credentialAlias: alias,
        ),
      );
    }
    return stored;
  } on Object {
    await deleteCustomHeaders(credentials: credentials, references: stored);
    rethrow;
  }
}

Future<Map<String, String>> resolveCustomHeaders({
  required CredentialStore credentials,
  required Map<String, Object?> settings,
}) async {
  final resolved = <String, String>{};
  final references = customHeaderReferencesFromSettings(settings);
  for (final reference in references) {
    final value = await credentials.read(reference.credentialAlias);
    if (value == null) {
      throw StateError('自定义请求头“${reference.name}”的安全值已丢失');
    }
    validateCustomHeader(reference.name, value);
    resolved[reference.name] = value;
  }
  return resolved;
}

Future<void> deleteCustomHeaders({
  required CredentialStore credentials,
  required Iterable<ProviderCustomHeaderReference> references,
}) async {
  for (final reference in references) {
    await credentials.delete(reference.credentialAlias);
  }
}

Map<String, Object?> settingsWithCustomHeaders({
  required Map<String, Object?> settings,
  required List<ProviderCustomHeaderReference> references,
}) {
  return Map<String, Object?>.from(settings)
    ..[providerCustomHeadersSettingKey] = references
        .map((reference) => reference.toJson())
        .toList(growable: false);
}

void _ensureUniqueHeaderNames(Iterable<String> names) {
  final normalized = <String>{};
  for (final name in names) {
    if (!normalized.add(name.toLowerCase())) {
      throw FormatException('请求头 $name 重复');
    }
  }
}
