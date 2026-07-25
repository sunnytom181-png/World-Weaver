import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';

class LongTermMemoryService {
  LongTermMemoryService(this.database, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final AppDatabase database;
  final Uuid _uuid;

  Future<MemorySummary?> refreshStageSummary({
    required String projectId,
    required String branchId,
    int minimumEventCount = 20,
    bool includePartial = false,
  }) async {
    if (minimumEventCount < 1) {
      throw ArgumentError.value(
        minimumEventCount,
        'minimumEventCount',
        '摘要窗口必须大于零',
      );
    }
    final project = await database.findProject(projectId);
    if (project == null || project.currentBranchId != branchId) {
      throw StateError('只能为当前历史分支生成长期摘要');
    }
    final history = await database.loadBranchHistory(branchId);
    if (history.isEmpty) return null;
    final summaries = await database.loadMemorySummaries(
      projectId: projectId,
      branchId: branchId,
      kind: MemorySummaryKind.stage,
    );
    final summaryIds = summaries.map((summary) => summary.id).toSet();
    var lastSummaryEventSequence = 0;
    for (final event in history) {
      if (event.eventType != 'memory.summary.created') continue;
      final summaryId = decodeJsonMap(event.truePayloadJson)['summaryId'];
      if (summaryId is String && summaryIds.contains(summaryId)) {
        lastSummaryEventSequence = event.sequence;
      }
    }
    final pending = history
        .where((event) => event.sequence > lastSummaryEventSequence)
        .toList(growable: false);
    if (pending.isEmpty ||
        (!includePartial && pending.length < minimumEventCount)) {
      return null;
    }

    final now = DateTime.now().toUtc();
    final summary = MemorySummary(
      id: _uuid.v4(),
      projectId: projectId,
      branchId: branchId,
      kind: MemorySummaryKind.stage,
      title: '阶段摘要 · 事件 ${pending.first.sequence}–${pending.last.sequence}',
      content: _buildPublicSummary(pending),
      startSequence: pending.first.sequence,
      endSequence: pending.last.sequence,
      sourceEventIds: pending.map((event) => event.id).toList(growable: false),
      visibility: VisibilityLevel.public,
      createdAt: now,
    );
    await database.commitMemorySummary(summary);
    return summary;
  }

  Future<List<MemorySummary>> retrieve({
    required String projectId,
    required String branchId,
    String query = '',
    int limit = 4,
  }) async {
    if (limit < 1 || limit > 20) {
      throw ArgumentError.value(limit, 'limit', '摘要数量必须在 1–20 之间');
    }
    final records = await database.loadMemorySummaries(
      projectId: projectId,
      branchId: branchId,
      kind: MemorySummaryKind.stage,
    );
    final terms = _terms(query);
    final summaries = records.map(memorySummaryFromRecord).toList();
    summaries.sort((left, right) {
      final byScore = _score(right, terms).compareTo(_score(left, terms));
      if (byScore != 0) return byScore;
      return right.endSequence.compareTo(left.endSequence);
    });
    return summaries.take(limit).toList(growable: false);
  }
}

String _buildPublicSummary(List<WorldEventRecord> events) {
  final lines = <String>[];
  for (final event in events) {
    if (event.eventType == 'memory.summary.created') continue;
    final payload = decodeJsonMap(event.truePayloadJson);
    final publicNarrative = event.publicNarrative.trim();
    final detail = publicNarrative.isNotEmpty
        ? publicNarrative
        : _safeEventDetail(event.eventType, payload);
    lines.add('- #${event.sequence} $detail');
  }
  if (lines.isEmpty) {
    return '本阶段只有系统维护事件，没有可公开叙述的新事实。';
  }
  const maximumCharacters = 6000;
  final buffer = StringBuffer();
  for (final line in lines) {
    if (buffer.length + line.length + 1 > maximumCharacters) {
      buffer.writeln('- 后续事件已省略，可从正式事件历史检索。');
      break;
    }
    buffer.writeln(line);
  }
  return buffer.toString().trimRight();
}

String _safeEventDetail(String eventType, Map<String, Object?> payload) {
  final label =
      payload['recordName'] ??
      payload['title'] ??
      payload['entityName'] ??
      payload['summaryId'];
  return label is String && label.trim().isNotEmpty
      ? '$eventType · ${label.trim()}'
      : eventType;
}

Set<String> _terms(String query) {
  return query
      .toLowerCase()
      .split(RegExp(r'[\s,，。；;：:、]+'))
      .map((term) => term.trim())
      .where((term) => term.length >= 2)
      .toSet();
}

int _score(MemorySummary summary, Set<String> terms) {
  if (terms.isEmpty) return 0;
  final haystack = '${summary.title}\n${summary.content}'.toLowerCase();
  return terms.where(haystack.contains).length;
}
