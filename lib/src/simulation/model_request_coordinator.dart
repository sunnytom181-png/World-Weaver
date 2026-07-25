import 'dart:async';

import 'package:uuid/uuid.dart';

import 'model_call_budget.dart';

class ModelOperation {
  const ModelOperation({
    required this.id,
    required this.label,
    required this.startedAt,
  });

  final String id;
  final String label;
  final DateTime startedAt;
}

class ModelOperationHandle {
  ModelOperationHandle._({
    required this.operation,
    required this.cancellation,
    required this._owner,
  });

  final ModelOperation operation;
  final AgentTurnCancellation cancellation;
  final ModelRequestCoordinator _owner;
  bool _completed = false;

  String get id => operation.id;

  void cancel() => _owner.cancel(id);

  void complete() {
    if (_completed) return;
    _completed = true;
    _owner._complete(id);
  }
}

/// Owns every in-flight model operation in the desktop process.
///
/// Individual adapters still cancel by request id. This coordinator groups
/// those request callbacks into user-visible operations such as "run seats" or
/// "test provider", so one global action can stop all of them.
class ModelRequestCoordinator {
  ModelRequestCoordinator({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;
  final Map<String, _ActiveModelOperation> _active = {};
  final StreamController<List<ModelOperation>> _changes =
      StreamController<List<ModelOperation>>.broadcast();
  bool _disposed = false;

  List<ModelOperation> get activeOperations {
    final operations = _active.values
        .map((entry) => entry.operation)
        .toList(growable: false);
    operations.sort((left, right) => left.startedAt.compareTo(right.startedAt));
    return List.unmodifiable(operations);
  }

  Stream<List<ModelOperation>> watchOperations() async* {
    yield activeOperations;
    yield* _changes.stream;
  }

  ModelOperationHandle begin(String label) {
    if (_disposed) throw StateError('模型请求协调器已经关闭');
    final operation = ModelOperation(
      id: _uuid.v4(),
      label: label.trim().isEmpty ? '模型请求' : label.trim(),
      startedAt: DateTime.now().toUtc(),
    );
    final cancellation = AgentTurnCancellation();
    _active[operation.id] = _ActiveModelOperation(
      operation: operation,
      cancellation: cancellation,
    );
    _emit();
    return ModelOperationHandle._(
      operation: operation,
      cancellation: cancellation,
      owner: this,
    );
  }

  bool cancel(String operationId) {
    final entry = _active[operationId];
    if (entry == null) return false;
    entry.cancellation.cancel();
    return true;
  }

  int cancelAll() {
    final entries = _active.values.toList(growable: false);
    for (final entry in entries) {
      entry.cancellation.cancel();
    }
    return entries.length;
  }

  void _complete(String operationId) {
    if (_active.remove(operationId) != null) _emit();
  }

  void _emit() {
    if (!_disposed) _changes.add(activeOperations);
  }

  void dispose() {
    if (_disposed) return;
    cancelAll();
    _active.clear();
    _disposed = true;
    _changes.close();
  }
}

class _ActiveModelOperation {
  const _ActiveModelOperation({
    required this.operation,
    required this.cancellation,
  });

  final ModelOperation operation;
  final AgentTurnCancellation cancellation;
}
