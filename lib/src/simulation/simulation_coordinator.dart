import 'dart:math';

import 'package:collection/collection.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import 'rule_engine.dart';
import 'long_term_memory_service.dart';

class StrategicConflict {
  const StrategicConflict({
    required this.id,
    required this.actionIds,
    required this.actorIds,
    required this.sharedTargetIds,
    required this.reciprocal,
  });

  final String id;
  final List<String> actionIds;
  final List<String> actorIds;
  final List<String> sharedTargetIds;
  final bool reciprocal;

  Map<String, Object?> toJson(Map<String, bool> actionDecisions) {
    final acceptedActionIds = actionIds
        .where((actionId) => actionDecisions[actionId] ?? true)
        .toList(growable: false);
    final resolution = switch (acceptedActionIds.length) {
      0 => 'rejectAll',
      1 => 'prioritize',
      _ => 'allowAll',
    };
    return {
      'id': id,
      'actionIds': actionIds,
      'actorIds': actorIds,
      'sharedTargetIds': sharedTargetIds,
      'reciprocal': reciprocal,
      'resolution': resolution,
      'acceptedActionIds': acceptedActionIds,
    };
  }
}

class StrategicRuleAdjudication {
  const StrategicRuleAdjudication({
    required this.id,
    required this.actionId,
    required this.actorId,
    required this.ruleId,
    required this.ruleName,
    required this.resolver,
    required this.explanation,
  });

  final String id;
  final String actionId;
  final String actorId;
  final String ruleId;
  final String ruleName;
  final RuleResolver resolver;
  final String explanation;
}

class StrategicTurnPreview {
  const StrategicTurnPreview({
    required this.runId,
    required this.randomSeed,
    required this.actions,
    required this.conflicts,
    required this.ruleAdjudications,
    required this.validationIssues,
  });

  final String runId;
  final int randomSeed;
  final List<ActionProposal> actions;
  final List<StrategicConflict> conflicts;
  final List<StrategicRuleAdjudication> ruleAdjudications;
  final Map<String, String> validationIssues;

  bool get requiresAdjudication =>
      conflicts.isNotEmpty ||
      ruleAdjudications.isNotEmpty ||
      validationIssues.isNotEmpty;
}

class StrategicTurnAdjudication {
  const StrategicTurnAdjudication({
    this.actionDecisions = const {},
    this.ruleDecisions = const {},
  });

  final Map<String, bool> actionDecisions;
  final Map<String, bool> ruleDecisions;
}

class StrategicTurnCommitResult {
  const StrategicTurnCommitResult({
    required this.eventId,
    required this.actionCount,
    required this.committedActionCount,
    required this.rejectedActionCount,
    required this.changedEntityIds,
    required this.conflicts,
    required this.pendingAdjudicationRuleIds,
    required this.adjudicatedRuleIds,
    required this.worldTime,
  });

  final String eventId;
  final int actionCount;
  final int committedActionCount;
  final int rejectedActionCount;
  final List<String> changedEntityIds;
  final List<StrategicConflict> conflicts;
  final List<String> pendingAdjudicationRuleIds;
  final List<String> adjudicatedRuleIds;
  final WorldClockState worldTime;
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

  Future<StrategicTurnPreview> previewStrategicTurn({
    required String runId,
    int? randomSeed,
  }) async {
    final context = await _loadStrategicTurn(runId);
    return _buildStrategicPreview(
      context,
      randomSeed ?? Random.secure().nextInt(0x7fffffff),
    );
  }

