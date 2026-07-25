import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import 'model_provider.dart';

typedef StructuredModelInvocation = Future<StructuredModelResult> Function();

enum ModelFailureKind {
  cancelled,
  timeout,
  rateLimited,
  refused,
  contextLength,
  invalidResponse,
  server,
  authentication,
  unknown,
}

class ModelFailoverResult {
  const ModelFailoverResult({
    required this.result,
    required this.usedFallback,
    this.primaryError,
  });

  final StructuredModelResult result;
  final bool usedFallback;
  final Object? primaryError;
}

class ModelFailoverException implements Exception {
  const ModelFailoverException({
    required this.primaryError,
    required this.fallbackError,
  });

  final Object primaryError;
  final Object fallbackError;

  @override
  String toString() => '主模型和备用模型均未能生成有效结果';
}

Future<ModelFailoverResult> generateStructuredWithFailover({
  required StructuredModelInvocation primary,
  StructuredModelInvocation? fallback,
}) async {
  try {
    return ModelFailoverResult(result: await primary(), usedFallback: false);
  } on Object catch (primaryError) {
    final failureKind = classifyModelFailure(primaryError);
    final canFallback =
        fallback != null && fallbackEligibleFailureKinds.contains(failureKind);
    if (!canFallback) rethrow;
    try {
      return ModelFailoverResult(
        result: await fallback(),
        usedFallback: true,
        primaryError: primaryError,
      );
    } on Object catch (fallbackError) {
      throw ModelFailoverException(
        primaryError: primaryError,
        fallbackError: fallbackError,
      );
    }
  }
}

const fallbackEligibleFailureKinds = {
  ModelFailureKind.timeout,
  ModelFailureKind.rateLimited,
  ModelFailureKind.refused,
  ModelFailureKind.contextLength,
  ModelFailureKind.invalidResponse,
  ModelFailureKind.server,
};

ModelFailureKind classifyModelFailure(Object error) {
  if (error is TimeoutException) return ModelFailureKind.timeout;
  if (error is FormatException) return ModelFailureKind.invalidResponse;
  if (error is DioException) {
    return switch (error.type) {
      DioExceptionType.cancel => ModelFailureKind.cancelled,
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => ModelFailureKind.timeout,
      _ => _classifyDioResponse(error),
    };
  }
  final normalized = error.toString().toLowerCase();
  if (_containsAny(normalized, const [
    'context_length',
    'context length',
    '上下文',
  ])) {
    return ModelFailureKind.contextLength;
  }
  if (_containsAny(normalized, const ['refusal', 'refused', '拒绝'])) {
    return ModelFailureKind.refused;
  }
  return ModelFailureKind.unknown;
}

ModelFailureKind _classifyDioResponse(DioException error) {
  final status = error.response?.statusCode;
  if (status == 401 || status == 403) {
    return ModelFailureKind.authentication;
  }
  if (status == 408) return ModelFailureKind.timeout;
  if (status == 429) return ModelFailureKind.rateLimited;
  if (status != null && status >= 500) return ModelFailureKind.server;
  final responseText = _responseText(error.response?.data).toLowerCase();
  if (_containsAny(responseText, const [
    'context_length',
    'context length',
    'maximum context',
    '上下文',
  ])) {
    return ModelFailureKind.contextLength;
  }
  if (_containsAny(responseText, const [
    'refusal',
    'refused',
    'content policy',
    'safety',
    '拒绝',
  ])) {
    return ModelFailureKind.refused;
  }
  if (status == 400 || status == 413 || status == 422) {
    return ModelFailureKind.invalidResponse;
  }
  return ModelFailureKind.unknown;
}

String _responseText(Object? value) {
  if (value == null) return '';
  if (value is String) return value;
  try {
    return jsonEncode(value);
  } on Object {
    return value.toString();
  }
}

bool _containsAny(String value, Iterable<String> candidates) {
  return candidates.any(value.contains);
}
