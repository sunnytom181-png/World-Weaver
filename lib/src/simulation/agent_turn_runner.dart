import 'dart:async';

import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../models/adapter_factory.dart';
import '../models/credential_store.dart';
import '../models/model_failover.dart';
import '../models/model_provider.dart';
import '../models/provider_runtime.dart';
import 'context_builder.dart';
import 'long_term_memory_service.dart';
import 'model_call_budget.dart';

class AgentTurnResult {
  const AgentTurnResult({
    required this.entityId,
    required this.entityName,
    required this.success,
    required this.message,
    this.actionId,
    this.budgetStopReason,
    this.cancelled = false,
  });

  final String entityId;
  final String entityName;
  final bool success;
  final String message;
  final String? actionId;
  final ModelBudgetStopReason? budgetStopReason;
  final bool cancelled;
}

class AgentTurnRunner {
  AgentTurnRunner({
    required this.database,
    required this.credentials,
    this.adapterBuilder = ModelAdapterFactory.create,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final AppDatabase database;
  final CredentialStore credentials;
  final ModelAdapterBuilder adapterBuilder;
  final Uuid _uuid;
  final ContextBuilder _contextBuilder = const ContextBuilder();

  Future<List<AgentTurnResult>> runEligibleSeats({
    required String projectId,
    int maxConcurrent = 3,
    String? simulationRunId,
    int? maxActions,
    bool includeAssist = true,
    ModelCallBudget? budget,
    AgentTurnCancellation? cancellation,
  }) async {
    if (maxConcurrent < 1 || maxConcurrent > 5) {
      throw ArgumentError.value(
        maxConcurrent,
        'maxConcurrent',
        '并发上限必须在 1–5 之间',
      );
    }
    if (maxActions != null && maxActions < 1) {
      return const [];
    }
    final project = await database.findProject(projectId);
    if (project == null) throw StateError('世界不存在');
    SimulationRun? run;
    if (simulationRunId != null) {
      final runRecord = await database.findSimulationRun(simulationRunId);
      if (runRecord == null ||
          runRecord.projectId != projectId ||
          runRecord.branchId != project.currentBranchId) {
        throw StateError('当前推演不存在或不属于当前历史分支');
      }
      run = simulationRunFromRecord(runRecord);
    }
    final records = await database.loadEntities(projectId);
    final eligible = records
        .where((record) {
          final entity = entityFromRecord(record);
          final seat = entity.seat;
          return (seat.mode == ControllerMode.aiAuto ||
                  (includeAssist && seat.mode == ControllerMode.aiAssist)) &&
              seat.providerProfileId != null &&
              seat.model != null &&
              (run == null ||
                  run.participantIds.isEmpty ||
                  run.participantIds.contains(entity.id));
        })
        .take(maxActions ?? records.length)
        .toList(growable: false);

    final results = <AgentTurnResult>[];
    for (var index = 0; index < eligible.length; index += maxConcurrent) {
      cancellation?.throwIfCancelled();
      final end = (index + maxConcurrent).clamp(0, eligible.length);
      final batch = eligible.sublist(index, end);
      results.addAll(
        await Future.wait(
          batch.map(
            (record) => runSeat(
              project: project,
              record: record,
              simulationRunId: simulationRunId,
              budget: budget,
              cancellation: cancellation,
            ),
          ),
        ),
      );
    }
    return results;
  }

  Future<AgentTurnResult> runSeat({
    required ProjectRecord project,
    required WorldEntityRecord record,
    String? simulationRunId,
    ModelCallBudget? budget,
    AgentTurnCancellation? cancellation,
  }) async {
    final actor = entityFromRecord(record);
    try {
      cancellation?.throwIfCancelled();
      final profileId = actor.seat.providerProfileId;
      final model = actor.seat.model;
      if (profileId == null || model == null || model.isEmpty) {
        throw StateError('席位尚未分配模型');
      }
      final profile = await database.findProviderProfile(profileId);
      if (profile == null) throw StateError('模型配置已不存在');
      final primaryRuntime = await resolveProviderRuntime(
        profile: profile,
        credentials: credentials,
        adapterBuilder: adapterBuilder,
      );
      final documents = await database.loadCanonDocuments(project.id);
      final knowledge = await database.loadKnowledge(
        projectId: project.id,
        observerId: actor.id,
      );
      final relationRecords = await database.loadRelations(project.id);
      final relations = relationRecords
          .map(relationFromRecord)
          .where(
            (relation) =>
                relation.visibility == VisibilityLevel.public ||
                relation.sourceId == actor.id ||
                relation.targetId == actor.id,
          )
          .toList(growable: false);
      final history = await database.loadBranchHistory(project.currentBranchId);
      final recentEvents = history
          .skip(history.length > 20 ? history.length - 20 : 0)
          .map(eventFromRecord)
          .toList(growable: false);
      final longTermSummaries = await LongTermMemoryService(database).retrieve(
        projectId: project.id,
        branchId: project.currentBranchId,
        query: [
          actor.name,
          actor.summary,
          ...actor.tags,
          ...actor.seat.goals,
        ].join(' '),
      );
      final latestHandoff = await LongTermMemoryService(database).latestHandoff(
        projectId: project.id,
        branchId: project.currentBranchId,
        actorId: actor.id,
      );
      final context = _contextBuilder.build(
        actor: actor,
        perspective: PerspectiveMode.immersive,
        canonExcerpts: documents
            .where((document) => document.status == CanonStatus.canon.name)
            .map((document) => '# ${document.title}\n${document.body}')
            .toList(growable: false),
        knowledge: knowledge,
        recentEvents: recentEvents,
        visibleRelations: relations,
        longTermSummaries: [?latestHandoff, ...longTermSummaries],
      );
      final request = ModelRequest(
        requestId: _uuid.v4(),
        model: model,
        systemPrompt: context.systemPrompt,
        messages: [
          ModelMessage(
            role: ModelRole.user,
            content:
                '${context.context}\n\n'
                '现在请基于自己的目标提交这一回合最重要的一项行动。',
          ),
        ],
        temperature: actor.seat.temperature,
        maxOutputTokens: actor.seat.maxOutputTokens,
        responseSchema: context.allowedActionSchema,
      );
      StructuredModelResult structuredResult;
      var usedFallback = false;
      try {
        structuredResult = await _invokeStructured(
          project: project,
          profile: profile,
          adapter: primaryRuntime.adapter,
          model: model,
          request: request,
          simulationRunId: simulationRunId,
          fallback: false,
          budget: budget,
          cancellation: cancellation,
        );
      } on ModelBudgetException {
        rethrow;
      } on AgentTurnCancelled {
        rethrow;
      } on Object catch (primaryError) {
        final canFallback =
            actor.seat.fallbackEnabled &&
            fallbackEligibleFailureKinds.contains(
              classifyModelFailure(primaryError),
            );
        if (!canFallback) rethrow;
        try {
          structuredResult = await _runFallback(
            project: project,
            actor: actor,
            request: request,
            simulationRunId: simulationRunId,
            budget: budget,
            cancellation: cancellation,
          );
          usedFallback = true;
        } on ModelBudgetException {
          rethrow;
        } on AgentTurnCancelled {
          rethrow;
        } on Object catch (fallbackError) {
          throw ModelFailoverException(
            primaryError: primaryError,
            fallbackError: fallbackError,
          );
        }
      }
      final json = structuredResult.value;
      cancellation?.throwIfCancelled();
      final actionId = _uuid.v4();
      final resources = json['requestedResources'];
      final action = ActionProposal(
        id: actionId,
        projectId: project.id,
        branchId: project.currentBranchId,
        simulationRunId: simulationRunId,
        actorId: actor.id,
        actionType: json['actionType'] as String? ?? '自由行动',
        intent: json['intent'] as String? ?? '',
        arguments: (json['arguments'] as List<Object?>? ?? const [])
            .whereType<String>()
            .toList(growable: false),
        payload: const {},
        targetIds: (json['targetIds'] as List<Object?>? ?? const [])
            .whereType<String>()
            .toList(growable: false),
        requestedResources: (resources as Map<Object?, Object?>? ?? const {})
            .map(
              (key, value) => MapEntry(
                key.toString(),
                value is num ? value : num.tryParse(value.toString()) ?? 0,
              ),
            ),
        visibility: enumByName(
          VisibilityLevel.values,
          json['visibility'],
          VisibilityLevel.private,
        ),
        status: ActionStatus.awaitingApproval,
        createdAt: DateTime.now().toUtc(),
      );
      if (action.intent.trim().isEmpty) {
        throw const FormatException('模型没有给出行动意图');
      }
      final latestProject = await database.findProject(project.id);
      if (latestProject == null ||
          latestProject.currentBranchId != project.currentBranchId) {
        throw StateError('模型生成期间历史分支已切换，行动提案未提交');
      }
      if (simulationRunId != null) {
        final latestRunRecord = await database.findSimulationRun(
          simulationRunId,
        );
        if (latestRunRecord == null) {
          throw StateError('模型生成期间推演已结束，行动提案未提交');
        }
        final latestRun = simulationRunFromRecord(latestRunRecord);
        final acceptsAction = latestRun.scale == SimulationScale.scene
            ? latestRun.status == SimulationRunStatus.active
            : latestRun.status == SimulationRunStatus.collecting;
        if (!acceptsAction) {
          throw StateError('模型生成期间推演已暂停或结束，行动提案未提交');
        }
      }
      cancellation?.throwIfCancelled();
      await database.saveActionProposal(action);
      return AgentTurnResult(
        entityId: actor.id,
        entityName: actor.name,
        success: true,
        message: usedFallback ? '主模型失败，已按预先授权使用备用模型提交行动提案' : '已提交行动提案',
        actionId: actionId,
      );
    } on ModelBudgetException catch (error) {
      return AgentTurnResult(
        entityId: actor.id,
        entityName: actor.name,
        success: false,
        message: error.message,
        budgetStopReason: error.reason,
      );
    } on AgentTurnCancelled {
      return AgentTurnResult(
        entityId: actor.id,
        entityName: actor.name,
        success: false,
        message: '自动运行已暂停',
        cancelled: true,
      );
    } on Object catch (error) {
      return AgentTurnResult(
        entityId: actor.id,
        entityName: actor.name,
        success: false,
        message: error.toString(),
      );
    }
  }

  Future<StructuredModelResult> _runFallback({
    required ProjectRecord project,
    required WorldEntity actor,
    required ModelRequest request,
    required String? simulationRunId,
    ModelCallBudget? budget,
    AgentTurnCancellation? cancellation,
  }) async {
    final profileId = actor.seat.fallbackProviderProfileId;
    if (profileId == null) {
      throw StateError('已启用备用模型，但尚未选择备用服务');
    }
    final profile = await database.findProviderProfile(profileId);
    if (profile == null) throw StateError('备用模型配置已不存在');
    final model = actor.seat.fallbackModel?.trim().isNotEmpty == true
        ? actor.seat.fallbackModel!.trim()
        : profile.defaultModel.trim();
    if (model.isEmpty) throw StateError('备用模型名称为空');
    if (profileId == actor.seat.providerProfileId &&
        model == actor.seat.model?.trim()) {
      throw StateError('备用模型不能与主模型完全相同');
    }
    final runtime = await resolveProviderRuntime(
      profile: profile,
      credentials: credentials,
      adapterBuilder: adapterBuilder,
    );
    final fallbackRequest = ModelRequest(
      requestId: '${request.requestId}.fallback',
      model: model,
      systemPrompt: request.systemPrompt,
      messages: request.messages,
      temperature: request.temperature,
      maxOutputTokens: request.maxOutputTokens,
      responseSchema: request.responseSchema,
    );
    return _invokeStructured(
      project: project,
      profile: profile,
      adapter: runtime.adapter,
      model: model,
      request: fallbackRequest,
      simulationRunId: simulationRunId,
      fallback: true,
      budget: budget,
      cancellation: cancellation,
    );
  }

  Future<StructuredModelResult> _invokeStructured({
    required ProjectRecord project,
    required ProviderProfileRecord profile,
    required ModelProviderAdapter adapter,
    required String model,
    required ModelRequest request,
    required String? simulationRunId,
    required bool fallback,
    ModelCallBudget? budget,
    AgentTurnCancellation? cancellation,
  }) async {
    cancellation?.throwIfCancelled();
    ModelCallPermit? permit;
    if (budget != null) {
      final estimate = await adapter.estimateUsage(request);
      cancellation?.throwIfCancelled();
      permit = await budget.reserve(
        ModelCallDescriptor(
          requestId: request.requestId,
          projectId: project.id,
          branchId: project.currentBranchId,
          simulationRunId: simulationRunId,
          providerProfileId: profile.id,
          providerKind: profile.providerKind,
          model: model,
          estimatedUsage: estimate.scaled(3),
          fallback: fallback,
        ),
      );
    }
    cancellation?.register(
      request.requestId,
      () => adapter.cancel(request.requestId),
    );
    try {
      final result = await adapter.generateStructured(request);
      cancellation?.throwIfCancelled();
      if (permit != null) {
        await budget!.settle(
          permit,
          actualUsage: result.usage,
          succeeded: true,
          outcome: 'completed',
        );
      }
      cancellation?.throwIfCancelled();
      return result;
    } on Object catch (error) {
      if (permit != null) {
        await budget!.settle(
          permit,
          actualUsage: null,
          succeeded: false,
          outcome: cancellation?.isCancelled == true
              ? ModelFailureKind.cancelled.name
              : classifyModelFailure(error).name,
        );
      }
      if (cancellation?.isCancelled == true) {
        throw const AgentTurnCancelled();
      }
      rethrow;
    } finally {
      cancellation?.unregister(request.requestId);
    }
  }
}
