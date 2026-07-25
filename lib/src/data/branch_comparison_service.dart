import 'package:collection/collection.dart';

import '../domain/models.dart';
import 'app_database.dart';

enum BranchStateKind {
  entity,
  canonDocument,
  entityType,
  relation,
  rule,
  memorySummary,
  setting,
}

enum BranchChangeKind { leftOnly, rightOnly, modified }

class BranchEventSummary {
  const BranchEventSummary({
    required this.id,
    required this.sequence,
    required this.type,
    required this.publicNarrative,
  });

  final String id;
  final int sequence;
  final String type;
  final String publicNarrative;
}

class BranchStateChange {
  const BranchStateChange({
    required this.stateKind,
    required this.changeKind,
    required this.recordId,
    required this.label,
    required this.changedFields,
    this.left,
    this.right,
  });

  final BranchStateKind stateKind;
  final BranchChangeKind changeKind;
  final String recordId;
  final String label;
  final List<String> changedFields;
  final Object? left;
  final Object? right;
}

class BranchComparison {
  const BranchComparison({
    required this.leftBranch,
    required this.rightBranch,
    required this.commonEventCount,
    required this.commonAncestorEventId,
    required this.leftEvents,
    required this.rightEvents,
    required this.stateChanges,
  });

  final BranchRecord leftBranch;
  final BranchRecord rightBranch;
  final int commonEventCount;
  final String? commonAncestorEventId;
  final List<BranchEventSummary> leftEvents;
  final List<BranchEventSummary> rightEvents;
  final List<BranchStateChange> stateChanges;
}

class BranchComparisonService {
  const BranchComparisonService(this.database);

  final AppDatabase database;

  Future<BranchComparison> compare({
    required String projectId,
    required String leftBranchId,
    required String rightBranchId,
  }) async {
    if (leftBranchId == rightBranchId) {
      throw ArgumentError('请选择两个不同的历史分支');
    }
    final branches = await database.watchBranches(projectId).first;
    final leftBranch = branches
        .where((branch) => branch.id == leftBranchId)
        .firstOrNull;
    final rightBranch = branches
        .where((branch) => branch.id == rightBranchId)
        .firstOrNull;
    if (leftBranch == null || rightBranch == null) {
      throw StateError('比较分支不存在或不属于当前世界');
    }
    final histories = await Future.wait([
      database.loadBranchHistory(leftBranchId),
      database.loadBranchHistory(rightBranchId),
    ]);
    final leftHistory = histories[0];
    final rightHistory = histories[1];
    var commonCount = 0;
    final shortest = leftHistory.length < rightHistory.length
        ? leftHistory.length
        : rightHistory.length;
    while (commonCount < shortest &&
        leftHistory[commonCount].id == rightHistory[commonCount].id) {
      commonCount++;
    }
    final leftState = _materialize(leftHistory);
    final rightState = _materialize(rightHistory);
    final keys = {...leftState.keys, ...rightState.keys}.toList()..sort();
    final changes = <BranchStateChange>[];
    const equality = DeepCollectionEquality();
    for (final key in keys) {
      final left = leftState[key];
      final right = rightState[key];
      if (equality.equals(left, right)) continue;
      final separator = key.indexOf(':');
      final kindName = separator < 0 ? 'setting' : key.substring(0, separator);
      final recordId = separator < 0 ? key : key.substring(separator + 1);
      final kind = enumByName(
        BranchStateKind.values,
        kindName,
        BranchStateKind.setting,
      );
      changes.add(
        BranchStateChange(
          stateKind: kind,
          changeKind: left == null
              ? BranchChangeKind.rightOnly
              : right == null
              ? BranchChangeKind.leftOnly
              : BranchChangeKind.modified,
          recordId: recordId,
          label: _label(kind, recordId, left, right),
          changedFields: _changedFields(left, right),
          left: left,
          right: right,
        ),
      );
    }

    return BranchComparison(
      leftBranch: leftBranch,
      rightBranch: rightBranch,
      commonEventCount: commonCount,
      commonAncestorEventId: commonCount == 0
          ? null
          : leftHistory[commonCount - 1].id,
      leftEvents: leftHistory
          .skip(commonCount)
          .map(_eventSummary)
          .toList(growable: false),
      rightEvents: rightHistory
          .skip(commonCount)
          .map(_eventSummary)
          .toList(growable: false),
      stateChanges: List.unmodifiable(changes),
    );
  }
}

Map<String, Object?> _materialize(List<WorldEventRecord> history) {
  final state = <String, Object?>{};
  for (final event in history) {
    final payload = decodeJsonMap(event.truePayloadJson);
    for (final entry in const {
      'stateDiff': BranchStateKind.entity,
      'canonDocumentDiff': BranchStateKind.canonDocument,
      'entityTypeDiff': BranchStateKind.entityType,
      'relationDiff': BranchStateKind.relation,
      'ruleDiff': BranchStateKind.rule,
      'memorySummaryDiff': BranchStateKind.memorySummary,
    }.entries) {
      final rawDiff = payload[entry.key];
      if (rawDiff is! Map<Object?, Object?>) continue;
      for (final recordEntry in rawDiff.entries) {
        final diff = recordEntry.value;
        if (diff is! Map<Object?, Object?> || !diff.containsKey('after')) {
          continue;
        }
        final key = '${entry.value.name}:${recordEntry.key}';
        final after = diff['after'];
        if (after == null) {
          state.remove(key);
        } else {
          state[key] = _normalize(after);
        }
      }
    }
    final rawSettings = payload['settingsDiff'];
    if (rawSettings is Map<Object?, Object?>) {
      for (final entry in rawSettings.entries) {
        final diff = entry.value;
        if (diff is! Map<Object?, Object?> || !diff.containsKey('after')) {
          continue;
        }
        final key = '${BranchStateKind.setting.name}:${entry.key}';
        final after = diff['after'];
        if (after == null) {
          state.remove(key);
        } else {
          state[key] = _normalize(after);
        }
      }
    }
  }
  return state;
}

Object? _normalize(Object? value) {
  if (value is Map<Object?, Object?>) {
    final entries = value.entries.toList()
      ..sort(
        (left, right) => left.key.toString().compareTo(right.key.toString()),
      );
    return {
      for (final entry in entries)
        entry.key.toString(): _normalize(entry.value),
    };
  }
  if (value is List<Object?>) return value.map(_normalize).toList();
  return value;
}

BranchEventSummary _eventSummary(WorldEventRecord event) => BranchEventSummary(
  id: event.id,
  sequence: event.sequence,
  type: event.eventType,
  publicNarrative: event.publicNarrative,
);

String _label(
  BranchStateKind kind,
  String recordId,
  Object? left,
  Object? right,
) {
  final candidate = right ?? left;
  if (candidate is Map<Object?, Object?>) {
    for (final key in const ['name', 'title', 'type']) {
      final value = candidate[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
  }
  return kind == BranchStateKind.setting
      ? recordId
      : '${kind.name} · $recordId';
}

List<String> _changedFields(Object? left, Object? right) {
  if (left is! Map<Object?, Object?> || right is! Map<Object?, Object?>) {
    return const [];
  }
  const equality = DeepCollectionEquality();
  final keys = {
    ...left.keys.map((key) => key.toString()),
    ...right.keys.map((key) => key.toString()),
  }.toList()..sort();
  return keys
      .where((key) => !equality.equals(left[key], right[key]))
      .toList(growable: false);
}
