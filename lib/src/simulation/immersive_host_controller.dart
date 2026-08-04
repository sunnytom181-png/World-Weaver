import 'dart:async';

import 'package:collection/collection.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../models/credential_store.dart';
import 'actor_participation_policy.dart';
import 'adjudication_narrator.dart';
import 'agent_turn_runner.dart';
import 'model_call_budget.dart';
import 'model_request_coordinator.dart';
import 'simulation_coordinator.dart';
import 'simulation_service.dart';
import 'social_simulation_service.dart';

class ImmersiveHostConfig {
  const ImmersiveHostConfig({
    required this.enabled,
    required this.providerProfileId,
    required this.actionsPerSeat,
    this.autoStartNextTurn = true,
  });

  final bool enabled;
  final String? providerProfileId;
  final int actionsPerSeat;
  final bool autoStartNextTurn;

  factory ImmersiveHostConfig.fromSettings(Map<String, Object?> settings) {
    final raw =
        (settings['immersiveHost'] as Map<Object?, Object?>? ?? const {}).map(
          (key, value) => MapEntry(key.toString(), value),
        );
    return ImmersiveHostConfig(
      enabled: raw['enabled'] == true,
      providerProfileId: raw['providerProfileId'] as String?,
      actionsPerSeat: ((raw['actionsPerSeat'] as num?)?.toInt() ?? 3).clamp(
        1,
        5,
      ),
      autoStartNextTurn: raw['autoStartNextTurn'] != false,
    );
  }

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    if (providerProfileId != null) 'providerProfileId': providerProfileId,
    'actionsPerSeat': actionsPerSeat,
    'autoStartNextTurn': autoStartNextTurn,
  };
}

