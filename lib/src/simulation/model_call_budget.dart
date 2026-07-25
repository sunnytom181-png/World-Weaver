import '../models/model_provider.dart';
import '../models/model_pricing.dart';

enum ModelBudgetStopReason { tokenLimit, costLimit, unknownPrice }

class ModelBudgetException implements Exception {
  const ModelBudgetException(this.reason, this.message);

  final ModelBudgetStopReason reason;
  final String message;

  @override
  String toString() => message;
}

class ModelCallDescriptor {
  const ModelCallDescriptor({
    required this.requestId,
    required this.projectId,
    required this.branchId,
    required this.simulationRunId,
    required this.providerProfileId,
    required this.providerKind,
    required this.model,
    required this.estimatedUsage,
    required this.fallback,
  });

  final String requestId;
  final String projectId;
  final String branchId;
  final String? simulationRunId;
  final String providerProfileId;
  final String providerKind;
  final String model;
  final ModelUsage estimatedUsage;
  final bool fallback;
}

class ModelCallPermit {
  const ModelCallPermit({
    required this.id,
    required this.descriptor,
    required this.estimatedCostMicrousd,
    required this.price,
  });

  final String id;
  final ModelCallDescriptor descriptor;
  final int? estimatedCostMicrousd;
  final ModelPrice? price;
}

abstract interface class ModelCallBudget {
  Future<ModelCallPermit> reserve(ModelCallDescriptor descriptor);

  Future<void> settle(
    ModelCallPermit permit, {
    required ModelUsage? actualUsage,
    required bool succeeded,
    required String outcome,
  });
}

class AgentTurnCancellation {
  bool _cancelled = false;
  final Map<String, void Function()> _active = {};

  bool get isCancelled => _cancelled;

  void throwIfCancelled() {
    if (_cancelled) throw const AgentTurnCancelled();
  }

  void register(String requestId, void Function() cancel) {
    throwIfCancelled();
    _active[requestId] = cancel;
  }

  void unregister(String requestId) {
    _active.remove(requestId);
  }

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    final callbacks = _active.values.toList(growable: false);
    _active.clear();
    for (final callback in callbacks) {
      try {
        callback();
      } on Object {
        // A provider-specific cancellation failure must not prevent the
        // remaining in-flight requests from receiving cancellation.
      }
    }
  }
}

class AgentTurnCancelled implements Exception {
  const AgentTurnCancelled();

  @override
  String toString() => '自动运行已暂停';
}
