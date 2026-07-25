import 'dart:math';

import 'package:collection/collection.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/mappers.dart';
import '../domain/models.dart';
import '../models/adapter_factory.dart';
import '../models/credential_store.dart';
import '../models/model_pricing.dart';
import '../models/model_provider.dart';
import '../models/provider_runtime.dart';
import 'agent_turn_runner.dart';
import 'model_call_budget.dart';
import 'model_request_coordinator.dart';
import 'simulation_coordinator.dart';
import 'simulation_service.dart';

class AutoRunPolicy {
  const AutoRunPolicy({
    required this.maxSteps,
    required this.maxTokens,
    required this.maxConcurrent,
    this.maxCostUsd,
  });

  final int maxSteps;
  final int maxTokens;
  final double? maxCostUsd;
  final int maxConcurrent;

  int? get maxCostMicrousd =>
      maxCostUsd == null ? null : max(1, (maxCostUsd! * 1000000).floor());

  void validate(SimulationScale scale) {
    final maximumSteps = scale == SimulationScale.strategic ? 5 : 20;
    if (maxSteps < 1 || maxSteps > maximumSteps) {
      throw ArgumentError.value(
        maxSteps,
        'maxSteps',
        '${scale == SimulationScale.strategic ? '宏观回合' : '场景步骤'}'
            '上限必须在 1–$maximumSteps 之间',
      );
    }
    if (maxTokens < 1) {
      throw ArgumentError.value(maxTokens, 'maxTokens', 'Token 上限必须大于零');
    }
    if (maxConcurrent < 1 || maxConcurrent > 5) {
      throw ArgumentError.value(
        maxConcurrent,
        'maxConcurrent',
        '并发上限必须在 1–5 之间',
      );
    }
    if (maxCostUsd != null && (!maxCostUsd!.isFinite || maxCostUsd! <= 0)) {
      throw ArgumentError.value(maxCostUsd, 'maxCostUsd', '费用上限必须是大于零的有限数值');
    }
  }
}

