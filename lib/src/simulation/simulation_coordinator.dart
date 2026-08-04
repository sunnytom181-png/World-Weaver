import 'dart:math';

import 'package:collection/collection.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import 'actor_participation_policy.dart';
import 'long_term_memory_service.dart';
import 'private_outcome_memory.dart';
import 'rule_engine.dart';
import 'rule_trigger_runner.dart';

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
    final uniqueParticipants = participantIds.toSet().toList(growable: false);
    return database.transaction(() async {
      final runId = await database.createSimulationRun(
        projectId: projectId,
        branchId: branchId,
        scale: SimulationScale.strategic,
        title: title,
        participantIds: uniqueParticipants,
        timeUnit: timeUnit,
        stepLimit: 1,
      );
      await _commitTurnStartRules(
        projectId: projectId,
        branchId: branchId,
        runId: runId,
        participantIds: uniqueParticipants,
      );
      return runId;
    });
  }

  Future<void> _commitTurnStartRules({
    required String projectId,
    required String branchId,
    required String runId,
    required List<String> participantIds,
  }) async {
    final seed = Random.secure().nextInt(0x7fffffff);
    final result = await _evaluateLifecycleRules(
      projectId: projectId,
      participantIds: participantIds,
      triggers: const [RuleTrigger.turnStart, RuleTrigger.eventCommitted],
      randomSeed: seed,
    );
    if (!result.hasEvaluations) return;
    final now = DateTime.now().toUtc();
    final event = SimulationEvent(
      id: _uuid.v4(),
      projectId: projectId,
      branchId: branchId,
      sequence: 0,
      type: 'rule.trigger.turnStart',
      truePayload: {
        'simulationRunId': runId,
        'ruleEvaluations': result.evaluations,
        'appliedRuleIds': result.appliedRuleIds,
        'pendingAdjudicationRuleIds': result.pendingRuleIds,
        if (result.stateDiff.isNotEmpty) 'stateDiff': result.stateDiff,
        if (result.relationDiff.isNotEmpty) 'relationDiff': result.relationDiff,
      },
      publicNarrative: '',
      perceptionDeltas: const {},
      createdAt: now,
      randomSeed: seed,
    );
    await database.commitLifecycleEvents(
      projectId: projectId,
      branchId: branchId,
      events: [
        event,
        ..._generatedLifecycleEvents(
          result,
          projectId: projectId,
          branchId: branchId,
          simulationRunId: runId,
          createdAt: now,
        ),
      ],
      materializedEntities: result.changedEntities,
      materializedRelations: result.changedRelations,
    );
  }

  Future<RuleTriggerBatchResult> _evaluateLifecycleRules({
    required String projectId,
    required List<String> participantIds,
    required List<RuleTrigger> triggers,
    required int randomSeed,
    List<WorldEntity>? entities,
    List<RelationEdge>? relations,
  }) async {
    final resolvedEntities =
        entities ??
        (await database.loadEntities(projectId))
            .where((record) => participantIds.contains(record.id))
            .map(entityFromRecord)
            .toList(growable: false);
    if (resolvedEntities.length != participantIds.toSet().length) {
      throw StateError('规则触发器至少有一个参与者不存在');
    }
    final resolvedRelations =
        relations ??
        (await database.loadRelations(
          projectId,
        )).map(relationFromRecord).toList(growable: false);
    final rules = (await database.loadEnabledRules(projectId))
        .map(
          (record) =>
              RuleDefinition.fromJson(decodeJsonMap(record.definitionJson)),
        )
        .toList(growable: false);
    return const RuleTriggerRunner().run(
      triggers: triggers,
      rules: rules,
      entities: resolvedEntities,
      relations: resolvedRelations,
      randomSeed: randomSeed,
    );
  }

  List<SimulationEvent> _generatedLifecycleEvents(
    RuleTriggerBatchResult result, {
    required String projectId,
    required String branchId,
    required String simulationRunId,
    required DateTime createdAt,
  }) {
    return [
      for (final generated in result.generatedEventPayloads)
        SimulationEvent(
          id: _uuid.v4(),
          projectId: projectId,
          branchId: branchId,
          sequence: 0,
          type: generated['type'] as String? ?? 'rule.effect',
          actorId: generated['actorId'] as String?,
          truePayload: {
            'simulationRunId': simulationRunId,
            'sourceRuleId': generated['sourceRuleId'],
            'trigger': generated['trigger'],
            'payload': generated['payload'],
          },
          publicNarrative: '',
          perceptionDeltas: const {},
          createdAt: createdAt,
          randomSeed: generated['randomSeed'] as int?,
        ),
    ];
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
    Map<String, String> adjudicationNotes = const {},
    String adjudicationSummary = '',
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
          if (adjudicationNotes[action.id]?.trim().isNotEmpty == true)
            'adjudicationNarrative': adjudicationNotes[action.id]!.trim(),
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
        if (adjudicationNotes[action.id]?.trim().isNotEmpty == true)
          'adjudicationNarrative': adjudicationNotes[action.id]!.trim(),
        'ruleEvaluations': audits,
      });
      perceptionDeltas[action.actorId] = {
        'lastAction': action.intent,
        'strategicTurnId': run.id,
        'status': 'committed',
      };
    }

    for (final participantId in run.participantIds) {
      final actor =
          currentActors[participantId] ??
          await _loadActor(run.projectId, participantId);
      initialActors.putIfAbsent(participantId, () => actor);
      currentActors[participantId] = actor;
    }
    final lifecycleRules = await _evaluateLifecycleRules(
      projectId: run.projectId,
      participantIds: run.participantIds,
      triggers: const [RuleTrigger.turnEnd, RuleTrigger.eventCommitted],
      randomSeed: seed + ruleSeedOffset,
      entities: currentActors.values.toList(growable: false),
      relations: currentRelations,
    );
    for (final entity in lifecycleRules.entities) {
      currentActors[entity.id] = entity;
    }
    currentRelations = lifecycleRules.relations;
    generatedEvents.addAll(
      _generatedLifecycleEvents(
        lifecycleRules,
        projectId: run.projectId,
        branchId: run.branchId,
        simulationRunId: run.id,
        createdAt: now,
      ),
    );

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
        if (adjudicationSummary.trim().isNotEmpty)
          'adjudicationSummary': adjudicationSummary.trim(),
        if (lifecycleRules.evaluations.isNotEmpty)
          'lifecycleRuleEvaluations': lifecycleRules.evaluations,
        if (lifecycleRules.pendingRuleIds.isNotEmpty)
          'pendingAdjudicationRuleIds': lifecycleRules.pendingRuleIds,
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
          content: buildPrivateOutcomeMemory(
            action: action,
            approved: adjudication.actionDecisions[action.id] ?? true,
            adjudicationNarrative: adjudicationNotes[action.id]?.trim() ?? '',
            publicNarrative:
                (actionSummaries
                        .where((summary) => summary['actionId'] == action.id)
                        .firstOrNull?['publicNarrative']
                    as String?) ??
                '',
            stateChanged: stateDiff.containsKey(action.actorId),
          ),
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
      pendingAdjudicationRuleIds: lifecycleRules.pendingRuleIds,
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
    final interactions = await database.loadInteractions(
      projectId: context.run.projectId,
      branchId: context.run.branchId,
    );
    final interactionByActionId = {
      for (final interaction in interactions)
        if (interaction.sourceActionId != null)
          interaction.sourceActionId!: interaction,
    };
    var ruleSeedOffset = 0;

    for (final action in context.actions) {
      if (_requiresCounterpartyDecision(action)) {
        final interaction = interactionByActionId[action.id];
        if (interaction == null) {
          validationIssues[action.id] = '该行动需要对方明确回复；请先在“场外通讯 → 正式协商”发起提案';
          ruleSeedOffset += context.rules.length;
          continue;
        }
        final status = enumByName(
          InteractionStatus.values,
          interaction.status,
          InteractionStatus.awaitingResponse,
        );
        if (status != InteractionStatus.accepted &&
            status != InteractionStatus.resolved) {
          validationIssues[action.id] = switch (status) {
            InteractionStatus.rejected => '对方已经拒绝该提案',
            InteractionStatus.countered => '对方提出了还价；需要接受新条件或重新提交行动',
            InteractionStatus.expired => '该协商已经过期',
            _ => '仍在等待对方回复，不能默认视为成功',
          };
          ruleSeedOffset += context.rules.length;
          continue;
        }
      }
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

  bool _requiresCounterpartyDecision(ActionProposal action) {
    if (action.targetIds.isEmpty) return false;
    final text = '${action.actionType} ${action.intent}'.toLowerCase();
    return [
      '交易',
      '贸易',
      '购买',
      '出售',
      '谈判',
      '协商',
      '交涉',
      '结盟',
      '同盟',
      '联盟',
      '支援',
      '援助',
      '邀请',
      'trade',
      'negotiat',
      'alliance',
      'support',
      'invitation',
    ].any(text.contains);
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
    final seed = Random.secure().nextInt(0x7fffffff);
    final lifecycleRules = await _evaluateLifecycleRules(
      projectId: run.projectId,
      participantIds: run.participantIds,
      triggers: const [RuleTrigger.sceneClosed, RuleTrigger.eventCommitted],
      randomSeed: seed,
    );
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
        if (lifecycleRules.evaluations.isNotEmpty)
          'ruleEvaluations': lifecycleRules.evaluations,
        if (lifecycleRules.appliedRuleIds.isNotEmpty)
          'appliedRuleIds': lifecycleRules.appliedRuleIds,
        if (lifecycleRules.pendingRuleIds.isNotEmpty)
          'pendingAdjudicationRuleIds': lifecycleRules.pendingRuleIds,
        if (lifecycleRules.stateDiff.isNotEmpty)
          'stateDiff': lifecycleRules.stateDiff,
        if (lifecycleRules.relationDiff.isNotEmpty)
          'relationDiff': lifecycleRules.relationDiff,
      },
      publicNarrative: publicNarrative,
      perceptionDeltas: {
        for (final participantId in run.participantIds)
          participantId: {'sceneOutcome': outcome, 'sceneId': run.id},
      },
      createdAt: now,
      randomSeed: lifecycleRules.hasEvaluations ? seed : null,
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
      generatedEvents: _generatedLifecycleEvents(
        lifecycleRules,
        projectId: run.projectId,
        branchId: run.branchId,
        simulationRunId: run.id,
        createdAt: now,
      ),
      materializedEntities: lifecycleRules.changedEntities,
      materializedRelations: lifecycleRules.changedRelations,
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
    final project = await database.findProject(projectId);
    if (project == null) throw StateError('推演所属世界不存在');
    final entities = await database.loadEntities(projectId);
    final entitiesById = {for (final entity in entities) entity.id: entity};
    if (!participantIds.every(entitiesById.containsKey)) {
      throw StateError('至少一个推演参与者不存在');
    }
    final typeNames = {
      for (final type in await database.loadEntityTypes(projectId))
        type.id: type.name,
    };
    final preferences = WorldPreferences.fromSettings(
      decodeJsonMap(project.settingsJson),
    );
    final invalidNames = participantIds
        .map((id) => entitiesById[id]!)
        .where((record) {
          final entity = entityFromRecord(record);
          return !isEligibleSimulationParticipant(
            entity: entity,
            typeName: typeNames[entity.typeId] ?? '',
            gameType: preferences.gameType,
          );
        })
        .map((record) => record.name)
        .toList(growable: false);
    if (invalidNames.isNotEmpty) {
      throw StateError(
        '当前模式下不能让这些对象直接行动：${invalidNames.join('、')}。'
        '阵营/派系只能作为归属容器；国策本默认由政权行动，个人本默认由角色行动。',
      );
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