class ImmersiveHostController {
  ImmersiveHostController({
    required this.database,
    required this.credentials,
    required this.requestCoordinator,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  static const draftSurface = 'immersive_host';

  final AppDatabase database;
  final CredentialStore credentials;
  final ModelRequestCoordinator requestCoordinator;
  final Uuid _uuid;
  final Set<String> _running = {};

  String scopeKey(String projectId, String runId) =>
      'immersive-host:$projectId:$runId';

  Future<void> sync({
    required String projectId,
    required String humanActorId,
    required String simulationRunId,
    bool force = false,
  }) async {
    final key = '$projectId::$simulationRunId';
    if (_running.contains(key)) return;
    final existing = await database.loadWorkspaceDraft(
      projectId: projectId,
      surface: draftSurface,
      contextKey: simulationRunId,
    );
    if (!force && existing?.status == 'error') return;
    _running.add(key);
    final operation = requestCoordinator.begin(
      'AI 主持：收集行动与裁定',
      scopeKey: scopeKey(projectId, simulationRunId),
    );
    try {
      await _sync(
        projectId: projectId,
        humanActorId: humanActorId,
        simulationRunId: simulationRunId,
        operation: operation,
        previousDraft: existing,
      );
    } on AgentTurnCancelled {
      await _saveState(
        projectId: projectId,
        runId: simulationRunId,
        status: 'paused',
        payload: const {'detail': 'AI 主持已暂停，可以稍后继续。'},
      );
    } on Object catch (error) {
      await _saveState(
        projectId: projectId,
        runId: simulationRunId,
        status: 'error',
        payload: {'detail': error.toString()},
      );
    } finally {
      operation.complete();
      _running.remove(key);
    }
  }

  Future<void> _sync({
    required String projectId,
    required String humanActorId,
    required String simulationRunId,
    required ModelOperationHandle operation,
    required WorkspaceDraftRecord? previousDraft,
  }) async {
    final project = await database.findProject(projectId);
    final runRecord = await database.findSimulationRun(simulationRunId);
    if (project == null ||
        runRecord == null ||
        runRecord.projectId != projectId ||
        runRecord.branchId != project.currentBranchId) {
      return;
    }
    final run = simulationRunFromRecord(runRecord);
    if ({
      SimulationRunStatus.completed,
      SimulationRunStatus.cancelled,
      SimulationRunStatus.paused,
    }.contains(run.status)) {
      return;
    }
    final settings = decodeJsonMap(project.settingsJson);
    final config = ImmersiveHostConfig.fromSettings(settings);
    if (!config.enabled || config.providerProfileId == null) return;
    final hostProfile = await database.findProviderProfile(
      config.providerProfileId!,
    );
    if (hostProfile == null || hostProfile.defaultModel.trim().isEmpty) {
      throw StateError('AI 主持模型已经失效，请返回创作者视角重新选择');
    }

    final entityRecords = await database.loadEntities(projectId);
    final typeRecords = await database.loadEntityTypes(projectId);
    final typeNames = {for (final type in typeRecords) type.id: type.name};
    final preferences = WorldPreferences.fromSettings(settings);
    final recordsById = {for (final record in entityRecords) record.id: record};
    final participantIds = run.participantIds.isEmpty
        ? entityRecords
              .where((record) {
                final entity = entityFromRecord(record);
                return isEligibleSimulationParticipant(
                  entity: entity,
                  typeName: typeNames[record.typeId] ?? '',
                  gameType: preferences.gameType,
                );
              })
              .map((record) => record.id)
              .toList(growable: false)
        : run.participantIds;
    final participants = participantIds
        .map((id) => recordsById[id])
        .whereType<WorldEntityRecord>()
        .toList(growable: false);
    final entities = participants.map(entityFromRecord).toList(growable: false);
    final previousPayload = previousDraft == null
        ? const <String, Object?>{}
        : decodeJsonMap(previousDraft.payloadJson);
    var announcementEventId = previousPayload['announcementEventId'] as String?;
    if (announcementEventId == null) {
      announcementEventId = _uuid.v4();
      await database.appendEvent(
        SimulationEvent(
          id: announcementEventId,
          projectId: projectId,
          branchId: project.currentBranchId,
          sequence: 0,
          type: 'host.round.announced',
          truePayload: {
            'simulationRunId': run.id,
            'actionsPerSeat': config.actionsPerSeat,
            'participantIds': participantIds,
            'hostProviderProfileId': config.providerProfileId,
          },
          publicNarrative:
              'AI 主持宣布：本轮每名参演者可以提交 ${config.actionsPerSeat} 项行动。'
              '所有参演者交齐后，主持将统一裁定并公布可公开结果。',
          perceptionDeltas: const {},
          createdAt: DateTime.now().toUtc(),
        ),
      );
    }

    var pending = await database.loadPendingActions(
      projectId: projectId,
      branchId: project.currentBranchId,
      simulationRunId: run.id,
    );
    var counts = _countsByActor(pending);
    final aiRecords = participants
        .where((record) {
          if (record.id == humanActorId) return false;
          final entity = entityFromRecord(record);
          return entity.seat.providerProfileId != null &&
              entity.seat.model?.trim().isNotEmpty == true &&
              entity.seat.mode != ControllerMode.human &&
              entity.seat.mode != ControllerMode.inactive;
        })
        .toList(growable: false);
    final missingAi = aiRecords
        .where((record) => (counts[record.id] ?? 0) < config.actionsPerSeat)
        .toList(growable: false);
    final totalWork = missingAi.length + 1;
    var completed = 0;
    operation.updateProgress(
      ModelOperationProgress(
        completed: completed,
        total: totalWork,
        activeLabels: missingAi.isEmpty
            ? const ['检查行动提交情况']
            : const ['通知参演者并收集行动'],
        detail: '每席 ${config.actionsPerSeat} 项行动',
      ),
    );
    await _saveState(
      projectId: projectId,
      runId: run.id,
      status: missingAi.isEmpty ? 'collecting' : 'generating',
      payload: _statePayload(
        run: run,
        config: config,
        participants: entities,
        counts: counts,
        announcementEventId: announcementEventId,
        detail: missingAi.isEmpty ? '正在等待玩家交齐行动' : '正在为其他 AI 参演者生成行动',
      ),
    );

    for (final record in missingAi) {
      operation.cancellation.throwIfCancelled();
      final missing = config.actionsPerSeat - (counts[record.id] ?? 0);
      operation.updateProgress(
        ModelOperationProgress(
          completed: completed,
          total: totalWork,
          activeLabels: ['${record.name} 正在提交行动'],
          detail: '还需生成 $missing 项',
        ),
      );
      final result =
          await AgentTurnRunner(
            database: database,
            credentials: credentials,
          ).runSeat(
            project: project,
            record: record,
            simulationRunId: run.id,
            actionsPerSeat: missing,
            cancellation: operation.cancellation,
          );
      if (!result.success) {
        throw StateError('${record.name} 行动生成失败：${result.message}');
      }
      completed += 1;
      pending = await database.loadPendingActions(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: run.id,
      );
      counts = _countsByActor(pending);
      await _saveState(
        projectId: projectId,
        runId: run.id,
        status: 'collecting',
        payload: _statePayload(
          run: run,
          config: config,
          participants: entities,
          counts: counts,
          announcementEventId: announcementEventId,
          detail: '已收到 ${record.name} 的行动',
        ),
      );
    }

    final blockers = <String>[];
    for (final record in participants) {
      final count = counts[record.id] ?? 0;
      if (count >= config.actionsPerSeat) continue;
      final entity = entityFromRecord(record);
      if (record.id == humanActorId ||
          entity.seat.mode == ControllerMode.human) {
        blockers.add('${record.name} 尚需 ${config.actionsPerSeat - count} 项');
      } else if (entity.seat.providerProfileId == null ||
          entity.seat.model?.trim().isNotEmpty != true) {
        blockers.add('${record.name} 尚未配置扮演模型');
      } else {
        blockers.add('${record.name} 尚需 ${config.actionsPerSeat - count} 项');
      }
    }
    if (blockers.isNotEmpty) {
      await _saveState(
        projectId: projectId,
        runId: run.id,
        status: 'collecting',
        payload: _statePayload(
          run: run,
          config: config,
          participants: entities,
          counts: counts,
          announcementEventId: announcementEventId,
          detail: blockers.join('；'),
        ),
      );
      return;
    }

    operation.updateProgress(
      ModelOperationProgress(
        completed: completed,
        total: totalWork,
        activeLabels: const ['AI 主持正在统一裁定'],
        detail: '所有参演者已经交齐行动',
      ),
    );
    await _saveState(
      projectId: projectId,
      runId: run.id,
      status: 'adjudicating',
      payload: _statePayload(
        run: run,
        config: config,
        participants: entities,
        counts: counts,
        announcementEventId: announcementEventId,
        detail: '所有参演者已经交齐，AI 主持正在生成判词',
      ),
    );

    final eventId = run.scale == SimulationScale.strategic
        ? await _adjudicateStrategic(
            project: project,
            run: run,
            providerProfileId: config.providerProfileId!,
            cancellation: operation.cancellation,
          )
        : await _adjudicateScene(
            project: project,
            run: run,
            providerProfileId: config.providerProfileId!,
            cancellation: operation.cancellation,
          );
    completed += 1;
    operation.updateProgress(
      ModelOperationProgress(
        completed: completed,
        total: totalWork,
        detail: '本轮已经结算',
      ),
    );
    await _saveState(
      projectId: projectId,
      runId: run.id,
      status: 'completed',
      payload: {
        ..._statePayload(
          run: run,
          config: config,
          participants: entities,
          counts: counts,
          announcementEventId: announcementEventId,
          detail: '本轮已经由 AI 主持完成裁定',
        ),
        'resultEventId': eventId,
      },
    );

    unawaited(
      SocialSimulationService(
        database: database,
        credentials: credentials,
      ).generatePublicDiscussion(projectId: projectId, sourceEventId: eventId),
    );
  }

  Future<String> _adjudicateStrategic({
    required ProjectRecord project,
    required SimulationRun run,
    required String providerProfileId,
    required AgentTurnCancellation cancellation,
  }) async {
    final coordinator = SimulationCoordinator(database);
    final preview = await coordinator.previewStrategicTurn(runId: run.id);
    final conflictActionIds = preview.conflicts
        .expand((conflict) => conflict.actionIds)
        .toSet();
    final currentDecisions = {
      for (final action in preview.actions)
        action.id: !preview.validationIssues.containsKey(action.id),
    };
    final draft =
        await AdjudicationNarrator(
          database: database,
          credentials: credentials,
        ).generate(
          projectId: project.id,
          providerProfileId: providerProfileId,
          actions: preview.actions,
          currentDecisions: currentDecisions,
          conflictActionIds: conflictActionIds,
          validationIssues: preview.validationIssues,
          guidance:
              '你现在是无人类主持监督的正式 AI 主持。请公平裁定本轮全部行动；'
              '资源检查不通过的行动必须驳回，秘密行动的公开叙事必须留空。',
          cancellation: cancellation,
        );
    final decisions = <String, bool>{
      for (final action in preview.actions)
        action.id: !preview.validationIssues.containsKey(action.id),
      for (final item in draft.actions) item.actionId: item.approved,
    };
    for (final actionId in preview.validationIssues.keys) {
      decisions[actionId] = false;
    }
    final result = await coordinator.commitStrategicTurn(
      runId: run.id,
      adjudication: StrategicTurnAdjudication(
        actionDecisions: decisions,
        ruleDecisions: {
          for (final request in preview.ruleAdjudications)
            request.id: decisions[request.actionId] ?? false,
        },
      ),
      publicNarratives: {
        for (final item in draft.actions) item.actionId: item.publicNarrative,
      },
      adjudicationNotes: {
        for (final item in draft.actions) item.actionId: item.verdict,
      },
      adjudicationSummary: draft.summary,
      randomSeed: preview.randomSeed,
    );
    if (ImmersiveHostConfig.fromSettings(
      decodeJsonMap(project.settingsJson),
    ).autoStartNextTurn) {
      await coordinator.createStrategicTurn(
        projectId: project.id,
        branchId: project.currentBranchId,
        title:
            '${project.name} · 第 ${result.worldTime.step + 1} ${result.worldTime.unit}',
        participantIds: run.participantIds,
        timeUnit: run.timeUnit ?? result.worldTime.unit,
      );
    }
    return result.eventId;
  }

  Future<String> _adjudicateScene({
    required ProjectRecord project,
    required SimulationRun run,
    required String providerProfileId,
    required AgentTurnCancellation cancellation,
  }) async {
    final records = await database.loadPendingActions(
      projectId: project.id,
      branchId: project.currentBranchId,
      simulationRunId: run.id,
    );
    final actions = records.map(actionFromRecord).toList(growable: false);
    final draft =
        await AdjudicationNarrator(
          database: database,
          credentials: credentials,
        ).generate(
          projectId: project.id,
          providerProfileId: providerProfileId,
          actions: actions,
          guidance: '你现在是正式 AI 主持，请按行动顺序裁定场景。',
          cancellation: cancellation,
        );
    final byId = {for (final item in draft.actions) item.actionId: item};
    final service = SimulationService(database);
    String? lastEventId;
    for (final record in records) {
      cancellation.throwIfCancelled();
      final item = byId[record.id];
      if (item == null || !item.approved) {
        await service.rejectAction(record);
        continue;
      }
      final result = await service.approveAction(
        record,
        publicNarrative: item.publicNarrative,
        adjudicationNarrative: item.verdict,
      );
      lastEventId = result.eventIds.lastOrNull ?? lastEventId;
    }
    return lastEventId ?? _uuid.v4();
  }

  Map<String, int> _countsByActor(List<ActionProposalRecord> records) {
    final counts = <String, int>{};
    for (final record in records) {
      counts.update(record.actorId, (value) => value + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  Map<String, Object?> _statePayload({
    required SimulationRun run,
    required ImmersiveHostConfig config,
    required List<WorldEntity> participants,
    required Map<String, int> counts,
    required String announcementEventId,
    required String detail,
  }) => {
    'simulationRunId': run.id,
    'actionsPerSeat': config.actionsPerSeat,
    'hostProviderProfileId': config.providerProfileId,
    'announcementEventId': announcementEventId,
    'detail': detail,
    'participants': [
      for (final participant in participants)
        {
          'id': participant.id,
          'name': participant.name,
          'submitted': counts[participant.id] ?? 0,
          'required': config.actionsPerSeat,
        },
    ],
    'updatedAt': DateTime.now().toUtc().toIso8601String(),
  };

  Future<void> _saveState({
    required String projectId,
    required String runId,
    required String status,
    required Map<String, Object?> payload,
  }) {
    return database.saveWorkspaceDraft(
      projectId: projectId,
      surface: draftSurface,
      contextKey: runId,
      payload: payload,
      status: status,
    );
  }
}
