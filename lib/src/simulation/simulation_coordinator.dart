import 'dart:math';

import 'package:collection/collection.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import 'rule_engine.dart';

class StrategicTurnCommitResult {
  const StrategicTurnCommitResult({
    required this.eventId,
    required this.actionCount,
    required this.changedEntityIds,
    required this.conflicts,
    required this.pendingAdjudicationRuleIds,
  });

  final String eventId;
  final int actionCount;
  final List<String> changedEntityIds;
  final List<Map<String, Object?>> conflicts;
  final List<String> pendingAdjudicationRuleIds;
}

class SimulationCoordinator {
  SimulationCoordinator(this.database, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final AppDatabase database;
  final Uuid _uuid;

  Future<String> createScene({
    required String projectId,
    required String branchId,
    required String title,
    required List<String> participantIds,
    String? locationId,
    String? linkedEventId,
    int stepLimit = 20,
  }) async {
    if (participantIds.isEmpty) {
      throw ArgumentError.value(
        participantIds,
        'participantIds',
        '人物场景至少需要一名参与者',
      );
    }
    await _validateParticipants(projectId, participantIds);
    return database.createSimulationRun(
      projectId: projectId,
      branchId: branchId,
      scale: SimulationScale.scene,
      title: title,
      participantIds: participantIds.toSet().toList(growable: false),
      locationId: locationId,
      linkedEventId: linkedEventId,
      stepLimit: stepLimit,
    );
  }

  Future<String> createStrategicTurn({
    required String projectId,
    required String branchId,
    required String title,
    required List<String> participantIds,
    required String timeUnit,
  }) async {
    if (participantIds.isEmpty) {
      throw ArgumentError.value(
        participantIds,
        'participantIds',
        '宏观回合至少需要一个势力',
      );
    }
    await _validateParticipants(projectId, participantIds);
    return database.createSimulationRun(
      projectId: projectId,
      branchId: branchId,
      scale: SimulationScale.strategic,
      title: title,
      participantIds: participantIds.toSet().toList(growable: false),
      timeUnit: timeUnit,
      stepLimit: 1,
    );
  }

  Future<void> pause(String runId) {
    return database.updateSimulationRunStatus(
      runId: runId,
      status: SimulationRunStatus.paused,
    );
  }

  Future<void> resume(String runId) async {
    final record = await database.findSimulationRun(runId);
    if (record == null) throw StateError('推演不存在');
    final run = simulationRunFromRecord(record);
    if (run.status != SimulationRunStatus.paused) {
      throw StateError('只有已暂停的推演可以恢复');
    }
    await database.updateSimulationRunStatus(
      runId: runId,
      status: run.scale == SimulationScale.scene
          ? SimulationRunStatus.active
          : SimulationRunStatus.collecting,
    );
  }

  Future<StrategicTurnCommitResult> commitStrategicTurn({
    required String runId,
    Map<String, String> publicNarratives = const {},
    int? randomSeed,
  }) async {
    final runRecord = await database.findSimulationRun(runId);
    if (runRecord == null) throw StateError('宏观回合不存在');
    final run = simulationRunFromRecord(runRecord);
    if (run.scale != SimulationScale.strategic ||
        run.status != SimulationRunStatus.collecting) {
      throw StateError('宏观回合当前不能结算');
    }
    final project = await database.findProject(run.projectId);
    if (project == null || project.currentBranchId != run.branchId) {
      throw StateError('请切回宏观回合所属历史分支后再结算');
    }
    final actions = await database.loadPendingActions(
      projectId: run.projectId,
      branchId: run.branchId,
      simulationRunId: run.id,
    );
    if (actions.isEmpty) throw StateError('宏观回合还没有待结算命令');

    final rules = (await database.loadEnabledRules(run.projectId))
        .map(
          (record) =>
              RuleDefinition.fromJson(decodeJsonMap(record.definitionJson)),
        )
        .where((rule) => rule.trigger == RuleTrigger.actionSubmitted)
        .toList(growable: false);
    const engine = RuleEngine();
    const deepEquality = DeepCollectionEquality();
    const unorderedEquality = DeepCollectionEquality.unordered();
    final seed = randomSeed ?? Random.secure().nextInt(0x7fffffff);
    final initialActors = <String, WorldEntity>{};
    final currentActors = <String, WorldEntity>{};
    final actionSummaries = <Map<String, Object?>>[];
    final generatedEvents = <SimulationEvent>[];
    final pendingRuleIds = <String>[];
    final perceptionDeltas = <String, Map<String, Object?>>{};
    final publicLines = <String>[];
    final now = DateTime.now().toUtc();
    final summaryEventId = _uuid.v4();
    var ruleSeedOffset = 0;

    for (final record in actions) {
      final action = actionFromRecord(record);
      final actor =
          currentActors[action.actorId] ??
          await _loadActor(run.projectId, action.actorId);
      initialActors.putIfAbsent(action.actorId, () => actor);
      _validateRequestedResources(actor, action.requestedResources);
      var resolvedActor = actor;
      final audits = <Map<String, Object?>>[];
      for (final rule in rules) {
        final ruleSeed = seed + ruleSeedOffset++;
        final resolution = engine.resolve(
          rule: rule,
          actor: resolvedActor,
          randomSeed: ruleSeed,
        );
        final application = engine.apply(
          resolution: resolution,
          entity: resolvedActor,
        );
        resolvedActor = application.entity;
        if (resolution.requiresAdjudication) {
          pendingRuleIds.add(rule.id);
        }
        audits.add({
          'ruleId': rule.id,
          'ruleName': rule.name,
          'conditionsMatched': resolution.conditionsMatched,
          'requiresAdjudication': resolution.requiresAdjudication,
          'succeeded': resolution.succeeded,
          'applied': resolution.shouldApply,
          'explanation': resolution.explanation,
          if (resolution.probability != null)
            'probability': resolution.probability,
          if (resolution.roll != null) 'roll': resolution.roll,
          'randomSeed': ruleSeed,
        });
        for (final generated in application.generatedEventPayloads) {
          generatedEvents.add(
            SimulationEvent(
              id: _uuid.v4(),
              projectId: run.projectId,
              branchId: run.branchId,
              sequence: 0,
              type: generated['type'] as String? ?? 'rule.effect',
              actorId: action.actorId,
              sourceActionId: action.id,
              truePayload: {
                'simulationRunId': run.id,
                'sourceRuleId': generated['sourceRuleId'],
                'payload': generated['payload'],
              },
              publicNarrative: '',
              perceptionDeltas: const {},
              createdAt: now,
              randomSeed: ruleSeed,
            ),
          );
        }
      }
      currentActors[action.actorId] = resolvedActor;
      final publicNarrative = action.visibility == VisibilityLevel.public
          ? (publicNarratives[action.id]?.trim().isNotEmpty == true
                ? publicNarratives[action.id]!.trim()
                : action.intent)
          : '';
      if (publicNarrative.isNotEmpty) publicLines.add(publicNarrative);
      actionSummaries.add({
        'actionId': action.id,
        'actorId': action.actorId,
        'actionType': action.actionType,
        'intent': action.intent,
        'arguments': action.arguments,
        'targetIds': action.targetIds,
        'requestedResources': action.requestedResources,
        'visibility': action.visibility.name,
        'publicNarrative': publicNarrative,
        'ruleEvaluations': audits,
      });
      perceptionDeltas[action.actorId] = {
        'lastAction': action.intent,
        'strategicTurnId': run.id,
        'status': 'committed',
      };
    }

    final stateDiff = <String, Object?>{};
    final changedEntities = <WorldEntity>[];
    for (final entry in currentActors.entries) {
      final before = initialActors[entry.key]!;
      final after = entry.value;
      final changed =
          !deepEquality.equals(before.values, after.values) ||
          !unorderedEquality.equals(before.tags, after.tags);
      if (!changed) continue;
      changedEntities.add(after);
      stateDiff[entry.key] = {
        'before': _stateSnapshot(before),
        'after': _stateSnapshot(after),
      };
    }
    final conflicts = _detectConflicts(
      actions.map(actionFromRecord).toList(growable: false),
    );
    final summaryEvent = SimulationEvent(
      id: summaryEventId,
      projectId: run.projectId,
      branchId: run.branchId,
      sequence: 0,
      type: 'strategic.turn.committed',
      truePayload: {
        'simulationRunId': run.id,
        'title': run.title,
        'timeUnit': run.timeUnit,
        'actions': actionSummaries,
        'conflicts': conflicts,
        if (stateDiff.isNotEmpty) 'stateDiff': stateDiff,
      },
      publicNarrative: publicLines.join('\n'),
      perceptionDeltas: perceptionDeltas,
      createdAt: now,
      randomSeed: seed,
    );
    final knowledge = <KnowledgeFact>[
      for (final record in actions)
        KnowledgeFact(
          id: _uuid.v4(),
          projectId: run.projectId,
          observerId: record.actorId,
          factKey: 'turn:${run.id}:action:${record.id}',
          content: actionFromRecord(record).intent,
          confidence: 1,
          visibility: VisibilityLevel.private,
          discoveredAt: now,
          sourceEventId: summaryEventId,
        ),
    ];
    await database.commitActionBatch(
      actionIds: actions.map((record) => record.id).toList(growable: false),
      events: [summaryEvent, ...generatedEvents],
      materializedEntities: changedEntities,
      knowledge: knowledge,
      completeRunId: run.id,
    );
    return StrategicTurnCommitResult(
      eventId: summaryEventId,
      actionCount: actions.length,
      changedEntityIds: changedEntities
          .map((entity) => entity.id)
          .toList(growable: false),
      conflicts: conflicts,
      pendingAdjudicationRuleIds: pendingRuleIds.toSet().toList(
        growable: false,
      ),
    );
  }

  Future<String> closeScene({
    required String runId,
    required String outcome,
    required String publicNarrative,
  }) async {
    final record = await database.findSimulationRun(runId);
    if (record == null) throw StateError('人物场景不存在');
    final run = simulationRunFromRecord(record);
    if (run.scale != SimulationScale.scene ||
        !{
          SimulationRunStatus.active,
          SimulationRunStatus.paused,
        }.contains(run.status)) {
      throw StateError('人物场景当前不能关闭');
    }
    final project = await database.findProject(run.projectId);
    if (project == null || project.currentBranchId != run.branchId) {
      throw StateError('请切回场景所属历史分支后再关闭');
    }
    final eventId = _uuid.v4();
    final now = DateTime.now().toUtc();
    final event = SimulationEvent(
      id: eventId,
      projectId: run.projectId,
      branchId: run.branchId,
      sequence: 0,
      type: 'scene.closed',
      truePayload: {
        'simulationRunId': run.id,
        'title': run.title,
        'locationId': run.locationId,
        'participantIds': run.participantIds,
        'linkedEventId': run.linkedEventId,
        'outcome': outcome,
        'steps': run.currentStep,
        'macroTimeAdvanced': false,
      },
      publicNarrative: publicNarrative,
      perceptionDeltas: {
        for (final participantId in run.participantIds)
          participantId: {'sceneOutcome': outcome, 'sceneId': run.id},
      },
      createdAt: now,
    );
    final knowledge = [
      for (final participantId in run.participantIds)
        KnowledgeFact(
          id: _uuid.v4(),
          projectId: run.projectId,
          observerId: participantId,
          factKey: 'scene:${run.id}:outcome',
          content: outcome,
          confidence: 1,
          visibility: VisibilityLevel.private,
          discoveredAt: now,
          sourceEventId: eventId,
        ),
    ];
    await database.completeSimulationRun(
      runId: run.id,
      event: event,
      knowledge: knowledge,
    );
    return eventId;
  }

  Future<WorldEntity> _loadActor(String projectId, String actorId) async {
    final record = await database.findEntity(actorId);
    if (record == null || record.projectId != projectId) {
      throw StateError('宏观命令的行动者不存在');
    }
    return entityFromRecord(record);
  }

  Future<void> _validateParticipants(
    String projectId,
    List<String> participantIds,
  ) async {
    final entities = await database.loadEntities(projectId);
    final existing = entities.map((entity) => entity.id).toSet();
    if (!participantIds.every(existing.contains)) {
      throw StateError('至少一个推演参与者不存在');
    }
  }
}

void _validateRequestedResources(
  WorldEntity actor,
  Map<String, num> requested,
) {
  for (final entry in requested.entries) {
    final available = actor.values[entry.key];
    if (available is num && entry.value > available) {
      throw StateError(
        '${actor.name} 的 ${entry.key} 资源不足：'
        '需要 ${entry.value}，可用 $available',
      );
    }
  }
}

List<Map<String, Object?>> _detectConflicts(List<ActionProposal> actions) {
  final conflicts = <Map<String, Object?>>[];
  for (var leftIndex = 0; leftIndex < actions.length; leftIndex++) {
    for (
      var rightIndex = leftIndex + 1;
      rightIndex < actions.length;
      rightIndex++
    ) {
      final left = actions[leftIndex];
      final right = actions[rightIndex];
      final sharedTargets = left.targetIds.toSet().intersection(
        right.targetIds.toSet(),
      );
      final reciprocal =
          left.targetIds.contains(right.actorId) &&
          right.targetIds.contains(left.actorId);
      if (sharedTargets.isEmpty && !reciprocal) continue;
      conflicts.add({
        'actionIds': [left.id, right.id],
        'actorIds': [left.actorId, right.actorId],
        'sharedTargetIds': sharedTargets.toList(growable: false),
        'reciprocal': reciprocal,
      });
    }
  }
  return conflicts;
}

Map<String, Object?> _stateSnapshot(WorldEntity entity) {
  return {
    'values': entity.values,
    'tags': entity.tags.toList(growable: false)..sort(),
  };
}