  Future<StrategicTurnCommitResult> commitStrategicTurn({
    required String runId,
    StrategicTurnAdjudication adjudication = const StrategicTurnAdjudication(),
    Map<String, String> publicNarratives = const {},
    int? randomSeed,
  }) async {
    final context = await _loadStrategicTurn(runId);
    final preview = await _buildStrategicPreview(
      context,
      randomSeed ?? Random.secure().nextInt(0x7fffffff),
    );
    final actionIds = preview.actions.map((action) => action.id).toSet();
    if (!actionIds.containsAll(adjudication.actionDecisions.keys)) {
      throw ArgumentError('裁定包含不属于当前宏观回合的行动');
    }
    final conflictActionIds = preview.conflicts
        .expand((conflict) => conflict.actionIds)
        .toSet();
    final undecidedConflictActions = conflictActionIds.where(
      (actionId) => !adjudication.actionDecisions.containsKey(actionId),
    );
    if (undecidedConflictActions.isNotEmpty) {
      throw StateError('仍有冲突行动尚未明确放行或驳回');
    }
    for (final entry in preview.validationIssues.entries) {
      if (adjudication.actionDecisions[entry.key] != false) {
        throw StateError('资源检查未通过：${entry.value}');
      }
    }
    final acceptedActions = preview.actions
        .where((action) => adjudication.actionDecisions[action.id] ?? true)
        .toList(growable: false);
    final rejectedActions = preview.actions
        .where((action) => adjudication.actionDecisions[action.id] == false)
        .toList(growable: false);
    final requiredRuleDecisions = preview.ruleAdjudications
        .where(
          (request) =>
              acceptedActions.any((action) => action.id == request.actionId),
        )
        .toList(growable: false);
    final missingRuleDecisions = requiredRuleDecisions.where(
      (request) => !adjudication.ruleDecisions.containsKey(request.id),
    );
    if (missingRuleDecisions.isNotEmpty) {
      throw StateError('仍有人工或 AI 建议规则尚未完成裁定');
    }

    final run = context.run;
    final project = await database.findProject(run.projectId);
    if (project == null) throw StateError('宏观回合所属世界不存在');
    final beforeClock = database.worldClockFromProject(project);
    final timeUnit = run.timeUnit?.trim().isNotEmpty == true
        ? run.timeUnit!.trim()
        : beforeClock.unit;
    final afterClock = WorldClockState(
      step: beforeClock.step + 1,
      unit: timeUnit,
      lastAdvancedRunId: run.id,
    );
    final rules = context.rules;
    const engine = RuleEngine();
    const deepEquality = DeepCollectionEquality();
    const unorderedEquality = DeepCollectionEquality.unordered();
    final seed = preview.randomSeed;
    final initialActors = <String, WorldEntity>{};
    final currentActors = <String, WorldEntity>{};
    final initialRelations = context.relations;
    var currentRelations = initialRelations;
    final actionSummaries = <Map<String, Object?>>[];
    final generatedEvents = <SimulationEvent>[];
    final adjudicatedRuleIds = <String>[];
    final perceptionDeltas = <String, Map<String, Object?>>{};
    final publicLines = <String>[];
    final now = DateTime.now().toUtc();
    final summaryEventId = _uuid.v4();
    var ruleSeedOffset = 0;

    for (final action in preview.actions) {
      final accepted = adjudication.actionDecisions[action.id] ?? true;
      if (!accepted) {
        ruleSeedOffset += rules.length;
        actionSummaries.add({
          'actionId': action.id,
          'actorId': action.actorId,
          'actionType': action.actionType,
          'intent': action.intent,
          'arguments': action.arguments,
          'targetIds': action.targetIds,
          'requestedResources': action.requestedResources,
          'visibility': action.visibility.name,
          'status': 'rejected',
          'publicNarrative': '',
          'ruleEvaluations': const <Object?>[],
        });
        perceptionDeltas[action.actorId] = {
          'lastAction': action.intent,
          'strategicTurnId': run.id,
          'status': 'rejected',
        };
        continue;
      }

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
          relations: currentRelations,
        );
        final adjudicationId = _ruleAdjudicationId(action.id, rule.id);
        final decision = resolution.requiresAdjudication
            ? adjudication.ruleDecisions[adjudicationId]
            : null;
        if (resolution.requiresAdjudication && decision == null) {
          throw StateError('规则「${rule.name}」尚未完成裁定');
        }
        final effectiveResolution = resolution.requiresAdjudication
            ? RuleResolution(
                rule: rule,
                conditionsMatched: resolution.conditionsMatched,
                requiresAdjudication: false,
                succeeded: decision!,
                explanation: decision
                    ? '裁定通过：应用「${rule.name}」'
                    : '裁定驳回：跳过「${rule.name}」',
              )
            : resolution;
        final application = engine.apply(
          resolution: effectiveResolution,
          entity: resolvedActor,
          relations: currentRelations,
        );
        resolvedActor = application.entity;
        currentRelations = application.relations;
        if (resolution.requiresAdjudication) {
          adjudicatedRuleIds.add(rule.id);
        }
        audits.add({
          'ruleId': rule.id,
          'ruleName': rule.name,
          'conditionsMatched': resolution.conditionsMatched,
          'requiresAdjudication': resolution.requiresAdjudication,
          if (decision != null)
            'adjudicationDecision': decision ? 'apply' : 'skip',
          'succeeded': effectiveResolution.succeeded,
          'applied': effectiveResolution.shouldApply,
          'explanation': effectiveResolution.explanation,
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
        'status': 'committed',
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
    final initialRelationMap = {
      for (final relation in initialRelations) relation.id: relation,
    };
    final changedRelations = currentRelations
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
    final conflictPayloads = preview.conflicts
        .map((conflict) => conflict.toJson(adjudication.actionDecisions))
        .toList(growable: false);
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
        'conflicts': conflictPayloads,
        if (stateDiff.isNotEmpty) 'stateDiff': stateDiff,
        if (relationDiff.isNotEmpty) 'relationDiff': relationDiff,
        'worldTime': afterClock.toJson(),
        'settingsDiff': {
          'worldClock': {
            'before': beforeClock.toJson(),
            'after': afterClock.toJson(),
          },
        },
      },
      publicNarrative: publicLines.join('\n'),
      perceptionDeltas: perceptionDeltas,
      createdAt: now,
      randomSeed: seed,
    );
    final knowledge = <KnowledgeFact>[
      for (final action in preview.actions)
        KnowledgeFact(
          id: _uuid.v4(),
          projectId: run.projectId,
          observerId: action.actorId,
          factKey: 'turn:${run.id}:action:${action.id}',
          content: action.intent,
          confidence: 1,
          visibility: VisibilityLevel.private,
          discoveredAt: now,
          sourceEventId: summaryEventId,
        ),
    ];
    await database.commitActionBatch(
      actionIds: acceptedActions
          .map((action) => action.id)
          .toList(growable: false),
      rejectedActionIds: rejectedActions
          .map((action) => action.id)
          .toList(growable: false),
      events: [summaryEvent, ...generatedEvents],
      materializedEntities: changedEntities,
      materializedRelations: changedRelations,
      knowledge: knowledge,
      materializedSettings: {'worldClock': afterClock.toJson()},
      completeRunId: run.id,
    );
    await LongTermMemoryService(
      database,
    ).refreshStageSummary(projectId: run.projectId, branchId: run.branchId);
    return StrategicTurnCommitResult(
      eventId: summaryEventId,
      actionCount: preview.actions.length,
      committedActionCount: acceptedActions.length,
      rejectedActionCount: rejectedActions.length,
      changedEntityIds: changedEntities
          .map((entity) => entity.id)
          .toList(growable: false),
      conflicts: preview.conflicts,
      pendingAdjudicationRuleIds: const [],
      adjudicatedRuleIds: adjudicatedRuleIds.toSet().toList(growable: false),
      worldTime: afterClock,
    );
  }