class AutoRunController {
  AutoRunController({
    required this.database,
    required this.credentials,
    this.requestCoordinator,
    this.adapterBuilder = ModelAdapterFactory.create,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final AppDatabase database;
  final CredentialStore credentials;
  final ModelRequestCoordinator? requestCoordinator;
  final ModelAdapterBuilder adapterBuilder;
  final Uuid _uuid;
  final Map<String, _AutoRunExecution> _active = {};

  Future<String> start({
    required String projectId,
    required String simulationRunId,
    required AutoRunPolicy policy,
  }) async {
    final project = await database.findProject(projectId);
    final runRecord = await database.findSimulationRun(simulationRunId);
    if (project == null ||
        runRecord == null ||
        runRecord.projectId != projectId ||
        runRecord.branchId != project.currentBranchId) {
      throw StateError('自动运行目标不存在或不在当前历史分支');
    }
    final run = simulationRunFromRecord(runRecord);
    _validateRunnable(run);
    policy.validate(run.scale);
    await _ensureEmptyInbox(run);
    final id = await database.createAutoRun(
      projectId: projectId,
      branchId: project.currentBranchId,
      simulationRunId: simulationRunId,
      scale: run.scale,
      maxSteps: policy.maxSteps,
      maxTokens: policy.maxTokens,
      maxCostMicrousd: policy.maxCostMicrousd,
      maxConcurrent: policy.maxConcurrent,
    );
    final session = (await database.findAutoRun(id))!;
    try {
      await _appendAudit(
        session,
        eventType: 'automation.run.started',
        payload: {
          'simulationRunId': simulationRunId,
          'scale': run.scale.name,
          'maxSteps': policy.maxSteps,
          'maxTokens': policy.maxTokens,
          'maxCostMicrousd': policy.maxCostMicrousd,
          'maxConcurrent': policy.maxConcurrent,
        },
      );
    } on Object catch (error) {
      await database.finishAutoRun(
        id: session.id,
        status: AutoRunStatus.failed,
        reason: AutoRunStopReason.modelFailure,
        detail: '无法写入自动运行审计事件：$error',
      );
      rethrow;
    }
    _launch(session, run);
    return id;
  }

  Future<void> pause(String id) async {
    final execution = _active[id];
    if (execution != null) {
      execution.cancellation.cancel();
      return execution.done;
    }
    final session = await database.findAutoRun(id);
    if (session == null) throw StateError('自动运行记录不存在');
    if (session.status != AutoRunStatus.running.name) return;
    await _finish(
      session,
      const _AutoRunStop(
        status: AutoRunStatus.paused,
        reason: AutoRunStopReason.userPaused,
        detail: '用户暂停了自动运行',
      ),
    );
  }

  Future<void> resume(String id) async {
    final session = await database.findAutoRun(id);
    if (session == null) throw StateError('自动运行记录不存在');
    if (session.status != AutoRunStatus.paused.name) {
      throw StateError('只有已暂停的自动运行可以恢复');
    }
    final runId = session.simulationRunId;
    if (runId == null) throw StateError('自动运行缺少当前推演');
    final runRecord = await database.findSimulationRun(runId);
    if (runRecord == null) throw StateError('自动运行对应的推演已不存在');
    final run = simulationRunFromRecord(runRecord);
    _validateRunnable(run);
    await _ensureEmptyInbox(run);
    await database.resumeAutoRun(id: id, simulationRunId: run.id);
    final resumed = (await database.findAutoRun(id))!;
    try {
      await _appendAudit(
        resumed,
        eventType: 'automation.run.resumed',
        payload: {
          'simulationRunId': run.id,
          'completedSteps': resumed.completedSteps,
          'totalTokens': resumed.totalTokens,
          'costMicrousd': resumed.costMicrousd,
        },
      );
    } on Object catch (error) {
      await database.finishAutoRun(
        id: resumed.id,
        status: AutoRunStatus.failed,
        reason: AutoRunStopReason.modelFailure,
        detail: '无法写入自动运行恢复事件：$error',
      );
      rethrow;
    }
    _launch(resumed, run);
  }

  void dispose() {
    for (final execution in _active.values) {
      execution.cancellation.cancel();
    }
  }

  void _launch(AutoRunRecord session, SimulationRun run) {
    if (_active.containsKey(session.id)) {
      throw StateError('自动运行已经在执行');
    }
    final operation = requestCoordinator?.begin('自动推演：${run.title}');
    final cancellation = operation?.cancellation ?? AgentTurnCancellation();
    final done = _execute(session, run, cancellation);
    final execution = _AutoRunExecution(cancellation: cancellation, done: done);
    _active[session.id] = execution;
    done.whenComplete(() {
      _active.remove(session.id);
      operation?.complete();
    });
  }

  Future<void> _execute(
    AutoRunRecord session,
    SimulationRun initialRun,
    AgentTurnCancellation cancellation,
  ) async {
    _AutoRunStop stop;
    try {
      final budget = _AutoRunBudgetLedger(database: database, session: session);
      stop = initialRun.scale == SimulationScale.scene
          ? await _runScene(session, initialRun, budget, cancellation)
          : await _runStrategic(session, initialRun, budget, cancellation);
    } on AgentTurnCancelled {
      stop = const _AutoRunStop(
        status: AutoRunStatus.paused,
        reason: AutoRunStopReason.userPaused,
        detail: '用户暂停了自动运行；已取消的模型输出未提交',
      );
    } on ModelBudgetException catch (error) {
      stop = _budgetStop(error);
    } on Object catch (error) {
      stop = _AutoRunStop(
        status: AutoRunStatus.failed,
        reason: AutoRunStopReason.modelFailure,
        detail: '自动运行异常停止：$error',
      );
    }
    final latest = await database.findAutoRun(session.id);
    if (latest != null) await _finish(latest, stop);
  }

  Future<_AutoRunStop> _runScene(
    AutoRunRecord session,
    SimulationRun initialRun,
    _AutoRunBudgetLedger budget,
    AgentTurnCancellation cancellation,
  ) async {
    var completedSteps = session.completedSteps;
    var run = initialRun;
    while (completedSteps < session.maxSteps) {
      cancellation.throwIfCancelled();
      final project = await database.findProject(session.projectId);
      if (project == null || project.currentBranchId != session.branchId) {
        return const _AutoRunStop(
          status: AutoRunStatus.stopped,
          reason: AutoRunStopReason.branchChanged,
          detail: '历史分支已经切换，自动运行停止',
        );
      }
      final runRecord = await database.findSimulationRun(run.id);
      if (runRecord == null) {
        return const _AutoRunStop(
          status: AutoRunStatus.stopped,
          reason: AutoRunStopReason.simulationCompleted,
          detail: '人物场景已不存在',
        );
      }
      run = simulationRunFromRecord(runRecord);
      if (run.status == SimulationRunStatus.paused) {
        return const _AutoRunStop(
          status: AutoRunStatus.paused,
          reason: AutoRunStopReason.userPaused,
          detail: '人物场景已暂停',
        );
      }
      final remainingSceneSteps = run.stepLimit - run.currentStep;
      final remainingBudgetSteps = session.maxSteps - completedSteps;
      if (remainingSceneSteps <= 0) {
        return const _AutoRunStop(
          status: AutoRunStatus.completed,
          reason: AutoRunStopReason.simulationCompleted,
          detail: '人物场景已达到自身步骤上限',
        );
      }
      final existing = await database.loadPendingActions(
        projectId: run.projectId,
        branchId: run.branchId,
        simulationRunId: run.id,
      );
      if (existing.isNotEmpty) {
        return const _AutoRunStop(
          status: AutoRunStatus.stopped,
          reason: AutoRunStopReason.needsAdjudication,
          detail: '裁定收件箱中仍有待处理行动',
        );
      }
      final results =
          await AgentTurnRunner(
            database: database,
            credentials: credentials,
            adapterBuilder: adapterBuilder,
          ).runEligibleSeats(
            projectId: run.projectId,
            simulationRunId: run.id,
            maxConcurrent: session.maxConcurrent,
            maxActions: min(remainingSceneSteps, remainingBudgetSteps),
            includeAssist: false,
            budget: budget,
            cancellation: cancellation,
          );
      final earlyStop = _resultStop(results);
      if (earlyStop != null) return earlyStop;

      final rules = (await database.loadEnabledRules(run.projectId))
          .map(
            (record) =>
                RuleDefinition.fromJson(decodeJsonMap(record.definitionJson)),
          )
          .where(
            (rule) =>
                {
                  RuleTrigger.actionSubmitted,
                  RuleTrigger.eventCommitted,
                }.contains(rule.trigger) &&
                {
                  RuleResolver.aiSuggested,
                  RuleResolver.human,
                }.contains(rule.resolver),
          );
      if (rules.isNotEmpty) {
        return const _AutoRunStop(
          status: AutoRunStatus.stopped,
          reason: AutoRunStopReason.needsAdjudication,
          detail: '人物行动涉及需要人工确认的规则，已保留提案等待裁定',
        );
      }

      final generatedIds = results
          .map((result) => result.actionId)
          .whereType<String>()
          .toSet();
      final queue = await database.loadPendingActions(
        projectId: run.projectId,
        branchId: run.branchId,
        simulationRunId: run.id,
      );
      final generatedQueue = queue
          .where((record) => generatedIds.contains(record.id))
          .toList(growable: false);
      if (generatedQueue.length != generatedIds.length) {
        return const _AutoRunStop(
          status: AutoRunStatus.failed,
          reason: AutoRunStopReason.modelFailure,
          detail: 'AI 行动提案未能完整进入裁定队列',
        );
      }
      final service = SimulationService(database);
      for (final record in generatedQueue) {
        cancellation.throwIfCancelled();
        final action = actionFromRecord(record);
        await service.approveAction(record, publicNarrative: action.intent);
        completedSteps++;
        await database.updateAutoRunStep(
          id: session.id,
          completedSteps: completedSteps,
        );
        if (completedSteps >= session.maxSteps) break;
      }
    }
    return const _AutoRunStop(
      status: AutoRunStatus.completed,
      reason: AutoRunStopReason.stepLimit,
      detail: '已达到本次自动运行的场景步骤上限',
    );
  }

  Future<_AutoRunStop> _runStrategic(
    AutoRunRecord session,
    SimulationRun initialRun,
    _AutoRunBudgetLedger budget,
    AgentTurnCancellation cancellation,
  ) async {
    var completedSteps = session.completedSteps;
    var run = initialRun;
    final coordinator = SimulationCoordinator(database);
    while (completedSteps < session.maxSteps) {
      cancellation.throwIfCancelled();
      final project = await database.findProject(session.projectId);
      if (project == null || project.currentBranchId != session.branchId) {
        return const _AutoRunStop(
          status: AutoRunStatus.stopped,
          reason: AutoRunStopReason.branchChanged,
          detail: '历史分支已经切换，自动运行停止',
        );
      }
      final existing = await database.loadPendingActions(
        projectId: run.projectId,
        branchId: run.branchId,
        simulationRunId: run.id,
      );
      if (existing.isNotEmpty) {
        return const _AutoRunStop(
          status: AutoRunStatus.stopped,
          reason: AutoRunStopReason.needsAdjudication,
          detail: '宏观回合已有待处理命令',
        );
      }
      final lifecycleAdjudicationRules =
          (await database.loadEnabledRules(run.projectId))
              .map(
                (record) => RuleDefinition.fromJson(
                  decodeJsonMap(record.definitionJson),
                ),
              )
              .where(
                (rule) =>
                    {
                      RuleTrigger.turnStart,
                      RuleTrigger.turnEnd,
                      RuleTrigger.eventCommitted,
                    }.contains(rule.trigger) &&
                    {
                      RuleResolver.aiSuggested,
                      RuleResolver.human,
                    }.contains(rule.resolver),
              );
      if (lifecycleAdjudicationRules.isNotEmpty) {
        return const _AutoRunStop(
          status: AutoRunStatus.stopped,
          reason: AutoRunStopReason.needsAdjudication,
          detail: '宏观生命周期包含需要人工确认的规则，自动运行停止',
        );
      }
      final results =
          await AgentTurnRunner(
            database: database,
            credentials: credentials,
            adapterBuilder: adapterBuilder,
          ).runEligibleSeats(
            projectId: run.projectId,
            simulationRunId: run.id,
            maxConcurrent: session.maxConcurrent,
            includeAssist: false,
            budget: budget,
            cancellation: cancellation,
          );
      final earlyStop = _resultStop(results);
      if (earlyStop != null) return earlyStop;
      final preview = await coordinator.previewStrategicTurn(runId: run.id);
      if (preview.requiresAdjudication) {
        return _AutoRunStop(
          status: AutoRunStatus.stopped,
          reason: AutoRunStopReason.needsAdjudication,
          detail:
              '宏观预检发现 ${preview.conflicts.length} 组冲突、'
              '${preview.ruleAdjudications.length} 项规则裁定和 '
              '${preview.validationIssues.length} 项资源问题',
        );
      }
      await coordinator.commitStrategicTurn(runId: run.id);
      completedSteps++;
      await database.updateAutoRunStep(
        id: session.id,
        completedSteps: completedSteps,
      );
      if (completedSteps >= session.maxSteps) break;
      final nextRunId = await coordinator.createStrategicTurn(
        projectId: run.projectId,
        branchId: run.branchId,
        title: '${run.title} · 自动 ${completedSteps + 1}',
        participantIds: run.participantIds,
        timeUnit: run.timeUnit ?? '回合',
      );
      run = simulationRunFromRecord(
        (await database.findSimulationRun(nextRunId))!,
      );
      await database.updateAutoRunStep(
        id: session.id,
        completedSteps: completedSteps,
        simulationRunId: nextRunId,
      );
    }
    return const _AutoRunStop(
      status: AutoRunStatus.completed,
      reason: AutoRunStopReason.stepLimit,
      detail: '已达到本次自动运行的宏观回合上限',
    );
  }

  _AutoRunStop? _resultStop(List<AgentTurnResult> results) {
    if (results.isEmpty) {
      return const _AutoRunStop(
        status: AutoRunStatus.stopped,
        reason: AutoRunStopReason.noEligibleSeats,
        detail: '当前推演没有配置完整且可自动行动的 AI 席位',
      );
    }
    if (results.any((result) => result.cancelled)) {
      return const _AutoRunStop(
        status: AutoRunStatus.paused,
        reason: AutoRunStopReason.userPaused,
        detail: '用户暂停了自动运行；已取消的模型输出未提交',
      );
    }
    final budgetResult = results
        .where((result) => result.budgetStopReason != null)
        .firstOrNull;
    if (budgetResult != null) {
      return _budgetStop(
        ModelBudgetException(
          budgetResult.budgetStopReason!,
          budgetResult.message,
        ),
      );
    }
    final failures = results.where((result) => !result.success).toList();
    if (failures.isNotEmpty) {
      return _AutoRunStop(
        status: AutoRunStatus.failed,
        reason: AutoRunStopReason.modelFailure,
        detail: failures
            .map((result) => '${result.entityName}：${result.message}')
            .join('\n'),
      );
    }
    return null;
  }

  Future<void> _finish(AutoRunRecord session, _AutoRunStop stop) async {
    await database.finishAutoRun(
      id: session.id,
      status: stop.status,
      reason: stop.reason,
      detail: stop.detail,
    );
    final latest = await database.findAutoRun(session.id);
    if (latest == null) return;
    try {
      await _appendAudit(
        latest,
        eventType: stop.status == AutoRunStatus.paused
            ? 'automation.run.paused'
            : 'automation.run.stopped',
        payload: {
          'simulationRunId': latest.simulationRunId,
          'status': stop.status.name,
          'reason': stop.reason.name,
          'detail': stop.detail,
          'completedSteps': latest.completedSteps,
          'inputTokens': latest.inputTokens,
          'outputTokens': latest.outputTokens,
          'totalTokens': latest.totalTokens,
          'costMicrousd': latest.costMicrousd,
          'unknownCostCount': latest.unknownCostCount,
        },
      );
    } on Object {
      // 会话已经安全停止。分支随后被移除等情况不应让停止动作回滚。
    }
  }

  Future<void> _appendAudit(
    AutoRunRecord session, {
    required String eventType,
    required Map<String, Object?> payload,
  }) async {
    await database.appendEvent(
      SimulationEvent(
        id: _uuid.v4(),
        projectId: session.projectId,
        branchId: session.branchId,
        sequence: 0,
        type: eventType,
        truePayload: {'autoRunId': session.id, ...payload},
        publicNarrative: '',
        perceptionDeltas: const {},
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> _ensureEmptyInbox(SimulationRun run) async {
    final pending = await database.loadPendingActions(
      projectId: run.projectId,
      branchId: run.branchId,
      simulationRunId: run.id,
    );
    if (pending.isNotEmpty) {
      throw StateError('请先处理当前推演的待裁定行动，再启动自动运行');
    }
  }

  void _validateRunnable(SimulationRun run) {
    final valid = run.scale == SimulationScale.scene
        ? run.status == SimulationRunStatus.active
        : run.status == SimulationRunStatus.collecting;
    if (!valid) throw StateError('当前推演状态不能启动自动运行');
  }
}

class _AutoRunBudgetLedger implements ModelCallBudget {
  _AutoRunBudgetLedger({required this.database, required AutoRunRecord session})
    : _sessionId = session.id,
      _maxTokens = session.maxTokens,
      _maxCostMicrousd = session.maxCostMicrousd,
      _consumedTokens = session.totalTokens,
      _consumedCostMicrousd = session.costMicrousd;

  final AppDatabase database;
  final String _sessionId;
  final int _maxTokens;
  final int? _maxCostMicrousd;
  int _consumedTokens;
  int _consumedCostMicrousd;
  int _reservedTokens = 0;
  int _reservedCostMicrousd = 0;
  final Map<String, ModelCallPermit> _permits = {};
  final Uuid _uuid = const Uuid();

  @override
  Future<ModelCallPermit> reserve(ModelCallDescriptor descriptor) async {
    final priceRecord = await database.findModelPrice(
      providerProfileId: descriptor.providerProfileId,
      model: descriptor.model,
    );
    final price = priceRecord == null
        ? null
        : ModelPrice(
            providerProfileId: priceRecord.providerProfileId,
            model: priceRecord.model,
            inputUsdPerMillion: priceRecord.inputUsdPerMillion,
            outputUsdPerMillion: priceRecord.outputUsdPerMillion,
            sourceLabel: priceRecord.sourceLabel,
          );
    if (_maxCostMicrousd != null && price == null) {
      throw ModelBudgetException(
        ModelBudgetStopReason.unknownPrice,
        '模型 ${descriptor.model} 尚未配置价格，无法保证费用上限',
      );
    }
    final estimatedCost = price?.estimateCostMicrousd(
      descriptor.estimatedUsage,
    );
    final projectedTokens =
        _consumedTokens +
        _reservedTokens +
        descriptor.estimatedUsage.totalTokens;
    if (projectedTokens > _maxTokens) {
      throw const ModelBudgetException(
        ModelBudgetStopReason.tokenLimit,
        '下一次模型调用的保守 Token 预留会超过本次上限',
      );
    }
    if (_maxCostMicrousd != null &&
        _consumedCostMicrousd + _reservedCostMicrousd + (estimatedCost ?? 0) >
            _maxCostMicrousd) {
      throw const ModelBudgetException(
        ModelBudgetStopReason.costLimit,
        '下一次模型调用的保守费用预留会超过本次上限',
      );
    }
    final permit = ModelCallPermit(
      id: _uuid.v4(),
      descriptor: descriptor,
      estimatedCostMicrousd: estimatedCost,
      price: price,
    );
    _permits[permit.id] = permit;
    _reservedTokens += descriptor.estimatedUsage.totalTokens;
    _reservedCostMicrousd += estimatedCost ?? 0;
    return permit;
  }

  @override
  Future<void> settle(
    ModelCallPermit permit, {
    required ModelUsage? actualUsage,
    required bool succeeded,
    required String outcome,
  }) async {
    if (_permits.remove(permit.id) == null) return;
    _reservedTokens -= permit.descriptor.estimatedUsage.totalTokens;
    _reservedCostMicrousd -= permit.estimatedCostMicrousd ?? 0;
    final usage = actualUsage ?? permit.descriptor.estimatedUsage;
    final cost = permit.price?.estimateCostMicrousd(usage);
    _consumedTokens += usage.totalTokens;
    _consumedCostMicrousd += cost ?? 0;
    await database.recordModelUsage(
      autoRunId: _sessionId,
      projectId: permit.descriptor.projectId,
      branchId: permit.descriptor.branchId,
      simulationRunId: permit.descriptor.simulationRunId,
      providerProfileId: permit.descriptor.providerProfileId,
      providerKind: permit.descriptor.providerKind,
      model: permit.descriptor.model,
      requestId: permit.descriptor.requestId,
      inputTokens: usage.inputTokens,
      outputTokens: usage.outputTokens,
      totalTokens: usage.totalTokens,
      costMicrousd: cost,
      estimated: actualUsage == null,
      fallback: permit.descriptor.fallback,
      succeeded: succeeded,
      outcome: outcome,
    );
  }
}

class _AutoRunExecution {
  const _AutoRunExecution({required this.cancellation, required this.done});

  final AgentTurnCancellation cancellation;
  final Future<void> done;
}

class _AutoRunStop {
  const _AutoRunStop({
    required this.status,
    required this.reason,
    required this.detail,
  });

  final AutoRunStatus status;
  final AutoRunStopReason reason;
  final String detail;
}

_AutoRunStop _budgetStop(ModelBudgetException error) {
  final reason = switch (error.reason) {
    ModelBudgetStopReason.tokenLimit => AutoRunStopReason.tokenLimit,
    ModelBudgetStopReason.costLimit => AutoRunStopReason.costLimit,
    ModelBudgetStopReason.unknownPrice => AutoRunStopReason.unknownPrice,
  };
  return _AutoRunStop(
    status: AutoRunStatus.stopped,
    reason: reason,
    detail: error.message,
  );
}
