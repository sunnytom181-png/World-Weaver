import 'model_provider.dart';

class ModelPrice {
  const ModelPrice({
    required this.providerProfileId,
    required this.model,
    required this.inputUsdPerMillion,
    required this.outputUsdPerMillion,
    this.sourceLabel = '',
  });

  final String providerProfileId;
  final String model;
  final double inputUsdPerMillion;
  final double outputUsdPerMillion;
  final String sourceLabel;

  int estimateCostMicrousd(ModelUsage usage) {
    final input = usage.inputTokens * inputUsdPerMillion;
    final output = usage.outputTokens * outputUsdPerMillion;
    return (input + output).ceil();
  }

  double estimateCostUsd(ModelUsage usage) {
    return estimateCostMicrousd(usage) / 1000000;
  }

  void validate() {
    if (providerProfileId.trim().isEmpty) {
      throw ArgumentError.value(
        providerProfileId,
        'providerProfileId',
        '模型服务不能为空',
      );
    }
    if (model.trim().isEmpty) {
      throw ArgumentError.value(model, 'model', '模型名称不能为空');
    }
    if (!inputUsdPerMillion.isFinite || inputUsdPerMillion < 0) {
      throw ArgumentError.value(
        inputUsdPerMillion,
        'inputUsdPerMillion',
        '输入价格必须是非负有限数值',
      );
    }
    if (!outputUsdPerMillion.isFinite || outputUsdPerMillion < 0) {
      throw ArgumentError.value(
        outputUsdPerMillion,
        'outputUsdPerMillion',
        '输出价格必须是非负有限数值',
      );
    }
  }
}

String formatUsdMicros(int microusd) {
  return '\$${(microusd / 1000000).toStringAsFixed(6)}';
}
