import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/models/model_pricing.dart';
import 'package:world_weaver/src/models/model_provider.dart';

void main() {
  test('calculates input and output cost in integer microdollars', () {
    const price = ModelPrice(
      providerProfileId: 'provider',
      model: 'model',
      inputUsdPerMillion: 1.25,
      outputUsdPerMillion: 5,
    );

    final cost = price.estimateCostMicrousd(
      const ModelUsage(inputTokens: 800, outputTokens: 200, totalTokens: 1000),
    );

    expect(cost, 2000);
    expect(price.estimateCostUsd(const ModelUsage()), 0);
    expect(formatUsdMicros(cost), r'$0.002000');
  });

  test('rejects invalid model prices', () {
    expect(
      () => const ModelPrice(
        providerProfileId: 'provider',
        model: 'model',
        inputUsdPerMillion: -1,
        outputUsdPerMillion: 1,
      ).validate(),
      throwsArgumentError,
    );
  });
}
