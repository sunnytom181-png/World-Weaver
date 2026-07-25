import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/models/model_failover.dart';
import 'package:world_weaver/src/models/model_provider.dart';

void main() {
  test(
    'uses the explicitly supplied fallback exactly once for invalid output',
    () async {
      var primaryCalls = 0;
      var fallbackCalls = 0;

      final result = await generateStructuredWithFailover(
        primary: () async {
          primaryCalls++;
          throw const FormatException('invalid structured output');
        },
        fallback: () async {
          fallbackCalls++;
          return _result('fallback');
        },
      );

      expect(result.usedFallback, isTrue);
      expect(result.result.value['source'], 'fallback');
      expect(result.primaryError, isA<FormatException>());
      expect(primaryCalls, 1);
      expect(fallbackCalls, 1);
    },
  );

  test('never falls back after user cancellation', () async {
    var fallbackCalls = 0;
    final error = DioException(
      requestOptions: RequestOptions(path: '/cancelled'),
      type: DioExceptionType.cancel,
    );

    await expectLater(
      generateStructuredWithFailover(
        primary: () async => throw error,
        fallback: () async {
          fallbackCalls++;
          return _result('fallback');
        },
      ),
      throwsA(same(error)),
    );
    expect(fallbackCalls, 0);
  });

  test('never falls back after authentication failure', () async {
    var fallbackCalls = 0;
    final request = RequestOptions(path: '/unauthorized');
    final error = DioException.badResponse(
      statusCode: 401,
      requestOptions: request,
      response: Response<void>(requestOptions: request, statusCode: 401),
    );

    await expectLater(
      generateStructuredWithFailover(
        primary: () async => throw error,
        fallback: () async {
          fallbackCalls++;
          return _result('fallback');
        },
      ),
      throwsA(same(error)),
    );
    expect(fallbackCalls, 0);
  });

  test('reports a closed failure after one failed fallback attempt', () async {
    var fallbackCalls = 0;

    await expectLater(
      generateStructuredWithFailover(
        primary: () async => throw const FormatException('primary invalid'),
        fallback: () async {
          fallbackCalls++;
          throw const FormatException('fallback invalid');
        },
      ),
      throwsA(
        isA<ModelFailoverException>().having(
          (error) => error.toString(),
          'safe message',
          isNot(contains('primary invalid')),
        ),
      ),
    );
    expect(fallbackCalls, 1);
  });

  test('classifies timeout, rate limit, context and refusal contracts', () {
    final request = RequestOptions(path: '/model');
    final rateLimited = DioException.badResponse(
      statusCode: 429,
      requestOptions: request,
      response: Response<void>(requestOptions: request, statusCode: 429),
    );
    final contextError = DioException.badResponse(
      statusCode: 400,
      requestOptions: request,
      response: Response<Map<String, Object?>>(
        requestOptions: request,
        statusCode: 400,
        data: const {
          'error': {'code': 'context_length_exceeded'},
        },
      ),
    );
    final streamedBadRequest = DioException.badResponse(
      statusCode: 400,
      requestOptions: request,
      response: Response<ResponseBody>(
        requestOptions: request,
        statusCode: 400,
        data: ResponseBody.fromString(
          '{"error":{"code":"context_length_exceeded"}}',
          400,
        ),
      ),
    );

    expect(classifyModelFailure(rateLimited), ModelFailureKind.rateLimited);
    expect(classifyModelFailure(contextError), ModelFailureKind.contextLength);
    expect(
      classifyModelFailure(streamedBadRequest),
      ModelFailureKind.invalidResponse,
    );
    expect(
      classifyModelFailure(TimeoutException('provider timed out')),
      ModelFailureKind.timeout,
    );
    expect(
      classifyModelFailure(const FormatException('bad JSON')),
      ModelFailureKind.invalidResponse,
    );
    expect(
      classifyModelFailure(StateError('provider refusal')),
      ModelFailureKind.refused,
    );
  });
}

StructuredModelResult _result(String source) => StructuredModelResult(
  value: {'source': source},
  rawText: '{"source":"$source"}',
  repairAttempts: 0,
);