  Future<_StrategicTurnContext> _loadStrategicTurn(String runId) async {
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
    final relations = (await database.loadRelations(
      run.projectId,
    )).map(relationFromRecord).toList(growable: false);
    final actionModels = actions.map(actionFromRecord).toList()
      ..sort((left, right) {
        final byCreatedAt = left.createdAt.compareTo(right.createdAt);
        return byCreatedAt != 0 ? byCreatedAt : left.id.compareTo(right.id);
      });
    return _StrategicTurnContext(
      run: run,
      actions: actionModels.toList(growable: false),
      rules: rules,
      relations: relations,
    );
  }

  Future<StrategicTurnPreview> _buildStrategicPreview(
    _StrategicTurnContext context,
    int seed,
  ) async {
    const engine = RuleEngine();
    final currentActors = <String, WorldEntity>{};
    var currentRelations = context.relations;
    final ruleAdjudications = <StrategicRuleAdjudication>[];
    final validationIssues = <String, String>{};
    var ruleSeedOffset = 0;

    for (final action in context.actions) {
      final actor =
          currentActors[action.actorId] ??
          await _loadActor(context.run.projectId, action.actorId);
      final validationIssue = _requestedResourceIssue(
        actor,
        action.requestedResources,
      );
      if (validationIssue != null) {
        validationIssues[action.id] = validationIssue;
        ruleSeedOffset += context.rules.length;
        continue;
      }
      var resolvedActor = actor;
      for (final rule in context.rules) {
        final ruleSeed = seed + ruleSeedOffset++;
        final resolution = engine.resolve(
          rule: rule,
          actor: resolvedActor,
          randomSeed: ruleSeed,
          relations: currentRelations,
        );
        if (resolution.requiresAdjudication) {
          ruleAdjudications.add(
            StrategicRuleAdjudication(
              id: _ruleAdjudicationId(action.id, rule.id),
              actionId: action.id,
              actorId: action.actorId,
              ruleId: rule.id,
              ruleName: rule.name,
              resolver: rule.resolver,
              explanation: resolution.explanation,
            ),
          );
          continue;
        }
        final application = engine.apply(
          resolution: resolution,
          entity: resolvedActor,
          relations: currentRelations,
        );
        resolvedActor = application.entity;
        currentRelations = application.relations;
      }
      currentActors[action.actorId] = resolvedActor;
    }
    return StrategicTurnPreview(
      runId: context.run.id,
      randomSeed: seed,
      actions: context.actions,
      conflicts: _detectConflicts(context.actions),
      ruleAdjudications: ruleAdjudications,
      validationIssues: validationIssues,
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
        'worldTime': {
          'step': run.anchorTimeStep,
          'unit': database.worldClockFromProject(project).unit,
        },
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
    await LongTermMemoryService(
      database,
    ).refreshStageSummary(projectId: run.projectId, branchId: run.branchId);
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

class _StrategicTurnContext {
  const _StrategicTurnContext({
    required this.run,
    required this.actions,
    required this.rules,
    required this.relations,
  });

  final SimulationRun run;
  final List<ActionProposal> actions;
  final List<RuleDefinition> rules;
  final List<RelationEdge> relations;
}

void _validateRequestedResources(
  WorldEntity actor,
  Map<String, num> requested,
) {
  final issue = _requestedResourceIssue(actor, requested);
  if (issue != null) throw StateError(issue);
}

String? _requestedResourceIssue(WorldEntity actor, Map<String, num> requested) {
  for (final entry in requested.entries) {
    final available = actor.values[entry.key];
    if (available is num && entry.value > available) {
      return '${actor.name} 的 ${entry.key} 资源不足：'
          '需要 ${entry.value}，可用 $available';
    }
  }
  return null;
}

List<StrategicConflict> _detectConflicts(List<ActionProposal> actions) {
  final conflicts = <StrategicConflict>[];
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
      final actionIds = [left.id, right.id]..sort();
      final sortedTargets = sharedTargets.toList()..sort();
      conflicts.add(
        StrategicConflict(
          id: 'conflict:${actionIds.join(':')}',
          actionIds: actionIds.toList(growable: false),
          actorIds: [left.actorId, right.actorId],
          sharedTargetIds: sortedTargets.toList(growable: false),
          reciprocal: reciprocal,
        ),
      );
    }
  }
  return conflicts;
}

String _ruleAdjudicationId(String actionId, String ruleId) {
  return 'rule:$actionId:$ruleId';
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
