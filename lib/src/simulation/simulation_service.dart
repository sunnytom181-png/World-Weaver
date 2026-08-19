import 'dart:math';

import 'package:collection/collection.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import 'rule_engine.dart';
import 'long_term_memory_service.dart';

class ActionCommitResult {
  const ActionCommitResult({
    required this.eventIds,
    required this.appliedRuleIds,
    required this.pendingAdjudicationRuleIds,
    required this.entityChanged,
    required this.relationChanged,
  });

  final List<String> eventIds;
  final List<String> appliedRuleIds;
  final List<String> pendingAdjudicationRuleIds;
  final bool entityChanged;
  final bool relationChanged;
}

class SimulationService {
  SimulationService(this.database, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase database;
  final Uuid _uuid;

  Future<String> submitAction({
    required String projectId,
    required String branchId,
    required String actorId,
    required String actionType,
    required String intent,
    String? simulationRunId,
    List<String> arguments = const [],
    List<String> targetIds = const [],
    Map<String, num> requestedResources = const {},
    int? initiative,
    VisibilityLevel visibility = VisibilityLevel.private,
  }) async {
    final actorRecord = await database.findEntity(actorId);
    if (actorRecord == null || actorRecord.projectId != projectId) {
      throw StateError('行动者不存在或不属于当前世界');
    }
    final actor = entityFromRecord(actorRecord);
    if (simulationRunId != null) {
      final runRecord = await database.findSimulationRun(simulationRunId);
      if (runRecord == null ||
          runRecord.projectId != projectId ||
          runRecord.branchId != branchId) {
        throw StateError('行动所属推演不存在或不在当前历史分支');
      }
      final run = simulationRunFromRecord(runRecord);
      if ({
        SimulationRunStatus.completed,
        SimulationRunStatus.cancelled,
        SimulationRunStatus.paused,
      }.contains(run.status)) {
        throw StateError('当前推演不接受新行动');
      }
      if (run.participantIds.isNotEmpty &&
          !run.participantIds.contains(actorId)) {
        throw StateError('该实体不是当前推演的参与者');
      }
      if (run.scale == SimulationScale.scene &&
          run.currentStep >= run.stepLimit) {
        throw StateError('人物场景已达到步骤上限');
      }
    }
    final action = ActionProposal(
      id: _uuid.v4(),
      projectId: projectId,
      branchId: branchId,
      simulationRunId: simulationRunId,
      actorId: actorId,
      actionType: actionType,
      intent: intent,
      arguments: arguments,
      payload: const {},
      targetIds: targetIds,
      requestedResources: requestedResources,
      initiative: initiative ?? _initiativeOf(actor),
      visibility: visibility,
      status: ActionStatus.awaitingApproval,
      createdAt: DateTime.now().toUtc(),
    );
    await database.saveActionProposal(action);
    return action.id;
  }

  Future<ActionCommitResult> approveAction(
    ActionProposalRecord record, {
    required String publicNarrative,
    String adjudicationNarrative = '',
    int? randomSeed,
  }) async {
    final action = actionFromRecord(record);
    final project = await database.findProject(action.projectId);
    if (project == null) throw StateError('行动所属世界不存在');
    if (project.currentBranchId != action.branchId) {
      throw StateError('行动属于其他历史分支；请切回该分支后再裁定');
    }
    if (action.simulationRunId != null) {
      final runRecord = await database.findSimulationRun(
        action.simulationRunId!,
      );
      if (runRecord == null) throw StateError('行动所属推演不存在');
      final run = simulationRunFromRecord(runRecord);
      if (run.scale == SimulationScale.strategic) {
        throw StateError('宏观回合必须在所有命令就绪后统一结算');
      }
      if (run.status != SimulationRunStatus.active) {
        throw StateError('人物场景当前不是可裁定状态');
      }
      await _ensureSceneQueueHead(action);
    }
    final actorRecord = await database.findEntity(action.actorId);
    if (actorRecord == null || actorRecord.projectId != action.projectId) {
      throw StateError('行动者不存在或不属于当前世界');
    }

    final initialActor = entityFromRecord(actorRecord);
    var materializedActor = initialActor;
    final initialRelations = (await database.loadRelations(
      action.projectId,
    )).map(relationFromRecord).toList(growable: false);
    var materializedRelations = initialRelations;
    final seed = randomSeed ?? Random.secure().nextInt(0x7fffffff);
    final ruleAudits = <Map<String, Object?>>[];
    final appliedRuleIds = <String>[];
    final pendingRuleIds = <String>[];
    final generatedRuleEvents = <Map<String, Object?>>[];
    final ruleRecords = await database.loadEnabledRules(action.projectId);
    final rules =
        ruleRecords
            .map(
              (record) =>
                  RuleDefinition.fromJson(decodeJsonMap(record.definitionJson)),
            )
            .where(
              (rule) => {
                RuleTrigger.actionSubmitted,
                RuleTrigger.eventCommitted,
              }.contains(rule.trigger),
            )
            .toList()
          ..sort(
            (left, right) => _actionTriggerOrder(
              left.trigger,
            ).compareTo(_actionTriggerOrder(right.trigger)),
          );
    const engine = RuleEngine();
    for (var index = 0; index < rules.length; index++) {
      final rule = rules[index];
      final resolution = engine.resolve(
        rule: rule,
        actor: materializedActor,
        randomSeed: seed + index,
        relations: materializedRelations,
      );
      final application = engine.apply(
        resolution: resolution,
        entity: materializedActor,
        relations: materializedRelations,
      );
      materializedActor = application.entity;
      materializedRelations = application.relations;
      generatedRuleEvents.addAll(application.generatedEventPayloads);
      if (resolution.shouldApply) appliedRuleIds.add(rule.id);
      if (resolution.requiresAdjudication) pendingRuleIds.add(rule.id);
      ruleAudits.add({
        'trigger': rule.trigger.name,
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
        'randomSeed': seed + index,
      });
    }

    const deepEquality = DeepCollectionEquality();
    const unorderedEquality = DeepCollectionEquality.unordered();
    final entityChanged =
        !deepEquality.equals(initialActor.values, materializedActor.values) ||
        !unorderedEquality.equals(initialActor.tags, materializedActor.tags);
    final initialRelationMap = {
      for (final relation in initialRelations) relation.id: relation,
    };
    final changedRelations = materializedRelations
        .where(
          (relation) => !deepEquality.equals(
            initialRelationMap[relation.id]?.values,
            relation.values,
          ),
        )
        .toList(growable: false);
    final relationDiff = {
      for (final relation in changedRelations)
        relation.id: {
          'before': _relationSnapshot(initialRelationMap[relation.id]!),
          'after': _relationSnapshot(relation),
        },
    };
    final eventId = _uuid.v4();
    final now = DateTime.now().toUtc();
    final event = SimulationEvent(
      id: eventId,
      projectId: action.projectId,
      branchId: action.branchId,
      sequence: 0,
      type: action.actionType,
      actorId: action.actorId,
      sourceActionId: action.id,
      truePayload: {
        'intent': action.intent,
        'arguments': action.arguments,
        'targets': action.targetIds,
        'resources': action.requestedResources,
        if (adjudicationNarrative.trim().isNotEmpty)
          'adjudicationNarrative': adjudicationNarrative.trim(),
        'ruleEvaluations': ruleAudits,
        if (entityChanged)
          'stateDiff': {
            action.actorId: {
              'before': _stateSnapshot(initialActor),
              'after': _stateSnapshot(materializedActor),
            },
          },
        if (relationDiff.isNotEmpty) 'relationDiff': relationDiff,
      },
      publicNarrative: action.visibility == VisibilityLevel.public
          ? publicNarrative
          : '',
      perceptionDeltas: {
        action.actorId: {'lastAction': action.intent, 'status': 'approved'},
      },
      createdAt: now,
      randomSeed: rules.isEmpty ? null : seed,
    );
    final events = <SimulationEvent>[event];
    for (final generated in generatedRuleEvents) {
      final rawPayload = generated['payload'];
      events.add(
        SimulationEvent(
          id: _uuid.v4(),
          projectId: action.projectId,
          branchId: action.branchId,
          sequence: 0,
          type: generated['type'] as String? ?? 'rule.effect',
          actorId: action.actorId,
          sourceActionId: action.id,
          truePayload: {
            'sourceRuleId': generated['sourceRuleId'],
            'trigger': rules
                .firstWhere((rule) => rule.id == generated['sourceRuleId'])
                .trigger
                .name,
            'payload': rawPayload,
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: now,
          randomSeed: seed,
        ),
      );
    }
    final knowledge = KnowledgeFact(
      id: _uuid.v4(),
      projectId: action.projectId,
      observerId: action.actorId,
      factKey: 'event:$eventId:own-action',
      content: action.intent,
      confidence: 1,
      visibility: VisibilityLevel.private,
      discoveredAt: now,
      sourceEventId: eventId,
    );
    await database.commitAction(
      actionId: action.id,
      events: events,
      materializedEntity: entityChanged ? materializedActor : null,
      materializedRelations: changedRelations,
      knowledge: [knowledge],
    );
    await LongTermMemoryService(database).refreshStageSummary(
      projectId: action.projectId,
      branchId: action.branchId,
    );
    return ActionCommitResult(
      eventIds: events.map((item) => item.id).toList(growable: false),
      appliedRuleIds: appliedRuleIds,
      pendingAdjudicationRuleIds: pendingRuleIds,
      entityChanged: entityChanged,
      relationChanged: changedRelations.isNotEmpty,
    );
  }

  Future<void> rejectAction(ActionProposalRecord record) async {
    final action = actionFromRecord(record);
    await _ensureSceneQueueHead(action);
    await database.updateActionStatus(
      actionId: record.id,
      status: ActionStatus.rejected,
    );
  }

  Future<void> _ensureSceneQueueHead(ActionProposal action) async {
    final runId = action.simulationRunId;
    if (runId == null) return;
    final runRecord = await database.findSimulationRun(runId);
    if (runRecord == null) throw StateError('行动所属推演不存在');
    final run = simulationRunFromRecord(runRecord);
    if (run.scale != SimulationScale.scene) return;
    final queue = await database.loadPendingActions(
      projectId: action.projectId,
      branchId: action.branchId,
      simulationRunId: runId,
    );
    if (queue.isEmpty || queue.first.id != action.id) {
      throw StateError('请先裁定人物行动队列中主动性更高的行动');
    }
  }

  Future<int> setSeatMode({
    required WorldEntityRecord record,
    required ControllerMode mode,
  }) {
    return database.transaction(() async {
      final entity = entityFromRecord(record);
      final project = await database.findProject(entity.projectId);
      if (project == null) throw StateError('席位所属世界不存在');
      final resolvedMode = await _resolvedSeatMode(
        entity: entity,
        requestedMode: mode,
        branchId: project.currentBranchId,
      );
      final seat = AgentSeat(
        mode: resolvedMode,
        providerProfileId: entity.seat.providerProfileId,
        model: entity.seat.model,
        systemPrompt: entity.seat.systemPrompt,
        goals: entity.seat.goals,
        maxOutputTokens: entity.seat.maxOutputTokens,
        temperature: entity.seat.temperature,
        fallbackProviderProfileId: entity.seat.fallbackProviderProfileId,
        fallbackModel: entity.seat.fallbackModel,
        fallbackEnabled: entity.seat.fallbackEnabled,
      );
      final updated = entity.copyWith(seat: seat);
      final sequence = await database.commitEntityChange(
        updated,
        eventType: 'control.seat.changed',
      );
      await _createHandoffIfNeeded(
        before: entity,
        after: updated,
        branchId: project.currentBranchId,
      );
      return sequence;
    });
  }

  Future<int> configureSeat({
    required WorldEntityRecord record,
    required AgentSeat seat,
  }) {
    return database.transaction(() async {
      final entity = entityFromRecord(record);
      final project = await database.findProject(entity.projectId);
      if (project == null) throw StateError('席位所属世界不存在');
      final updated = entity.copyWith(seat: seat);
      final sequence = await database.commitEntityChange(
        updated,
        eventType: 'control.seat.configured',
      );
      await _createHandoffIfNeeded(
        before: entity,
        after: updated,
        branchId: project.currentBranchId,
      );
      return sequence;
    });
  }

  Future<void> _createHandoffIfNeeded({
    required WorldEntity before,
    required WorldEntity after,
    required String branchId,
  }) async {
    final crossedHumanBoundary =
        (before.seat.mode == ControllerMode.human) !=
        (after.seat.mode == ControllerMode.human);
    if (!crossedHumanBoundary) return;
    await LongTermMemoryService(database).createHandoffSummary(
      actor: after,
      branchId: branchId,
      returningToAi: after.seat.mode != ControllerMode.human,
    );
  }

  Future<ControllerMode> _resolvedSeatMode({
    required WorldEntity entity,
    required ControllerMode requestedMode,
    required String branchId,
  }) async {
    if (entity.seat.mode != ControllerMode.human ||
        requestedMode != ControllerMode.aiAssist) {
      return requestedMode;
    }
    final history = await database.loadBranchHistory(branchId);
    for (final record in history.reversed) {
      if (record.eventType != 'control.seat.changed') continue;
      final payload = decodeJsonMap(record.truePayloadJson);
      final rawStateDiff = payload['stateDiff'];
      if (rawStateDiff is! Map<Object?, Object?>) continue;
      final rawDiff = rawStateDiff[entity.id];
      if (rawDiff is! Map<Object?, Object?>) continue;
      final before = rawDiff['before'];
      final after = rawDiff['after'];
      if (before is! Map<Object?, Object?> || after is! Map<Object?, Object?>) {
        continue;
      }
      final beforeSeat = before['seat'];
      final afterSeat = after['seat'];
      if (beforeSeat is! Map<Object?, Object?> ||
          afterSeat is! Map<Object?, Object?> ||
          afterSeat['mode'] != ControllerMode.human.name) {
        continue;
      }
      final previous = enumByName(
        ControllerMode.values,
        beforeSeat['mode'],
        ControllerMode.aiAssist,
      );
      return previous == ControllerMode.human
          ? ControllerMode.aiAssist
          : previous;
    }
    return requestedMode;
  }
}

int _actionTriggerOrder(RuleTrigger trigger) => switch (trigger) {
  RuleTrigger.actionSubmitted => 0,
  RuleTrigger.eventCommitted => 1,
  _ => 2,
};

int _initiativeOf(WorldEntity actor) {
  for (final key in const ['initiative', '主动性']) {
    final value = actor.values[key];
    if (value is num) return value.toInt();
  }
  return 0;
}

Map<String, Object?> _stateSnapshot(WorldEntity entity) {
  return {
    'values': entity.values,
    'tags': entity.tags.toList(growable: false)..sort(),
  };
}

Map<String, Object?> _relationSnapshot(RelationEdge relation) {
  return {
    'id': relation.id,
    'projectId': relation.projectId,
    'sourceId': relation.sourceId,
    'targetId': relation.targetId,
    'type': relation.type,
    'values': relation.values,
    'visibility': relation.visibility.name,
  };
}
