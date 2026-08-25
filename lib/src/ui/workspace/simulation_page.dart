import 'dart:async';

import 'package:flutter/material.dart';

import '../../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import '../../models/credential_store.dart';
import '../../models/model_pricing.dart';
import '../../simulation/adjudication_narrator.dart';
import '../../simulation/actor_participation_policy.dart';
import '../../simulation/agent_turn_runner.dart';
import '../../simulation/auto_run_controller.dart';
import '../../simulation/long_term_memory_service.dart';
import '../../simulation/model_request_coordinator.dart';
import '../../simulation/simulation_coordinator.dart';
import '../../simulation/simulation_service.dart';
import '../../simulation/social_simulation_service.dart';
import '../../state/providers.dart';

class SimulationPage extends ConsumerWidget {
  const SimulationPage({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId)).value;
    if (project == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final entities = ref.watch(entitiesProvider(projectId)).value ?? const [];
    final entityTypesAsync = ref.watch(entityTypesProvider(projectId));
    final entityTypes = entityTypesAsync.value ?? const <EntityTypeRecord>[];
    final entityNames = {for (final entity in entities) entity.id: entity.name};
    final providerProfiles =
        ref.watch(providerProfilesProvider).value ??
        const <ProviderProfileRecord>[];
    final runs = ref.watch(simulationRunsProvider(projectId));
    final activeRunRecord = (runs.value ?? const <SimulationRunRecord>[])
        .where(
          (run) =>
              run.branchId == project.currentBranchId &&
              !{
                SimulationRunStatus.completed.name,
                SimulationRunStatus.cancelled.name,
              }.contains(run.status),
        )
        .firstOrNull;
    final activeRun = activeRunRecord == null
        ? null
        : simulationRunFromRecord(activeRunRecord);
    final settings = decodeJsonMap(project.settingsJson);
    final preferences = WorldPreferences.fromSettings(settings);
    final typeNames = {for (final type in entityTypes) type.id: type.name};
    final simulationActors = entities
        .where((record) {
          final entity = entityFromRecord(record);
          return isEligibleSimulationParticipant(
            entity: entity,
            typeName: typeNames[entity.typeId] ?? '',
            gameType: preferences.gameType,
          );
        })
        .toList(growable: false);
    final activeSimulationActors = activeRun == null
        ? const <WorldEntityRecord>[]
        : simulationActors
              .where(
                (entity) =>
                    activeRun.participantIds.isEmpty ||
                    activeRun.participantIds.contains(entity.id),
              )
              .toList(growable: false);
    final configuredPausedActors = activeSimulationActors
        .where((record) {
          final seat = entityFromRecord(record).seat;
          return seat.mode == ControllerMode.inactive &&
              seat.providerProfileId != null &&
              seat.model?.trim().isNotEmpty == true;
        })
        .toList(growable: false);
    final worldClock = WorldClockState.fromJson(settings['worldClock']);
    final eligibleAgents = simulationActors.where((record) {
      final entity = entityFromRecord(record);
      final seat = entity.seat;
      return (seat.mode == ControllerMode.aiAuto ||
              seat.mode == ControllerMode.aiAssist) &&
          seat.providerProfileId != null &&
          seat.model != null &&
          (activeRun == null ||
              activeRun.participantIds.isEmpty ||
              activeRun.participantIds.contains(entity.id));
    }).length;
    final automaticAgents = simulationActors.where((record) {
      final entity = entityFromRecord(record);
      final seat = entity.seat;
      return seat.mode == ControllerMode.aiAuto &&
          seat.providerProfileId != null &&
          seat.model != null &&
          (activeRun == null ||
              activeRun.participantIds.isEmpty ||
              activeRun.participantIds.contains(entity.id));
    }).length;
    final pending = ref.watch(pendingActionsProvider(projectId));
    final pendingItems = pending.value ?? const <ActionProposalRecord>[];
    final events = ref.watch(branchEventsProvider(project.currentBranchId));
    final autoRuns = ref.watch(autoRunsProvider(projectId)).value ?? const [];
    final latestAutoRun = autoRuns
        .where((session) => session.branchId == project.currentBranchId)
        .firstOrNull;
    final currentAutoRun = autoRuns
        .where(
          (session) =>
              session.branchId == project.currentBranchId &&
              session.simulationRunId == activeRun?.id &&
              {
                AutoRunStatus.running.name,
                AutoRunStatus.paused.name,
              }.contains(session.status),
        )
        .firstOrNull;
    final isWide = MediaQuery.sizeOf(context).width >= 860;
    final runPaused = activeRun?.status == SimulationRunStatus.paused;
    final autoRunning = currentAutoRun?.status == AutoRunStatus.running.name;
    final autoPaused = currentAutoRun?.status == AutoRunStatus.paused.name;
    final proposalScopeKey = activeRun == null
        ? null
        : 'simulation-proposals:$projectId:${activeRun.id}';
    final verdictScopeKey = activeRun == null
        ? null
        : _strategicAdjudicationScopeKey(projectId, activeRun.id);
    final activeModelOperations =
        ref.watch(activeModelOperationsProvider).value ?? const [];
    final proposalOperation = proposalScopeKey == null
        ? null
        : activeModelOperations
              .where((operation) => operation.scopeKey == proposalScopeKey)
              .firstOrNull;
    final verdictOperation = verdictScopeKey == null
        ? null
        : activeModelOperations
              .where((operation) => operation.scopeKey == verdictScopeKey)
              .firstOrNull;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final toolbar = Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: MediaQuery.sizeOf(context).width >= 650 ? 360 : 250,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          '推演桌',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        const AppText('每个回合依次收集行动、主持裁定，再把结果写入世界。'),
                      ],
                    ),
                  ),
                  Chip(
                    avatar: const Icon(Icons.schedule_outlined, size: 18),
                    label: AppText('世界时间：${worldClock.label}'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _showMemorySummaries(
                      context,
                      ref,
                      project.currentBranchId,
                    ),
                    icon: const Icon(Icons.history_edu_outlined),
                    label: const AppText('长期记忆'),
                  ),
                  if (activeRun == null)
                    FilledButton.tonalIcon(
                      onPressed:
                          !entityTypesAsync.hasValue || simulationActors.isEmpty
                          ? null
                          : () => _createRun(
                              context,
                              ref,
                              project,
                              simulationActors,
                              SimulationScale.strategic,
                            ),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const AppText('① 开始新回合'),
                    )
                  else ...[
                    Chip(
                      avatar: Icon(
                        activeRun.scale == SimulationScale.strategic
                            ? Icons.public
                            : Icons.forum_outlined,
                        size: 18,
                      ),
                      label: AppText(
                        '${activeRun.title} · '
                        '${_runStatusLabel(activeRun.status)} · '
                        '${activeRun.currentStep}/${activeRun.stepLimit}',
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: runPaused ? '恢复推演' : '暂停推演',
                      onPressed: autoRunning
                          ? null
                          : () => _togglePause(context, ref, activeRun),
                      icon: Icon(runPaused ? Icons.play_arrow : Icons.pause),
                    ),
                    if (currentAutoRun != null)
                      Chip(
                        avatar: Icon(
                          autoRunning
                              ? Icons.autorenew
                              : Icons.pause_circle_outline,
                          size: 18,
                        ),
                        label: AppText(
                          '自动 ${currentAutoRun.completedSteps}/${currentAutoRun.maxSteps}'
                          ' · ${currentAutoRun.totalTokens}/${currentAutoRun.maxTokens} Token'
                          ' · ${formatUsdMicros(currentAutoRun.costMicrousd)}',
                        ),
                      ),
                  ],
                  if (configuredPausedActors.isNotEmpty)
                    FilledButton.tonalIcon(
                      onPressed: autoRunning
                          ? null
                          : () => _activateConfiguredSeats(
                              context,
                              ref,
                              configuredPausedActors,
                            ),
                      icon: const Icon(Icons.power_settings_new_outlined),
                      label: AppText(
                        '启用已配模型（${configuredPausedActors.length}）',
                      ),
                    ),
                  FilledButton.tonalIcon(
                    onPressed:
                        eligibleAgents == 0 ||
                            activeRun == null ||
                            runPaused ||
                            autoRunning ||
                            proposalOperation != null
                        ? null
                        : () => _runAgents(
                            context,
                            ref,
                            activeRun,
                            eligibleAgents,
                          ),
                    icon: const Icon(Icons.smart_toy_outlined),
                    label: AppText('② 让 AI 提案（$eligibleAgents 席）'),
                  ),
                  if (activeRun?.scale == SimulationScale.strategic)
                    FilledButton.icon(
                      onPressed:
                          pendingItems.isEmpty || runPaused || autoRunning
                          ? null
                          : () => _commitStrategicTurn(
                              context,
                              ref,
                              activeRun!,
                              providerProfiles,
                              entityNames,
                            ),
                      icon: const Icon(Icons.gavel_outlined),
                      label: AppText(
                        verdictOperation == null
                            ? '③ 裁定 / AI 生成判词（${pendingItems.length}）'
                            : '③ 判词生成中（${verdictOperation.progress?.completed ?? 0}/${verdictOperation.progress?.total ?? pendingItems.length}）',
                      ),
                    )
                  else if (activeRun?.scale == SimulationScale.scene)
                    FilledButton.icon(
                      onPressed: autoRunning
                          ? null
                          : () =>
                                _closeScene(context, ref, project, activeRun!),
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: const AppText('关闭场景'),
                    ),
                  if (activeRun != null)
                    FilledButton.tonalIcon(
                      onPressed: autoRunning
                          ? () => _pauseAutoRun(context, ref, currentAutoRun!)
                          : autoPaused
                          ? () => _resumeAutoRun(context, ref, currentAutoRun!)
                          : automaticAgents == 0 ||
                                runPaused ||
                                pendingItems.isNotEmpty
                          ? null
                          : () => _startAutoRun(context, ref, activeRun),
                      icon: Icon(
                        autoRunning
                            ? Icons.pause_circle_outline
                            : autoPaused
                            ? Icons.play_circle_outline
                            : Icons.autorenew,
                      ),
                      label: AppText(
                        autoRunning
                            ? '暂停自动运行'
                            : autoPaused
                            ? '恢复自动运行'
                            : '有限自动运行',
                      ),
                    ),
                  FilledButton.icon(
                    onPressed:
                        activeRun == null ||
                            activeSimulationActors.isEmpty ||
                            runPaused ||
                            autoRunning
                        ? null
                        : () => _submitAction(
                            context,
                            ref,
                            project,
                            entities,
                            simulationActors,
                            activeRun,
                          ),
                    icon: const Icon(Icons.send_outlined),
                    label: const AppText('自己补充行动'),
                  ),
                ],
              );
              if (constraints.maxWidth >= 610) return toolbar;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: toolbar,
              );
            },
          ),
          if (proposalOperation != null) ...[
            const SizedBox(height: 12),
            _AiProposalProgressBanner(
              operation: proposalOperation,
              onCancel: () => ref
                  .read(modelRequestCoordinatorProvider)
                  .cancel(proposalOperation.id),
            ),
          ],
          if (verdictOperation != null) ...[
            const SizedBox(height: 12),
            _VerdictGenerationProgressBanner(
              operation: verdictOperation,
              onReopen: activeRun == null
                  ? null
                  : () => _commitStrategicTurn(
                      context,
                      ref,
                      activeRun,
                      providerProfiles,
                      entityNames,
                    ),
              onCancel: () => ref
                  .read(modelRequestCoordinatorProvider)
                  .cancel(verdictOperation.id),
            ),
          ],
          if (latestAutoRun != null) ...[
            const SizedBox(height: 12),
            _AutoRunBanner(session: latestAutoRun),
          ],
          const SizedBox(height: 18),
          _TurnFlowGuide(
            run: activeRun,
            pendingCount: pendingItems.length,
            eligibleAgents: eligibleAgents,
          ),
          const SizedBox(height: 14),
          Expanded(
            child: isWide
                ? Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: _EventFeed(
                          events: events,
                          entityNames: entityNames,
                          onZoom: activeRun == null
                              ? (event) => _createRun(
                                  context,
                                  ref,
                                  project,
                                  simulationActors,
                                  SimulationScale.scene,
                                  linkedEventId: event.id,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 4,
                        child: _AdjudicationInbox(
                          actions: pending,
                          entityNames: entityNames,
                          batchMode:
                              activeRun?.scale == SimulationScale.strategic,
                          onApprove:
                              activeRun?.scale == SimulationScale.strategic
                              ? null
                              : (record) => _approve(
                                  context,
                                  ref,
                                  record,
                                  providerProfiles,
                                ),
                          onReject: (record) => _reject(context, ref, record),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Expanded(
                        child: _EventFeed(
                          events: events,
                          entityNames: entityNames,
                          onZoom: activeRun == null
                              ? (event) => _createRun(
                                  context,
                                  ref,
                                  project,
                                  simulationActors,
                                  SimulationScale.scene,
                                  linkedEventId: event.id,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 280,
                        child: _AdjudicationInbox(
                          actions: pending,
                          entityNames: entityNames,
                          batchMode:
                              activeRun?.scale == SimulationScale.strategic,
                          onApprove:
                              activeRun?.scale == SimulationScale.strategic
                              ? null
                              : (record) => _approve(
                                  context,
                                  ref,
                                  record,
                                  providerProfiles,
                                ),
                          onReject: (record) => _reject(context, ref, record),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showMemorySummaries(
    BuildContext context,
    WidgetRef ref,
    String branchId,
  ) async {
    final database = ref.read(databaseProvider);
    var summaries = database.loadMemorySummaries(
      projectId: projectId,
      branchId: branchId,
      kind: MemorySummaryKind.stage,
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const AppText('长期阶段记忆'),
          content: SizedBox(
            width: 720,
            height: 500,
            child: FutureBuilder<List<MemorySummaryRecord>>(
              future: summaries,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data!;
                if (items.isEmpty) {
                  return const Center(child: AppText('尚无阶段摘要。可先生成当前阶段摘要。'));
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final summary = memorySummaryFromRecord(items[index]);
                    return Card.outlined(
                      child: ExpansionTile(
                        title: AppText(summary.title),
                        subtitle: AppText(
                          '事件 ${summary.startSequence}–${summary.endSequence}',
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          16,
                        ),
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: SelectableText(summary.content),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                await LongTermMemoryService(database).refreshStageSummary(
                  projectId: projectId,
                  branchId: branchId,
                  includePartial: true,
                );
                setDialogState(() {
                  summaries = database.loadMemorySummaries(
                    projectId: projectId,
                    branchId: branchId,
                    kind: MemorySummaryKind.stage,
                  );
                });
              },
              icon: const Icon(Icons.refresh),
              label: const AppText('生成当前摘要'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const AppText('关闭'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateScale(
    WidgetRef ref,
    ProjectRecord project,
    Map<String, Object?> settings,
    SimulationScale scale,
  ) {
    final updated = Map<String, Object?>.from(settings)..['scale'] = scale.name;
    return ref
        .read(databaseProvider)
        .updateProjectSettings(projectId: project.id, settings: updated);
  }

  Future<void> _createRun(
    BuildContext context,
    WidgetRef ref,
    ProjectRecord project,
    List<WorldEntityRecord> entities,
    SimulationScale scale, {
    String? linkedEventId,
  }) async {
    final title = TextEditingController(
      text: scale == SimulationScale.strategic ? '新宏观回合' : '新人物场景',
    );
    final timeUnit = TextEditingController(text: '月');
    final location = TextEditingController();
    final stepLimit = TextEditingController(text: '20');
    final participantIds = entities.map((entity) => entity.id).toSet();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: AppText(
            scale == SimulationScale.strategic ? '开始宏观回合' : '创建人物场景',
          ),
          content: SizedBox(
            width: 620,
            height: 560,
            child: Column(
              children: [
                TextField(
                  controller: title,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: appText(context, '名称'),
                  ),
                ),
                const SizedBox(height: 12),
                if (scale == SimulationScale.strategic)
                  TextField(
                    controller: timeUnit,
                    decoration: InputDecoration(
                      labelText: appText(context, '本回合代表的时间'),
                      hintText: appText(context, '天、月、季度、年或自定义单位'),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: location,
                          decoration: InputDecoration(
                            labelText: appText(context, '地点（可留空）'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: stepLimit,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: appText(context, '场景步骤上限'),
                          ),
                        ),
                      ),
                    ],
                  ),
                if (linkedEventId != null) ...[
                  const SizedBox(height: 10),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: AppText('此场景将从所选历史事件放大，宏观时间保持暂停。'),
                  ),
                ],
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AppText(
                    '参与者',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: ListView(
                    children: [
                      for (final entity in entities)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: participantIds.contains(entity.id),
                          title: AppText(entity.name),
                          onChanged: (selected) {
                            setDialogState(() {
                              if (selected == true) {
                                participantIds.add(entity.id);
                              } else {
                                participantIds.remove(entity.id);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: title.text.trim().isEmpty || participantIds.isEmpty
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: const AppText('创建'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;
    try {
      final coordinator = SimulationCoordinator(ref.read(databaseProvider));
      if (scale == SimulationScale.strategic) {
        await coordinator.createStrategicTurn(
          projectId: project.id,
          branchId: project.currentBranchId,
          title: title.text.trim(),
          participantIds: participantIds.toList(growable: false),
          timeUnit: timeUnit.text.trim().isEmpty ? '回合' : timeUnit.text.trim(),
        );
      } else {
        await coordinator.createScene(
          projectId: project.id,
          branchId: project.currentBranchId,
          title: title.text.trim(),
          participantIds: participantIds.toList(growable: false),
          locationId: location.text.trim().isEmpty
              ? null
              : location.text.trim(),
          linkedEventId: linkedEventId,
          stepLimit: int.tryParse(stepLimit.text) ?? 20,
        );
      }
      await _updateScale(
        ref,
        project,
        decodeJsonMap(project.settingsJson),
        scale,
      );
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _togglePause(
    BuildContext context,
    WidgetRef ref,
    SimulationRun run,
  ) async {
    try {
      final coordinator = SimulationCoordinator(ref.read(databaseProvider));
      if (run.status == SimulationRunStatus.paused) {
        await coordinator.resume(run.id);
      } else {
        await coordinator.pause(run.id);
      }
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _activateConfiguredSeats(
    BuildContext context,
    WidgetRef ref,
    List<WorldEntityRecord> records,
  ) async {
    try {
      final count = await SimulationService(
        ref.read(databaseProvider),
      ).activateConfiguredSeats(records: records);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText('已启用 $count 个 AI 辅助席位')));
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _submitAction(
    BuildContext context,
    WidgetRef ref,
    ProjectRecord project,
    List<WorldEntityRecord> allEntities,
    List<WorldEntityRecord> actorEntities,
    SimulationRun run,
  ) async {
    final entities = actorEntities
        .where(
          (entity) =>
              run.participantIds.isEmpty ||
              run.participantIds.contains(entity.id),
        )
        .toList(growable: false);
    if (entities.isEmpty) return;
    var actorId = entities.first.id;
    var visibility = VisibilityLevel.private;
    final targetIds = <String>{};
    final actionType = TextEditingController(
      text: run.scale == SimulationScale.scene ? '发言或行动' : '宏观命令',
    );
    final intent = TextEditingController();
    final arguments = TextEditingController();
    final resources = TextEditingController();
    final initiative = TextEditingController(
      text: _initiativeFromRecord(entities.first).toString(),
    );
    final database = ref.read(databaseProvider);
    const draftSurface = 'manual_action';
    final savedDraft = await database.loadWorkspaceDraft(
      projectId: projectId,
      branchId: project.currentBranchId,
      surface: draftSurface,
      contextKey: run.id,
    );
    if (!context.mounted) return;
    if (savedDraft != null) {
      final payload = decodeJsonMap(savedDraft.payloadJson);
      final restoredActorId = payload['actorId'] as String?;
      if (entities.any((entity) => entity.id == restoredActorId)) {
        actorId = restoredActorId!;
      }
      visibility = enumByName(
        VisibilityLevel.values,
        payload['visibility'],
        VisibilityLevel.private,
      );
      targetIds.addAll(
        (payload['targetIds'] as List<Object?>? ?? const [])
            .whereType<String>()
            .where((id) => allEntities.any((entity) => entity.id == id)),
      );
      actionType.text = payload['actionType'] as String? ?? actionType.text;
      intent.text = payload['intent'] as String? ?? '';
      arguments.text = payload['arguments'] as String? ?? '';
      resources.text = payload['resources'] as String? ?? '';
      initiative.text = payload['initiative'] as String? ?? initiative.text;
    }
    Timer? draftTimer;
    Future<void> persistDraft() {
      return database.saveWorkspaceDraft(
        projectId: projectId,
        branchId: project.currentBranchId,
        surface: draftSurface,
        contextKey: run.id,
        payload: {
          'actorId': actorId,
          'visibility': visibility.name,
          'targetIds': targetIds.toList(growable: false),
          'actionType': actionType.text,
          'intent': intent.text,
          'arguments': arguments.text,
          'resources': resources.text,
          'initiative': initiative.text,
        },
      );
    }

    void scheduleDraftSave() {
      draftTimer?.cancel();
      draftTimer = Timer(
        const Duration(milliseconds: 450),
        () => unawaited(persistDraft()),
      );
    }

    for (final controller in [
      actionType,
      intent,
      arguments,
      resources,
      initiative,
    ]) {
      controller.addListener(scheduleDraftSave);
    }
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: AppText('提交到「${run.title}」'),
          content: SizedBox(
            width: 650,
            height: 600,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (savedDraft != null) ...[
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.restore_rounded),
                      title: AppText('已恢复上次未送出的行动'),
                    ),
                    const SizedBox(height: 4),
                  ],
                  DropdownButtonFormField<String>(
                    initialValue: actorId,
                    decoration: InputDecoration(
                      labelText: appText(context, '行动者'),
                    ),
                    items: entities
                        .map(
                          (entity) => DropdownMenuItem(
                            value: entity.id,
                            child: AppText(entity.name),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          actorId = value;
                          targetIds.remove(value);
                          initiative.text = _initiativeFromRecord(
                            entities.firstWhere((entity) => entity.id == value),
                          ).toString();
                        });
                        scheduleDraftSave();
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: initiative,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: appText(context, '主动性'),
                      helperText: appText(context, '人物场景按主动性从高到低进入正式裁定队列。'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: actionType,
                    decoration: InputDecoration(
                      labelText: appText(context, '行动类型'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: intent,
                    autofocus: true,
                    minLines: 3,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: appText(context, '行动意图'),
                      hintText: appText(context, '描述想做什么，不要直接宣布已经成功。'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: arguments,
                    decoration: InputDecoration(
                      labelText: appText(context, '依据（每行一条）'),
                    ),
                    minLines: 2,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: resources,
                    decoration: InputDecoration(
                      labelText: appText(context, '申请资源（每行 key=数量，可留空）'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final entity in allEntities)
                          if (entity.id != actorId)
                            FilterChip(
                              label: AppText(entity.name),
                              selected: targetIds.contains(entity.id),
                              onSelected: (selected) {
                                setDialogState(() {
                                  if (selected) {
                                    targetIds.add(entity.id);
                                  } else {
                                    targetIds.remove(entity.id);
                                  }
                                });
                                scheduleDraftSave();
                              },
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<VisibilityLevel>(
                    initialValue: visibility,
                    decoration: InputDecoration(
                      labelText: appText(context, '保密等级'),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: VisibilityLevel.private,
                        child: AppText('私密'),
                      ),
                      DropdownMenuItem(
                        value: VisibilityLevel.restricted,
                        child: AppText('部分相关方可知'),
                      ),
                      DropdownMenuItem(
                        value: VisibilityLevel.public,
                        child: AppText('公开'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => visibility = value);
                        scheduleDraftSave();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (intent.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const AppText('送交裁定'),
            ),
          ],
        ),
      ),
    );
    draftTimer?.cancel();
    for (final controller in [
      actionType,
      intent,
      arguments,
      resources,
      initiative,
    ]) {
      controller.removeListener(scheduleDraftSave);
    }
    if (accepted != true) {
      await persistDraft();
      for (final controller in [
        actionType,
        intent,
        arguments,
        resources,
        initiative,
      ]) {
        controller.dispose();
      }
      return;
    }
    try {
      await SimulationService(database).submitAction(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: run.id,
        actorId: actorId,
        actionType: actionType.text.trim(),
        intent: intent.text.trim(),
        arguments: _nonEmptyLines(arguments.text),
        targetIds: targetIds.toList(growable: false),
        requestedResources: _parseResources(resources.text),
        initiative: int.tryParse(initiative.text.trim()) ?? 0,
        visibility: visibility,
      );
      await database.deleteWorkspaceDraft(
        projectId: projectId,
        branchId: project.currentBranchId,
        surface: draftSurface,
        contextKey: run.id,
      );
    } on Object catch (error) {
      await persistDraft();
      if (context.mounted) _showError(context, error);
    } finally {
      for (final controller in [
        actionType,
        intent,
        arguments,
        resources,
        initiative,
      ]) {
        controller.dispose();
      }
    }
  }

  Future<void> _approve(
    BuildContext context,
    WidgetRef ref,
    ActionProposalRecord record,
    List<ProviderProfileRecord> providerProfiles,
  ) async {
    final action = actionFromRecord(record);
    final narrative = TextEditingController(text: action.intent);
    final verdict = TextEditingController();
    String? providerProfileId = providerProfiles.firstOrNull?.id;
    final database = ref.read(databaseProvider);
    const draftSurface = 'scene_adjudication';
    final savedDraft = await database.loadWorkspaceDraft(
      projectId: projectId,
      branchId: action.branchId,
      surface: draftSurface,
      contextKey: action.id,
    );
    if (!context.mounted) return;
    if (savedDraft != null) {
      final payload = decodeJsonMap(savedDraft.payloadJson);
      providerProfileId =
          payload['providerProfileId'] as String? ?? providerProfileId;
      verdict.text = payload['verdict'] as String? ?? '';
      narrative.text = payload['publicNarrative'] as String? ?? action.intent;
    }
    Timer? draftTimer;
    Future<void> persistDraft({String status = 'editing'}) {
      return database.saveWorkspaceDraft(
        projectId: projectId,
        branchId: action.branchId,
        surface: draftSurface,
        contextKey: action.id,
        payload: {
          'providerProfileId': providerProfileId,
          'verdict': verdict.text,
          'publicNarrative': narrative.text,
        },
        status: status,
      );
    }

    void scheduleDraftSave() {
      draftTimer?.cancel();
      draftTimer = Timer(
        const Duration(milliseconds: 450),
        () => unawaited(persistDraft()),
      );
    }

    verdict.addListener(scheduleDraftSave);
    narrative.addListener(scheduleDraftSave);
    var generating = false;
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          Future<void> generateDraft() async {
            final selectedProfileId = providerProfileId;
            if (selectedProfileId == null) return;
            setDialogState(() => generating = true);
            await persistDraft(status: 'generating');
            final operation = ref
                .read(modelRequestCoordinatorProvider)
                .begin('AI 主持判词');
            try {
              final draft =
                  await AdjudicationNarrator(
                    database: ref.read(databaseProvider),
                    credentials: ref.read(credentialStoreProvider),
                  ).generate(
                    projectId: projectId,
                    providerProfileId: selectedProfileId,
                    actions: [action],
                    currentDecisions: {action.id: true},
                    cancellation: operation.cancellation,
                  );
              final item = draft.actions.first;
              verdict.text = item.verdict;
              if (item.publicNarrative.isNotEmpty) {
                narrative.text = item.publicNarrative;
              }
              await persistDraft(status: 'ready');
              if (!context.mounted) return;
              setDialogState(() {
                generating = false;
              });
            } on Object catch (error) {
              if (context.mounted) _showError(context, error);
            } finally {
              operation.complete();
              if (context.mounted) {
                setDialogState(() => generating = false);
              }
            }
          }

          return AlertDialog(
            title: const AppText('裁定并提交场景事件'),
            content: SizedBox(
              width: 620,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      action.intent,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (savedDraft != null) ...[
                      const SizedBox(height: 8),
                      const AppText('已恢复上次未完成的判词草稿。'),
                    ],
                    if (action.arguments.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      for (final item in action.arguments) AppText('• $item'),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: providerProfileId,
                            decoration: InputDecoration(
                              labelText: appText(context, '判词模型'),
                            ),
                            items: providerProfiles
                                .map(
                                  (profile) => DropdownMenuItem(
                                    value: profile.id,
                                    child: AppText(
                                      '${profile.name} · ${profile.defaultModel}',
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                            onChanged: generating
                                ? null
                                : (value) {
                                    setDialogState(
                                      () => providerProfileId = value,
                                    );
                                    scheduleDraftSave();
                                  },
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton.tonalIcon(
                          onPressed: providerProfileId == null || generating
                              ? null
                              : generateDraft,
                          icon: generating
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.auto_awesome_outlined),
                          label: const AppText('AI 起草判词'),
                        ),
                      ],
                    ),
                    if (providerProfiles.isEmpty) ...[
                      const SizedBox(height: 8),
                      const AppText('尚未配置模型；你仍可手动填写判词。'),
                    ],
                    const SizedBox(height: 14),
                    TextField(
                      controller: verdict,
                      minLines: 3,
                      maxLines: 6,
                      decoration: InputDecoration(
                        labelText: appText(context, '主持判词'),
                        helperText: appText(
                          context,
                          '说明行动结果、原因、代价与后续影响；AI 只起草，最终由你确认。',
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: narrative,
                      minLines: 3,
                      maxLines: 6,
                      decoration: InputDecoration(
                        labelText: appText(context, '公开叙事'),
                        helperText: appText(context, '私密行动不会向其他席位公开这段文字。'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: generating
                    ? null
                    : () => Navigator.pop(dialogContext, false),
                child: const AppText('返回'),
              ),
              FilledButton(
                onPressed: generating
                    ? null
                    : () => Navigator.pop(dialogContext, true),
                child: const AppText('确认裁定并发生'),
              ),
            ],
          );
        },
      ),
    );
    draftTimer?.cancel();
    verdict.removeListener(scheduleDraftSave);
    narrative.removeListener(scheduleDraftSave);
    if (accepted != true) {
      await persistDraft();
      verdict.dispose();
      narrative.dispose();
      return;
    }
    try {
      final commit = await SimulationService(database).approveAction(
        record,
        publicNarrative: narrative.text.trim(),
        adjudicationNarrative: verdict.text.trim(),
      );
      await database.deleteWorkspaceDraft(
        projectId: projectId,
        branchId: action.branchId,
        surface: draftSurface,
        contextKey: action.id,
      );
      if (commit.eventIds.isNotEmpty) {
        _scheduleSocialReaction(ref, commit.eventIds.last);
      }
    } on Object catch (error) {
      await persistDraft();
      if (context.mounted) _showError(context, error);
    } finally {
      verdict.dispose();
      narrative.dispose();
    }
  }

  Future<void> _reject(
    BuildContext context,
    WidgetRef ref,
    ActionProposalRecord record,
  ) async {
    try {
      await SimulationService(ref.read(databaseProvider)).rejectAction(record);
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _commitStrategicTurn(
    BuildContext context,
    WidgetRef ref,
    SimulationRun run,
    List<ProviderProfileRecord> providerProfiles,
    Map<String, String> entityNames,
  ) async {
    try {
      final coordinator = SimulationCoordinator(ref.read(databaseProvider));
      final preview = await coordinator.previewStrategicTurn(runId: run.id);
      if (!context.mounted) return;
      final conflictActionIds = preview.conflicts
          .expand((conflict) => conflict.actionIds)
          .toSet();
      final adjudicationResult = await showDialog<_StrategicAdjudicationResult>(
        context: context,
        builder: (dialogContext) => _StrategicAdjudicationDialog(
          projectId: projectId,
          run: run,
          preview: preview,
          conflictActionIds: conflictActionIds,
          entityNames: entityNames,
          providerProfiles: providerProfiles,
          database: ref.read(databaseProvider),
          credentials: ref.read(credentialStoreProvider),
          requestCoordinator: ref.read(modelRequestCoordinatorProvider),
        ),
      );
      if (adjudicationResult == null) return;
      final result = await coordinator.commitStrategicTurn(
        runId: run.id,
        adjudication: adjudicationResult.adjudication,
        publicNarratives: adjudicationResult.publicNarratives,
        adjudicationNotes: adjudicationResult.adjudicationNotes,
        adjudicationSummary: adjudicationResult.summary,
        randomSeed: preview.randomSeed,
      );
      _scheduleSocialReaction(ref, result.eventId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(
            '已提交 ${result.committedActionCount} 项、'
            '驳回 ${result.rejectedActionCount} 项命令；'
            '${result.conflicts.length} 组冲突均已闭合。',
          ),
        ),
      );
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _closeScene(
    BuildContext context,
    WidgetRef ref,
    ProjectRecord project,
    SimulationRun run,
  ) async {
    final outcome = TextEditingController();
    final narrative = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: AppText('关闭场景 · ${run.title}'),
          content: SizedBox(
            width: 600,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: outcome,
                  autofocus: true,
                  minLines: 3,
                  maxLines: 6,
                  onChanged: (_) => setDialogState(() {}),
                  decoration: InputDecoration(
                    labelText: appText(context, '真实结果'),
                    helperText: appText(context, '参与者会把结果写入各自认知；宏观时间不会重复推进。'),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: narrative,
                  minLines: 2,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: appText(context, '公开叙事（可留空）'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AppText('返回'),
            ),
            FilledButton(
              onPressed: outcome.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: const AppText('提交并关闭'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;
    try {
      await SimulationCoordinator(ref.read(databaseProvider)).closeScene(
        runId: run.id,
        outcome: outcome.text.trim(),
        publicNarrative: narrative.text.trim(),
      );
      await _updateScale(
        ref,
        project,
        decodeJsonMap(project.settingsJson),
        SimulationScale.strategic,
      );
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _startAutoRun(
    BuildContext context,
    WidgetRef ref,
    SimulationRun run,
  ) async {
    final defaultSteps = run.scale == SimulationScale.strategic
        ? 5
        : (run.stepLimit - run.currentStep).clamp(1, 20);
    final steps = TextEditingController(text: defaultSteps.toString());
    final tokens = TextEditingController(text: '50000');
    final cost = TextEditingController();
    final concurrency = TextEditingController(text: '3');
    String? errorText;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: AppText(
            run.scale == SimulationScale.strategic
                ? '有限自动运行 · 宏观回合'
                : '有限自动运行 · 人物场景',
          ),
          content: SizedBox(
            width: 620,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppText(
                    'World-Weaver 会在每次模型调用前预留最坏情况下的 Token 和费用，'
                    '随时暂停会取消正在生成且尚未提交的输出。',
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: steps,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: run.scale == SimulationScale.strategic
                                ? '宏观回合上限（1–5）'
                                : '场景步骤上限（1–20）',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: concurrency,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: appText(context, '并发席位（1–5）'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tokens,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: appText(context, '总 Token 上限'),
                      helperText: appText(
                        context,
                        '默认 50,000；结构化输出修复和备用模型也计入。',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cost,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: appText(context, '费用上限 USD（可选）'),
                      helperText: appText(context, '启用后，任何缺少价格的模型都会在请求前停止。'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppText(
                    run.scale == SimulationScale.strategic
                        ? '宏观预检一旦发现冲突、资源问题或需人工确认的规则，'
                              '自动运行会保留提案并停止。'
                        : '人物行动会按主动性依次裁定；遇到需人工确认的规则时'
                              '会保留提案并停止。',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 10),
                    AppText(
                      errorText!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: () {
                final stepValue = int.tryParse(steps.text.trim());
                final tokenValue = int.tryParse(tokens.text.trim());
                final concurrencyValue = int.tryParse(concurrency.text.trim());
                final costValue = cost.text.trim().isEmpty
                    ? null
                    : double.tryParse(cost.text.trim());
                final maximumSteps = run.scale == SimulationScale.strategic
                    ? 5
                    : 20;
                if (stepValue == null ||
                    stepValue < 1 ||
                    stepValue > maximumSteps ||
                    tokenValue == null ||
                    tokenValue < 1 ||
                    concurrencyValue == null ||
                    concurrencyValue < 1 ||
                    concurrencyValue > 5 ||
                    (cost.text.trim().isNotEmpty &&
                        (costValue == null ||
                            !costValue.isFinite ||
                            costValue <= 0))) {
                  setDialogState(() => errorText = '请检查步骤、Token、费用和并发上限。');
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              child: const AppText('启动'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) return;
    try {
      await ref
          .read(autoRunControllerProvider)
          .start(
            projectId: projectId,
            simulationRunId: run.id,
            policy: AutoRunPolicy(
              maxSteps: int.parse(steps.text.trim()),
              maxTokens: int.parse(tokens.text.trim()),
              maxCostUsd: cost.text.trim().isEmpty
                  ? null
                  : double.parse(cost.text.trim()),
              maxConcurrent: int.parse(concurrency.text.trim()),
            ),
          );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: AppText('有限自动运行已启动')));
      }
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _pauseAutoRun(
    BuildContext context,
    WidgetRef ref,
    AutoRunRecord session,
  ) async {
    try {
      await ref.read(autoRunControllerProvider).pause(session.id);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: AppText('自动运行已暂停')));
      }
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _resumeAutoRun(
    BuildContext context,
    WidgetRef ref,
    AutoRunRecord session,
  ) async {
    try {
      await ref.read(autoRunControllerProvider).resume(session.id);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: AppText('自动运行已恢复')));
      }
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _runAgents(
    BuildContext context,
    WidgetRef ref,
    SimulationRun run,
    int eligibleAgents,
  ) async {
    var actionsPerSeat = run.scale == SimulationScale.strategic ? 3 : 1;
    final acceptedCount = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const AppText('让 AI 提交本轮行动'),
          content: SizedBox(
            width: 700,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText('每个 AI 席位可以同时提出主行动和配套行动，随后全部进入主持裁定，不会直接成为事实。'),
                const SizedBox(height: 18),
                SegmentedButton<int>(
                  segments: [
                    const ButtonSegment(value: 1, label: AppText('快速 · 1 项')),
                    const ButtonSegment(value: 2, label: AppText('标准 · 2 项')),
                    if (run.scale == SimulationScale.strategic)
                      const ButtonSegment(value: 3, label: AppText('丰富 · 3 项')),
                    if (run.scale == SimulationScale.strategic)
                      const ButtonSegment(value: 4, label: AppText('深入 · 4 项')),
                    if (run.scale == SimulationScale.strategic)
                      const ButtonSegment(value: 5, label: AppText('完整 · 5 项')),
                  ],
                  selected: {actionsPerSeat},
                  onSelectionChanged: (selection) {
                    setDialogState(() => actionsPerSeat = selection.first);
                  },
                ),
                const SizedBox(height: 14),
                AppText(
                  '预计生成 ${eligibleAgents * actionsPerSeat} 项提案。'
                  '数量越多，模型输出 Token 和费用通常越高。',
                ),
                if (actionsPerSeat > 1) ...[
                  const SizedBox(height: 8),
                  const AppText('模型会把行动分成主行动、外交/情报/资源/支援等不同方向，避免重复同一件事。'),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const AppText('取消'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext, actionsPerSeat),
              icon: const Icon(Icons.smart_toy_outlined),
              label: AppText('生成 ${eligibleAgents * actionsPerSeat} 项提案'),
            ),
          ],
        ),
      ),
    );
    if (acceptedCount == null) return;
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: AppText(
          '正在让 $eligibleAgents 个 AI 席位分别准备 '
          '$acceptedCount 项行动…',
        ),
      ),
    );
    final operation = ref
        .read(modelRequestCoordinatorProvider)
        .begin(
          '手动席位行动：${run.title}',
          scopeKey: 'simulation-proposals:$projectId:${run.id}',
        );
    late final List<AgentTurnResult> results;
    try {
      results =
          await AgentTurnRunner(
            database: ref.read(databaseProvider),
            credentials: ref.read(credentialStoreProvider),
          ).runEligibleSeats(
            projectId: projectId,
            simulationRunId: run.id,
            actionsPerSeat: acceptedCount,
            cancellation: operation.cancellation,
            onProgress: (progress) {
              operation.updateProgress(
                ModelOperationProgress(
                  completed: progress.completed,
                  total: progress.total,
                  failed: progress.failed,
                  warningCount: progress.warningCount,
                  activeLabels: progress.activeNames,
                  detail: progress.lastCompletedName == null
                      ? null
                      : '${progress.lastCompletedName} 已返回',
                ),
              );
            },
          );
    } finally {
      operation.complete();
    }
    if (!context.mounted) return;
    messenger.hideCurrentSnackBar();
    final succeeded = results.where((result) => result.success).length;
    final proposalCount = results
        .where((result) => result.success)
        .fold<int>(
          0,
          (total, result) =>
              total + (result.actionIds.isEmpty ? 1 : result.actionIds.length),
        );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText('AI 提案完成 · 共 $proposalCount 项'),
        content: SizedBox(
          width: 560,
          child: ListView(
            shrinkWrap: true,
            children: [
              AppText('$succeeded 个 AI 席位成功提交。所有行动仍需你确认后才会结算。'),
              const SizedBox(height: 10),
              for (final result in results)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    result.success
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    color: result.success
                        ? Theme.of(dialogContext).colorScheme.secondary
                        : Theme.of(dialogContext).colorScheme.error,
                  ),
                  title: AppText(result.entityName),
                  subtitle: AppText(result.message),
                ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AppText('进入主持裁定'),
          ),
        ],
      ),
    );
  }

  void _scheduleSocialReaction(WidgetRef ref, String eventId) {
    final database = ref.read(databaseProvider);
    final credentials = ref.read(credentialStoreProvider);
    unawaited(
      SocialSimulationService(database: database, credentials: credentials)
          .generatePublicDiscussion(
            projectId: projectId,
            sourceEventId: eventId,
          )
          .catchError((Object _) {
            return const SocialSimulationResult(
              invitedActors: 0,
              createdMessages: 0,
            );
          }),
    );
  }
}

class _TurnFlowGuide extends StatelessWidget {
  const _TurnFlowGuide({
    required this.run,
    required this.pendingCount,
    required this.eligibleAgents,
  });

  final SimulationRun? run;
  final int pendingCount;
  final int eligibleAgents;

  @override
  Widget build(BuildContext context) {
    final currentStep = run == null
        ? 0
        : pendingCount == 0
        ? 1
        : 2;
    final isScene = run?.scale == SimulationScale.scene;
    final descriptions = [
      isScene ? '建立场景并选择参与者' : '建立一个新的宏观回合',
      eligibleAgents == 0
          ? '请先配置 AI 席位，或自己补充行动'
          : isScene
          ? '让角色依次提出行动'
          : '每个 AI 席位默认可提出 2 项行动',
      isScene ? '逐项通过、驳回并填写判词' : '审阅全部命令，让 AI 起草判词后统一结算',
    ];
    return Card(
      margin: EdgeInsets.zero,
      color: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.42),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 760;
            final steps = [
              _FlowStep(
                number: 1,
                title: isScene ? '创建场景' : '开始回合',
                description: descriptions[0],
                state: _stepState(0, currentStep),
              ),
              _FlowStep(
                number: 2,
                title: '收集行动',
                description: descriptions[1],
                state: _stepState(1, currentStep),
              ),
              _FlowStep(
                number: 3,
                title: '主持裁定',
                description: descriptions[2],
                state: _stepState(2, currentStep),
                badge: pendingCount > 0 ? '$pendingCount 项待裁定' : null,
              ),
            ];
            if (compact) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      for (var index = 0; index < steps.length; index++) ...[
                        Expanded(
                          child: _CompactFlowMarker(
                            number: index + 1,
                            title: switch (index) {
                              0 => isScene ? '创建场景' : '开始回合',
                              1 => '收集行动',
                              _ => '主持裁定',
                            },
                            state: _stepState(index, currentStep),
                          ),
                        ),
                        if (index != steps.length - 1)
                          const Icon(Icons.chevron_right, size: 18),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppText(
                    descriptions[currentStep],
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (pendingCount > 0) ...[
                    const SizedBox(height: 4),
                    AppText(
                      '$pendingCount 项待裁定',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              );
            }
            return Row(
              children: [
                for (var index = 0; index < steps.length; index++) ...[
                  Expanded(child: steps[index]),
                  if (index != steps.length - 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Icon(Icons.arrow_forward, size: 18),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CompactFlowMarker extends StatelessWidget {
  const _CompactFlowMarker({
    required this.number,
    required this.title,
    required this.state,
  });

  final int number;
  final String title;
  final _FlowStepState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = state == _FlowStepState.current;
    final done = state == _FlowStepState.done;
    final color = done ? scheme.secondary : scheme.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active || done ? color : scheme.surfaceContainerHighest,
          ),
          alignment: Alignment.center,
          child: done
              ? Icon(Icons.check, size: 16, color: scheme.onPrimary)
              : AppText(
                  '$number',
                  style: TextStyle(
                    color: active ? scheme.onPrimary : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        const SizedBox(height: 3),
        AppText(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: active || done ? color : scheme.onSurfaceVariant,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

enum _FlowStepState { waiting, current, done }

_FlowStepState _stepState(int step, int current) {
  if (step < current) return _FlowStepState.done;
  if (step == current) return _FlowStepState.current;
  return _FlowStepState.waiting;
}

class _FlowStep extends StatelessWidget {
  const _FlowStep({
    required this.number,
    required this.title,
    required this.description,
    required this.state,
    this.badge,
  });

  final int number;
  final String title;
  final String description;
  final _FlowStepState state;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = state == _FlowStepState.current;
    final done = state == _FlowStepState.done;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: active
            ? scheme.primaryContainer.withValues(alpha: 0.62)
            : scheme.surface.withValues(alpha: done ? 0.7 : 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active
              ? scheme.primary.withValues(alpha: 0.55)
              : scheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: done
                ? scheme.secondary
                : active
                ? scheme.primary
                : scheme.surfaceContainerHighest,
            foregroundColor: done || active
                ? scheme.onPrimary
                : scheme.onSurfaceVariant,
            child: done
                ? const Icon(Icons.check, size: 18)
                : AppText('$number'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppText(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (badge != null)
                      AppText(
                        badge!,
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                AppText(
                  description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StrategicAdjudicationResult {
  const _StrategicAdjudicationResult({
    required this.adjudication,
    required this.publicNarratives,
    required this.adjudicationNotes,
    required this.summary,
  });

  final StrategicTurnAdjudication adjudication;
  final Map<String, String> publicNarratives;
  final Map<String, String> adjudicationNotes;
  final String summary;
}

String _strategicAdjudicationScopeKey(String projectId, String runId) =>
    'simulation-verdicts:$projectId:$runId';

class _StrategicAdjudicationDialog extends StatefulWidget {
  const _StrategicAdjudicationDialog({
    required this.projectId,
    required this.run,
    required this.preview,
    required this.conflictActionIds,
    required this.entityNames,
    required this.providerProfiles,
    required this.database,
    required this.credentials,
    required this.requestCoordinator,
  });

  final String projectId;
  final SimulationRun run;
  final StrategicTurnPreview preview;
  final Set<String> conflictActionIds;
  final Map<String, String> entityNames;
  final List<ProviderProfileRecord> providerProfiles;
  final AppDatabase database;
  final CredentialStore credentials;
  final ModelRequestCoordinator requestCoordinator;

  @override
  State<_StrategicAdjudicationDialog> createState() =>
      _StrategicAdjudicationDialogState();
}

class _StrategicAdjudicationDialogState
    extends State<_StrategicAdjudicationDialog> {
  static const _draftSurface = 'strategic_adjudication';

  late final Map<String, bool> _actionDecisions;
  late final Map<String, bool?> _ruleDecisions;
  late final Map<String, TextEditingController> _verdicts;
  late final Map<String, TextEditingController> _publicNarratives;
  final _summary = TextEditingController();
  final _guidance = TextEditingController();
  String? _providerProfileId;
  bool _generating = false;
  int _draftCompleted = 0;
  int _draftTotal = 0;
  String? _draftActorName;
  bool _restoringDraft = true;
  bool _restoredDraft = false;
  int _restoredVerdictCount = 0;
  String? _restoredDraftStatus;
  bool _draftFinalized = false;
  Timer? _draftTimer;
  StreamSubscription<List<ModelOperation>>? _operationSubscription;
  ModelOperation? _generationOperation;
  String? _generationError;

  String get _operationScopeKey =>
      _strategicAdjudicationScopeKey(widget.projectId, widget.run.id);

  @override
  void initState() {
    super.initState();
    _actionDecisions = {
      for (final action in widget.preview.actions)
        action.id: !widget.preview.validationIssues.containsKey(action.id),
    };
    _ruleDecisions = {
      for (final request in widget.preview.ruleAdjudications) request.id: null,
    };
    _verdicts = {
      for (final action in widget.preview.actions)
        action.id: TextEditingController(),
    };
    _publicNarratives = {
      for (final action in widget.preview.actions)
        action.id: TextEditingController(
          text: action.visibility == VisibilityLevel.public
              ? action.intent
              : '',
        ),
    };
    _providerProfileId = widget.providerProfiles.firstOrNull?.id;
    for (final controller in [
      ..._verdicts.values,
      ..._publicNarratives.values,
      _summary,
      _guidance,
    ]) {
      controller.addListener(_scheduleDraftSave);
    }
    _operationSubscription = widget.requestCoordinator.watchOperations().listen(
      _handleOperations,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreDraft());
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    unawaited(_operationSubscription?.cancel());
    if (!_restoringDraft &&
        !_draftFinalized &&
        _generationOperation == null &&
        !_generating) {
      unawaited(_persistDraft());
    }
    for (final controller in _verdicts.values) {
      controller.removeListener(_scheduleDraftSave);
      controller.dispose();
    }
    for (final controller in _publicNarratives.values) {
      controller.removeListener(_scheduleDraftSave);
      controller.dispose();
    }
    _summary.removeListener(_scheduleDraftSave);
    _guidance.removeListener(_scheduleDraftSave);
    _summary.dispose();
    _guidance.dispose();
    super.dispose();
  }

  void _handleOperations(List<ModelOperation> operations) {
    final operation = operations
        .where((item) => item.scopeKey == _operationScopeKey)
        .firstOrNull;
    final previous = _generationOperation;
    if (!mounted) return;
    final progress = operation?.progress;
    setState(() {
      _generationOperation = operation;
      _generating = operation != null;
      if (progress != null) {
        _draftCompleted = progress.completed;
        _draftTotal = progress.total;
        _draftActorName = progress.activeLabels.firstOrNull;
      }
    });
    if (previous != null && operation == null) {
      unawaited(_restoreDraft(refresh: true));
    }
  }

  void _scheduleDraftSave() {
    if (_restoringDraft) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 450), () {
      unawaited(_persistDraft());
    });
  }

  Map<String, Object?> _draftPayload() => {
    'providerProfileId': _providerProfileId,
    'guidance': _guidance.text,
    'summary': _summary.text,
    'actionDecisions': _actionDecisions,
    'ruleDecisions': _ruleDecisions,
    'verdicts': {
      for (final entry in _verdicts.entries) entry.key: entry.value.text,
    },
    'publicNarratives': {
      for (final entry in _publicNarratives.entries)
        entry.key: entry.value.text,
    },
    if (_generationError != null) 'generationError': _generationError,
  };

  Future<void> _persistDraft({String status = 'editing'}) {
    return widget.database.saveWorkspaceDraft(
      projectId: widget.projectId,
      branchId: widget.run.branchId,
      surface: _draftSurface,
      contextKey: widget.run.id,
      payload: _draftPayload(),
      status: status,
    );
  }

  Future<void> _restoreDraft({bool refresh = false}) async {
    final draft = await widget.database.loadWorkspaceDraft(
      projectId: widget.projectId,
      branchId: widget.run.branchId,
      surface: _draftSurface,
      contextKey: widget.run.id,
    );
    if (!mounted) return;
    if (draft == null) {
      setState(() => _restoringDraft = false);
      return;
    }
    final payload = decodeJsonMap(draft.payloadJson);
    final actionDecisions =
        payload['actionDecisions'] as Map<Object?, Object?>? ?? const {};
    final ruleDecisions =
        payload['ruleDecisions'] as Map<Object?, Object?>? ?? const {};
    final verdicts = payload['verdicts'] as Map<Object?, Object?>? ?? const {};
    final narratives =
        payload['publicNarratives'] as Map<Object?, Object?>? ?? const {};
    _restoringDraft = true;
    final restoredVerdictCount = verdicts.values
        .whereType<String>()
        .where((value) => value.trim().isNotEmpty)
        .length;
    setState(() {
      _providerProfileId =
          payload['providerProfileId'] as String? ?? _providerProfileId;
      _guidance.text = payload['guidance'] as String? ?? '';
      _summary.text = payload['summary'] as String? ?? '';
      for (final id in _actionDecisions.keys) {
        final value = actionDecisions[id];
        if (value is bool) _actionDecisions[id] = value;
        final verdict = verdicts[id];
        if (verdict is String) _verdicts[id]?.text = verdict;
        final narrative = narratives[id];
        if (narrative is String) _publicNarratives[id]?.text = narrative;
      }
      for (final id in _ruleDecisions.keys) {
        final value = ruleDecisions[id];
        if (value is bool || value == null) {
          _ruleDecisions[id] = value as bool?;
        }
      }
      _generationError = payload['generationError'] as String?;
      _restoredVerdictCount = restoredVerdictCount;
      _restoredDraftStatus = draft.status;
      _restoredDraft = true;
      _restoringDraft = false;
    });
  }

  Future<void> _generateDraft() async {
    final profileId = _providerProfileId;
    if (profileId == null) return;
    final existing = widget.requestCoordinator.operationForScope(
      _operationScopeKey,
    );
    if (existing != null) {
      _handleOperations(widget.requestCoordinator.activeOperations);
      return;
    }
    setState(() {
      _generating = true;
      _draftCompleted = 0;
      _draftTotal = widget.preview.actions.length;
      _draftActorName = null;
      _generationError = null;
      _restoredDraft = false;
    });
    await _persistDraft(status: 'generating');
    final operation = widget.requestCoordinator.begin(
      'AI 宏观回合裁定',
      scopeKey: _operationScopeKey,
    );
    try {
      final draft =
          await AdjudicationNarrator(
            database: widget.database,
            credentials: widget.credentials,
          ).generate(
            projectId: widget.projectId,
            providerProfileId: profileId,
            actions: widget.preview.actions,
            currentDecisions: _actionDecisions,
            conflictActionIds: widget.conflictActionIds,
            validationIssues: widget.preview.validationIssues,
            guidance: _guidance.text,
            cancellation: operation.cancellation,
            onPartialDraft: (partial, completed, total) async {
              await _persistGeneratedDraft(
                partial,
                status: completed >= total ? 'ready' : 'generating',
              );
              if (!mounted) return;
              setState(() {
                _summary.text = partial.summary;
                for (final item in partial.actions) {
                  _actionDecisions[item.actionId] =
                      widget.preview.validationIssues.containsKey(item.actionId)
                      ? false
                      : item.approved;
                  _verdicts[item.actionId]?.text = item.verdict;
                  _publicNarratives[item.actionId]?.text = item.publicNarrative;
                }
              });
            },
            onProgress: (completed, total, actionId) {
              final action = actionId == null
                  ? null
                  : widget.preview.actions
                        .where((candidate) => candidate.id == actionId)
                        .firstOrNull;
              final actorName = action == null
                  ? null
                  : widget.entityNames[action.actorId] ?? action.actorId;
              operation.updateProgress(
                ModelOperationProgress(
                  completed: completed,
                  total: total,
                  activeLabels: actorName == null ? const [] : [actorName],
                  detail: actorName == null ? null : '正在为 $actorName 起草判词',
                ),
              );
              if (!mounted) return;
              setState(() {
                _draftCompleted = completed;
                _draftTotal = total;
                _draftActorName = actorName;
              });
            },
          );
      await _persistGeneratedDraft(draft);
      if (!mounted) return;
      setState(() {
        _summary.text = draft.summary;
        for (final item in draft.actions) {
          _actionDecisions[item.actionId] =
              widget.preview.validationIssues.containsKey(item.actionId)
              ? false
              : item.approved;
          _verdicts[item.actionId]?.text = item.verdict;
          _publicNarratives[item.actionId]?.text = item.publicNarrative;
        }
      });
    } on Object catch (error) {
      await _persistGenerationFailure(error);
      if (mounted) {
        setState(() => _generationError = error.toString());
        _showError(context, error);
      }
    } finally {
      operation.complete();
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _persistGeneratedDraft(
    AdjudicationDraft generated, {
    String status = 'ready',
  }) async {
    final saved = await widget.database.loadWorkspaceDraft(
      projectId: widget.projectId,
      branchId: widget.run.branchId,
      surface: _draftSurface,
      contextKey: widget.run.id,
    );
    final payload = saved == null
        ? <String, Object?>{}
        : Map<String, Object?>.from(decodeJsonMap(saved.payloadJson));
    final decisions = <String, Object?>{
      ...?((payload['actionDecisions'] as Map<Object?, Object?>?)?.map(
        (key, value) => MapEntry(key.toString(), value),
      )),
    };
    final verdicts = <String, Object?>{
      ...?((payload['verdicts'] as Map<Object?, Object?>?)?.map(
        (key, value) => MapEntry(key.toString(), value),
      )),
    };
    final narratives = <String, Object?>{
      ...?((payload['publicNarratives'] as Map<Object?, Object?>?)?.map(
        (key, value) => MapEntry(key.toString(), value),
      )),
    };
    for (final item in generated.actions) {
      decisions[item.actionId] =
          widget.preview.validationIssues.containsKey(item.actionId)
          ? false
          : item.approved;
      verdicts[item.actionId] = item.verdict;
      narratives[item.actionId] = item.publicNarrative;
    }
    payload
      ..['providerProfileId'] = _providerProfileId
      ..['guidance'] = payload['guidance'] ?? ''
      ..['summary'] = generated.summary
      ..['actionDecisions'] = decisions
      ..['ruleDecisions'] =
          payload['ruleDecisions'] ?? Map<String, bool?>.from(_ruleDecisions)
      ..['verdicts'] = verdicts
      ..['publicNarratives'] = narratives
      ..remove('generationError');
    await widget.database.saveWorkspaceDraft(
      projectId: widget.projectId,
      branchId: widget.run.branchId,
      surface: _draftSurface,
      contextKey: widget.run.id,
      payload: payload,
      status: status,
    );
  }

  Future<void> _persistGenerationFailure(Object error) async {
    final saved = await widget.database.loadWorkspaceDraft(
      projectId: widget.projectId,
      branchId: widget.run.branchId,
      surface: _draftSurface,
      contextKey: widget.run.id,
    );
    final payload = saved == null
        ? <String, Object?>{
            'providerProfileId': _providerProfileId,
            'guidance': '',
            'summary': '',
            'actionDecisions': Map<String, bool>.from(_actionDecisions),
            'ruleDecisions': Map<String, bool?>.from(_ruleDecisions),
            'verdicts': const <String, String>{},
            'publicNarratives': const <String, String>{},
          }
        : Map<String, Object?>.from(decodeJsonMap(saved.payloadJson));
    payload['generationError'] = error.toString();
    await widget.database.saveWorkspaceDraft(
      projectId: widget.projectId,
      branchId: widget.run.branchId,
      surface: _draftSurface,
      contextKey: widget.run.id,
      payload: payload,
      status: 'failed',
    );
  }

  Future<void> _submit() async {
    final unresolvedRules = widget.preview.ruleAdjudications.where(
      (request) =>
          (_actionDecisions[request.actionId] ?? true) &&
          _ruleDecisions[request.id] == null,
    );
    if (unresolvedRules.isNotEmpty) return;
    final result = _StrategicAdjudicationResult(
      adjudication: StrategicTurnAdjudication(
        actionDecisions: Map.unmodifiable(_actionDecisions),
        ruleDecisions: Map.unmodifiable({
          for (final entry in _ruleDecisions.entries)
            if (entry.value != null) entry.key: entry.value!,
        }),
      ),
      publicNarratives: Map.unmodifiable({
        for (final entry in _publicNarratives.entries)
          if (entry.value.text.trim().isNotEmpty)
            entry.key: entry.value.text.trim(),
      }),
      adjudicationNotes: Map.unmodifiable({
        for (final entry in _verdicts.entries)
          if (entry.value.text.trim().isNotEmpty)
            entry.key: entry.value.text.trim(),
      }),
      summary: _summary.text.trim(),
    );
    _draftTimer?.cancel();
    _draftFinalized = true;
    await widget.database.deleteWorkspaceDraft(
      projectId: widget.projectId,
      branchId: widget.run.branchId,
      surface: _draftSurface,
      contextKey: widget.run.id,
    );
    if (!mounted) return;
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final dialogWidth = (size.width - 72).clamp(320.0, 920.0);
    final dialogHeight = (size.height - 150).clamp(430.0, 760.0);
    final actionById = {
      for (final action in widget.preview.actions) action.id: action,
    };
    final actionsByActor = <String, List<ActionProposal>>{};
    for (final action in widget.preview.actions) {
      actionsByActor.putIfAbsent(action.actorId, () => []).add(action);
    }
    final unresolvedRules = widget.preview.ruleAdjudications.where(
      (request) =>
          (_actionDecisions[request.actionId] ?? true) &&
          _ruleDecisions[request.id] == null,
    );
    return AlertDialog(
      title: AppText('主持裁定 · ${widget.run.title}'),
      content: SizedBox(
        width: dialogWidth,
        height: dialogHeight,
        child: ListView(
          children: [
            AppText(
              '本轮共 ${widget.preview.actions.length} 项行动。'
              '你可以自己判，也可以先让 AI 起草；任何 AI 建议都要经你确认后才会结算。',
            ),
            if (_restoredDraft) ...[
              const SizedBox(height: 10),
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: ListTile(
                  dense: true,
                  leading: Icon(
                    _restoredVerdictCount > 0
                        ? Icons.restore_rounded
                        : Icons.info_outline,
                  ),
                  title: AppText(
                    _restoredVerdictCount > 0
                        ? '已恢复上次未完成的主持裁定（$_restoredVerdictCount 项判词）'
                        : '已恢复裁定表单，但其中还没有生成判词',
                  ),
                  subtitle: AppText(
                    _restoredVerdictCount > 0
                        ? '已生成的内容会继续保留；确认结算后草稿才会清除。'
                        : _restoredDraftStatus == 'generating'
                        ? '上次生成在首项判词完成前中断了，请重新点击“为所有国家生成判词”。'
                        : '这里只恢复了行动选择和输入框；请重新生成或手动填写判词。',
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Card(
              color: Theme.of(
                context,
              ).colorScheme.primaryContainer.withValues(alpha: 0.42),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      'AI 批量生成判词（推荐）',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    const AppText(
                      '选择模型后，AI 会按国家逐项起草判词；沉浸模式每项以 1200–1800 字为目标。生成结果仍需你审核。',
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _providerProfileId,
                      decoration: InputDecoration(
                        labelText: appText(context, '判词模型'),
                      ),
                      items: widget.providerProfiles
                          .map(
                            (profile) => DropdownMenuItem(
                              value: profile.id,
                              child: AppText(
                                '${profile.name} · ${profile.defaultModel}',
                              ),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: _generating
                          ? null
                          : (value) {
                              setState(() => _providerProfileId = value);
                              _scheduleDraftSave();
                            },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _guidance,
                      minLines: 1,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: appText(context, '给主持人的补充要求（可留空）'),
                        hintText: appText(context, '例如：本轮更重视经济约束，避免直接爆发全面战争。'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonalIcon(
                        onPressed: _providerProfileId == null || _generating
                            ? null
                            : _generateDraft,
                        icon: _generating
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.auto_awesome_outlined),
                        label: const AppText('✨ 为所有国家生成判词'),
                      ),
                    ),
                    if (_generating) ...[
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _draftTotal == 0
                            ? null
                            : _draftCompleted / _draftTotal,
                      ),
                      const SizedBox(height: 6),
                      AppText(
                        '判词生成进度：$_draftCompleted/$_draftTotal'
                        '${_draftActorName == null ? '' : ' · 正在裁定 $_draftActorName'}',
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _generationOperation == null
                              ? null
                              : () => widget.requestCoordinator.cancel(
                                  _generationOperation!.id,
                                ),
                          icon: const Icon(Icons.stop_circle_outlined),
                          label: const AppText('停止生成'),
                        ),
                      ),
                    ],
                    if (_generationError != null) ...[
                      const SizedBox(height: 10),
                      AppText(
                        '上次生成未完成：$_generationError',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    if (widget.providerProfiles.isEmpty)
                      const AppText('尚未配置模型；你仍可手动完成全部裁定。'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _summary,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: appText(context, '本轮主持总结（创作者可见）'),
              ),
            ),
            const SizedBox(height: 18),
            AppText('按行动者判定', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final entry in actionsByActor.entries)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.account_balance_outlined),
                  ),
                  title: AppText(
                    widget.entityNames[entry.key] ?? entry.key,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: AppText(
                    '${entry.value.length} 项行动'
                    '${entry.value.any((action) => widget.conflictActionIds.contains(action.id)) ? ' · 涉及冲突' : ''}'
                    '${entry.value.any((action) => widget.preview.validationIssues.containsKey(action.id)) ? ' · 有待处理问题' : ''}',
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  children: [
                    for (final action in entry.value)
                      _StrategicActionCard(
                        action: action,
                        actorName:
                            widget.entityNames[action.actorId] ??
                            action.actorId,
                        inConflict: widget.conflictActionIds.contains(
                          action.id,
                        ),
                        validationIssue:
                            widget.preview.validationIssues[action.id],
                        approved: _actionDecisions[action.id] ?? true,
                        verdict: _verdicts[action.id]!,
                        publicNarrative: _publicNarratives[action.id]!,
                        onDecisionChanged: (approved) {
                          if (!widget.preview.validationIssues.containsKey(
                            action.id,
                          )) {
                            setState(
                              () => _actionDecisions[action.id] = approved,
                            );
                            _scheduleDraftSave();
                          }
                        },
                      ),
                  ],
                ),
              ),
            if (widget.preview.conflicts.isNotEmpty) ...[
              const SizedBox(height: 14),
              AppText('冲突与反制', style: Theme.of(context).textTheme.titleLarge),
              for (final conflict in widget.preview.conflicts)
                ListTile(
                  leading: Icon(
                    conflict.reciprocal ? Icons.swap_horiz : Icons.call_merge,
                  ),
                  title: AppText(conflict.reciprocal ? '双方互相反制' : '争夺同一目标'),
                  subtitle: AppText(
                    conflict.actionIds
                        .map((id) => actionById[id]?.intent ?? id)
                        .join(' ↔ '),
                  ),
                ),
            ],
            if (widget.preview.ruleAdjudications.isNotEmpty) ...[
              const SizedBox(height: 14),
              AppText('规则裁定', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final request in widget.preview.ruleAdjudications)
                if (_actionDecisions[request.actionId] ?? true)
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          title: AppText(request.ruleName),
                          subtitle: AppText(
                            '${actionById[request.actionId]?.intent ?? request.actionId}\n'
                            '${request.explanation}',
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          child: SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(
                                value: true,
                                label: AppText('应用规则'),
                              ),
                              ButtonSegment(
                                value: false,
                                label: AppText('跳过规则'),
                              ),
                            ],
                            emptySelectionAllowed: true,
                            selected: {?_ruleDecisions[request.id]},
                            onSelectionChanged: (selection) {
                              setState(() {
                                _ruleDecisions[request.id] =
                                    selection.firstOrNull;
                              });
                              _scheduleDraftSave();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _generating ? null : () => Navigator.pop(context),
          child: const AppText('返回收集行动'),
        ),
        FilledButton.icon(
          onPressed: _generating || unresolvedRules.isNotEmpty ? null : _submit,
          icon: const Icon(Icons.gavel_outlined),
          label: const AppText('确认裁定并结算'),
        ),
      ],
    );
  }
}

class _StrategicActionCard extends StatelessWidget {
  const _StrategicActionCard({
    required this.action,
    required this.actorName,
    required this.inConflict,
    required this.approved,
    required this.verdict,
    required this.publicNarrative,
    required this.onDecisionChanged,
    this.validationIssue,
  });

  final ActionProposal action;
  final String actorName;
  final bool inConflict;
  final bool approved;
  final String? validationIssue;
  final TextEditingController verdict;
  final TextEditingController publicNarrative;
  final ValueChanged<bool> onDecisionChanged;

  @override
  Widget build(BuildContext context) {
    final forcedReject = validationIssue != null;
    final qualityWarning = action.payload['qualityWarning'] as String?;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: Icon(
          forcedReject
              ? Icons.error_outline
              : inConflict
              ? Icons.warning_amber_rounded
              : Icons.assignment_outlined,
        ),
        title: AppText('$actorName · ${action.actionType}'),
        subtitle: AppText(action.intent),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Chip(
                  label: AppText(_visibilityLabel(action.visibility)),
                  visualDensity: VisualDensity.compact,
                ),
                if (inConflict)
                  const Chip(
                    label: AppText('涉及冲突或反制'),
                    visualDensity: VisualDensity.compact,
                  ),
                if (validationIssue != null)
                  Chip(
                    label: AppText(validationIssue!),
                    visualDensity: VisualDensity.compact,
                  ),
                if (qualityWarning != null)
                  Chip(
                    avatar: const Icon(Icons.info_outline, size: 16),
                    label: AppText(qualityWarning),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
          if (action.arguments.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final argument in action.arguments)
              Align(
                alignment: Alignment.centerLeft,
                child: AppText('• $argument'),
              ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.check_circle_outline),
                  label: AppText('通过'),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.cancel_outlined),
                  label: AppText('驳回'),
                ),
              ],
              selected: {forcedReject ? false : approved},
              onSelectionChanged: forcedReject
                  ? null
                  : (selection) => onDecisionChanged(selection.first),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: verdict,
            minLines: 2,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: appText(context, '主持判词'),
              hintText: appText(context, '说明结果、原因、代价和后续影响。'),
            ),
          ),
          if (action.visibility == VisibilityLevel.public) ...[
            const SizedBox(height: 12),
            TextField(
              controller: publicNarrative,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: appText(context, '公开叙事'),
                helperText: appText(context, '会进入其他角色可见的世界记录。'),
              ),
            ),
          ] else ...[
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.centerLeft,
              child: AppText('这是私密行动：判词只供创作者与相关席位查看，不进入公开叙事。'),
            ),
          ],
        ],
      ),
    );
  }
}

class _AutoRunBanner extends StatelessWidget {
  const _AutoRunBanner({required this.session});

  final AutoRunRecord session;

  @override
  Widget build(BuildContext context) {
    final status = enumByName(
      AutoRunStatus.values,
      session.status,
      AutoRunStatus.failed,
    );
    final running = status == AutoRunStatus.running;
    final paused = status == AutoRunStatus.paused;
    final color = switch (status) {
      AutoRunStatus.running => Theme.of(context).colorScheme.primary,
      AutoRunStatus.completed => Theme.of(context).colorScheme.secondary,
      AutoRunStatus.paused ||
      AutoRunStatus.stopped => Theme.of(context).colorScheme.tertiary,
      AutoRunStatus.failed => Theme.of(context).colorScheme.error,
    };
    final costSuffix = session.unknownCostCount == 0
        ? ''
        : ' · ${session.unknownCostCount} 次调用缺少价格';
    return Material(
      color: color.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(14),
      child: ListTile(
        leading: Icon(
          running
              ? Icons.autorenew
              : paused
              ? Icons.pause_circle_outline
              : status == AutoRunStatus.completed
              ? Icons.check_circle_outline
              : status == AutoRunStatus.failed
              ? Icons.error_outline
              : Icons.stop_circle_outlined,
          color: color,
        ),
        title: AppText(
          '有限自动运行 · ${_autoRunStatusLabel(status)} · '
          '${session.completedSteps}/${session.maxSteps}',
        ),
        subtitle: AppText(
          '${session.detail.isEmpty ? '正在按预算推进' : session.detail}\n'
          '${session.totalTokens}/${session.maxTokens} Token · '
          '${formatUsdMicros(session.costMicrousd)}$costSuffix',
        ),
        isThreeLine: true,
      ),
    );
  }
}

class _AiProposalProgressBanner extends StatelessWidget {
  const _AiProposalProgressBanner({
    required this.operation,
    required this.onCancel,
  });

  final ModelOperation operation;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final progress = operation.progress;
    final color = Theme.of(context).colorScheme.primary;
    final active = progress?.activeLabels ?? const <String>[];
    final status = progress == null
        ? '正在整理席位与上下文…'
        : active.isEmpty
        ? '正在等待下一批席位…'
        : '正在生成：${active.join('、')}';
    final warningText = progress == null || progress.warningCount == 0
        ? ''
        : ' · ${progress.warningCount} 项篇幅不足但已保留';
    final failedText = progress == null || progress.failed == 0
        ? ''
        : ' · ${progress.failed} 席失败';

    return Material(
      color: color.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 13, 10, 13),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                value: progress?.fraction,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    progress == null
                        ? 'AI 提案正在启动'
                        : 'AI 提案进度 · ${progress.completed}/${progress.total} 席',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(value: progress?.fraction),
                  const SizedBox(height: 6),
                  StreamBuilder<int>(
                    stream: Stream<int>.periodic(
                      const Duration(seconds: 1),
                      (value) => value,
                    ),
                    builder: (context, _) {
                      final elapsed = DateTime.now()
                          .toUtc()
                          .difference(operation.startedAt)
                          .inSeconds;
                      return AppText(
                        '$status · 已等待 ${elapsed < 0 ? 0 : elapsed} 秒'
                        '$failedText$warningText',
                        style: Theme.of(context).textTheme.bodySmall,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: onCancel,
              icon: const Icon(Icons.stop_circle_outlined),
              label: const AppText('停止生成'),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerdictGenerationProgressBanner extends StatelessWidget {
  const _VerdictGenerationProgressBanner({
    required this.operation,
    required this.onReopen,
    required this.onCancel,
  });

  final ModelOperation operation;
  final VoidCallback? onReopen;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final progress = operation.progress;
    final active = progress?.activeLabels.firstOrNull;
    return Material(
      color: Theme.of(
        context,
      ).colorScheme.secondaryContainer.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 26,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                value: progress?.fraction,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    progress == null
                        ? 'AI 判词正在启动'
                        : 'AI 判词生成进度 · ${progress.completed}/${progress.total}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(value: progress?.fraction),
                  const SizedBox(height: 5),
                  AppText(
                    active == null ? '任务仍在后台运行' : '正在为 $active 起草判词',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (onReopen != null)
              TextButton.icon(
                onPressed: onReopen,
                icon: const Icon(Icons.open_in_new),
                label: const AppText('返回裁定'),
              ),
            TextButton.icon(
              onPressed: onCancel,
              icon: const Icon(Icons.stop_circle_outlined),
              label: const AppText('停止'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventFeed extends StatefulWidget {
  const _EventFeed({
    required this.events,
    required this.entityNames,
    this.onZoom,
  });

  final AsyncValue<List<WorldEventRecord>> events;
  final Map<String, String> entityNames;
  final ValueChanged<WorldEventRecord>? onZoom;

  @override
  State<_EventFeed> createState() => _EventFeedState();
}

class _EventFeedState extends State<_EventFeed> {
  bool _simulationOnly = true;
  String? _selectedActorId;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    _simulationOnly ? '推演记录' : '全部审计记录',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: true,
                      label: AppText('只看推演'),
                      icon: Icon(Icons.auto_stories_outlined),
                    ),
                    ButtonSegment(
                      value: false,
                      label: AppText('全部审计'),
                      icon: Icon(Icons.fact_check_outlined),
                    ),
                  ],
                  selected: {_simulationOnly},
                  onSelectionChanged: (selection) {
                    setState(() => _simulationOnly = selection.first);
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: widget.events.when(
              data: (allItems) {
                final items = allItems
                    .where(
                      (item) =>
                          !_simulationOnly ||
                          _isPlayerFacingEvent(eventFromRecord(item)),
                    )
                    .toList(growable: false)
                    .reversed
                    .toList(growable: false);
                if (items.isEmpty) {
                  return LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.history_toggle_off, size: 42),
                                const SizedBox(height: 10),
                                AppText(_simulationOnly ? '还没有推演结果' : '历史尚未开始'),
                                const SizedBox(height: 4),
                                AppText(
                                  _simulationOnly
                                      ? '先开始回合、收集行动并完成主持裁定，结果会出现在这里。'
                                      : '创建一次推演并提交结果，第一条世界事件会出现在这里。',
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                final actorIds =
                    items
                        .map(eventFromRecord)
                        .map((event) => event.actorId)
                        .whereType<String>()
                        .toSet()
                        .toList(growable: false)
                      ..sort(
                        (left, right) => (widget.entityNames[left] ?? left)
                            .compareTo(widget.entityNames[right] ?? right),
                      );
                final selectedActorId = actorIds.contains(_selectedActorId)
                    ? _selectedActorId
                    : null;
                final visibleItems = selectedActorId == null
                    ? items
                    : items
                          .where(
                            (item) =>
                                eventFromRecord(item).actorId ==
                                selectedActorId,
                          )
                          .toList(growable: false);
                return Column(
                  children: [
                    if (_simulationOnly && actorIds.isNotEmpty)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                        child: Row(
                          children: [
                            FilterChip(
                              label: const AppText('全部'),
                              selected: selectedActorId == null,
                              onSelected: (_) {
                                setState(() => _selectedActorId = null);
                              },
                            ),
                            for (final actorId in actorIds) ...[
                              const SizedBox(width: 8),
                              FilterChip(
                                label: AppText(
                                  widget.entityNames[actorId] ?? actorId,
                                ),
                                selected: selectedActorId == actorId,
                                onSelected: (_) {
                                  setState(() => _selectedActorId = actorId);
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
                        itemCount: visibleItems.length,
                        itemBuilder: (context, index) {
                          final event = visibleItems[index];
                          final domain = eventFromRecord(event);
                          final privateEvent = domain.publicNarrative.isEmpty;
                          return Card.outlined(
                            key: ValueKey(event.id),
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ExpansionTile(
                              leading: CircleAvatar(
                                radius: 17,
                                child: AppText('${event.sequence}'),
                              ),
                              title: AppText(
                                _eventTitle(domain, widget.entityNames),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: domain.actorId == null
                                  ? privateEvent
                                        ? const AppText('仅创作者可见')
                                        : null
                                  : AppText(
                                      '${widget.entityNames[domain.actorId] ?? domain.actorId!}'
                                      '${privateEvent ? ' · 仅创作者可见' : ''}',
                                    ),
                              childrenPadding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                12,
                              ),
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: SelectableText(
                                    _eventNarrative(domain, widget.entityNames),
                                  ),
                                ),
                                if (domain.type ==
                                    'strategic.turn.committed') ...[
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: FilledButton.tonalIcon(
                                      onPressed: () => _showVerdictReader(
                                        context,
                                        domain,
                                        widget.entityNames,
                                      ),
                                      icon: const Icon(
                                        Icons.chrome_reader_mode_outlined,
                                      ),
                                      label: const AppText('沉浸式查看本轮判词'),
                                    ),
                                  ),
                                ],
                                if (widget.onZoom != null &&
                                    _isPlayerFacingEvent(domain) &&
                                    domain.type != 'scene.closed')
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      onPressed: () => widget.onZoom!(event),
                                      icon: const Icon(
                                        Icons.zoom_in_map_outlined,
                                      ),
                                      label: const AppText('打开事件聚焦场景'),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: AppText(error.toString())),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdjudicationInbox extends StatelessWidget {
  const _AdjudicationInbox({
    required this.actions,
    required this.entityNames,
    required this.onReject,
    this.onApprove,
    this.batchMode = false,
  });

  final AsyncValue<List<ActionProposalRecord>> actions;
  final Map<String, String> entityNames;
  final ValueChanged<ActionProposalRecord>? onApprove;
  final ValueChanged<ActionProposalRecord> onReject;
  final bool batchMode;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 10),
            child: Row(
              children: [
                AppText(
                  batchMode ? '本轮行动提案' : '逐项裁定队列',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                Icon(
                  batchMode ? Icons.inventory_2_outlined : Icons.gavel_outlined,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: actions.when(
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: AppText(batchMode ? '等待 AI 或玩家提交本轮行动' : '没有待处理行动'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final action = actionFromRecord(item);
                    final qualityWarning =
                        action.payload['qualityWarning'] as String?;
                    return Card(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.45),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              '${entityNames[action.actorId] ?? action.actorId}'
                              ' · ${action.actionType}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            AppText(
                              action.intent,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (qualityWarning != null) ...[
                              const SizedBox(height: 6),
                              AppText(
                                qualityWarning,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.tertiary,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            AppText(
                              batchMode
                                  ? '待统一裁定 · ${_visibilityLabel(action.visibility)}'
                                  : '队列 ${index + 1} · 主动性 ${action.initiative}',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            const SizedBox(height: 8),
                            if (batchMode)
                              const Align(
                                alignment: Alignment.centerRight,
                                child: AppText('请点击上方“③ 裁定 / AI 生成判词”统一处理'),
                              )
                            else
                              Row(
                                children: [
                                  TextButton(
                                    onPressed: index > 0
                                        ? null
                                        : () => onReject(item),
                                    child: const AppText('驳回'),
                                  ),
                                  const Spacer(),
                                  FilledButton.tonal(
                                    onPressed: onApprove == null || index > 0
                                        ? null
                                        : () => onApprove!(item),
                                    child: AppText(
                                      index == 0 ? '裁定队首' : '等待前序行动',
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: AppText(error.toString())),
            ),
          ),
        ],
      ),
    );
  }
}

bool _isPlayerFacingEvent(SimulationEvent event) {
  if (event.publicNarrative.trim().isNotEmpty) return true;
  if (event.sourceActionId != null) return true;
  if (const {'strategic.turn.committed', 'scene.closed'}.contains(event.type)) {
    return true;
  }
  return event.truePayload['simulationRunId'] is String;
}

String _eventTitle(SimulationEvent event, Map<String, String> entityNames) {
  final actorName = event.actorId == null
      ? null
      : entityNames[event.actorId!] ?? event.actorId;
  final typeLabel = switch (event.type) {
    'strategic.turn.committed' => '宏观回合结算',
    'scene.closed' => '人物场景结束',
    'memory.summary.created' => '长期记忆已整理',
    'control.seat.configured' => '角色控制配置已更新',
    'control.host.changed' => '主持权配置已更新',
    'simulation.started' => '推演已开始',
    'simulation.paused' => '推演已暂停',
    'simulation.resumed' => '推演已恢复',
    'rule.effect' => '规则效果',
    _ => event.type,
  };
  return actorName == null ? typeLabel : '$actorName · $typeLabel';
}

String _eventNarrative(SimulationEvent event, Map<String, String> entityNames) {
  final payload = event.truePayload;
  final summary = payload['adjudicationSummary'] as String?;
  final actionVerdict = payload['adjudicationNarrative'] as String?;
  final publicNarrative = event.publicNarrative.trim();
  if (event.type == 'strategic.turn.committed') {
    var verdictCount = 0;
    var actionCount = 0;
    final rawActions = payload['actions'];
    if (rawActions is List<Object?>) {
      for (final raw in rawActions.whereType<Map<Object?, Object?>>()) {
        actionCount += 1;
        final verdict = (raw['adjudicationNarrative'] as String? ?? '').trim();
        if (verdict.isNotEmpty) verdictCount += 1;
      }
    }
    final sections = <String>[
      if (summary?.trim().isNotEmpty == true) summary!.trim(),
      if (publicNarrative.isNotEmpty) '公开结果：\n$publicNarrative',
      verdictCount == 0
          ? '本轮未生成详细主持判词，只保存了公开结算结果。'
          : '本轮已保存 $verdictCount/$actionCount 项详细判词，请点击“沉浸式查看本轮判词”阅读。',
    ];
    if (sections.isNotEmpty) return sections.join('\n\n');
    final rawActionsCount = rawActions is List<Object?> ? rawActions.length : 0;
    return '本轮已经结算 $rawActionsCount 项行动；详细结果保存在创作者记录中。';
  }
  final sections = <String>[
    if (actionVerdict?.trim().isNotEmpty == true) actionVerdict!.trim(),
    if (publicNarrative.isNotEmpty) publicNarrative,
  ];
  if (sections.isNotEmpty) return sections.join('\n\n');
  final intent = payload['intent'] as String?;
  if (intent?.trim().isNotEmpty == true) {
    return '私密行动：${intent!.trim()}';
  }
  return switch (event.type) {
    'control.seat.configured' => '这是一条角色控制配置记录，不属于推演剧情。',
    'control.host.changed' => '这是一条主持权配置记录，不属于推演剧情。',
    'memory.summary.created' => '系统整理了一份长期记忆，不会直接改变世界状态。',
    _ => '这是一条仅供创作者查阅的内部审计记录。',
  };
}

void _showVerdictReader(
  BuildContext context,
  SimulationEvent event,
  Map<String, String> entityNames,
) {
  showDialog<void>(
    context: context,
    useSafeArea: false,
    builder: (context) =>
        _ImmersiveVerdictDialog(event: event, entityNames: entityNames),
  );
}

class _ImmersiveVerdictDialog extends StatefulWidget {
  const _ImmersiveVerdictDialog({
    required this.event,
    required this.entityNames,
  });

  final SimulationEvent event;
  final Map<String, String> entityNames;

  @override
  State<_ImmersiveVerdictDialog> createState() =>
      _ImmersiveVerdictDialogState();
}

class _ImmersiveVerdictDialogState extends State<_ImmersiveVerdictDialog> {
  String? _selectedActorId;

  @override
  Widget build(BuildContext context) {
    final payload = widget.event.truePayload;
    final rawActions = payload['actions'];
    final actions = rawActions is List<Object?>
        ? rawActions
              .whereType<Map<Object?, Object?>>()
              .map(
                (raw) =>
                    raw.map((key, value) => MapEntry(key.toString(), value)),
              )
              .toList(growable: false)
        : const <Map<String, Object?>>[];
    final groups = <String, List<Map<String, Object?>>>{};
    for (final action in actions) {
      final actorId = action['actorId'] as String? ?? '';
      groups.putIfAbsent(actorId, () => []).add(action);
    }
    final selectedActorId = groups.containsKey(_selectedActorId)
        ? _selectedActorId
        : groups.keys.firstOrNull;
    final selectedActions =
        groups[selectedActorId] ?? const <Map<String, Object?>>[];
    final verdictCount = actions
        .where(
          (action) => (action['adjudicationNarrative'] as String? ?? '')
              .trim()
              .isNotEmpty,
        )
        .length;

    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
          title: const AppText('沉浸式判词阅读'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Center(
                child: AppText('$verdictCount/${actions.length} 项已有判词'),
              ),
            ),
          ],
        ),
        body: Row(
          children: [
            SizedBox(
              width: 280,
              child: Material(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final entry in groups.entries)
                      ListTile(
                        selected: selectedActorId == entry.key,
                        leading: const CircleAvatar(
                          child: Icon(Icons.account_balance_outlined),
                        ),
                        title: AppText(
                          widget.entityNames[entry.key] ??
                              (entry.key.isEmpty ? '未知行动者' : entry.key),
                        ),
                        subtitle: AppText('${entry.value.length} 项行动'),
                        onTap: () =>
                            setState(() => _selectedActorId = entry.key),
                      ),
                  ],
                ),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: selectedActions.isEmpty
                  ? const Center(child: AppText('本轮没有可阅读的行动。'))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(40, 32, 48, 60),
                      children: [
                        AppText(
                          widget.entityNames[selectedActorId] ??
                              selectedActorId ??
                              '未知行动者',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 20),
                        for (
                          var index = 0;
                          index < selectedActions.length;
                          index++
                        ) ...[
                          _ImmersiveVerdictSection(
                            index: index,
                            action: selectedActions[index],
                          ),
                          if (index < selectedActions.length - 1)
                            const Divider(height: 52),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImmersiveVerdictSection extends StatelessWidget {
  const _ImmersiveVerdictSection({required this.index, required this.action});

  final int index;
  final Map<String, Object?> action;

  @override
  Widget build(BuildContext context) {
    final verdict = (action['adjudicationNarrative'] as String? ?? '').trim();
    final intent = (action['intent'] as String? ?? '').trim();
    final publicNarrative = (action['publicNarrative'] as String? ?? '').trim();
    final approved = action['status'] != 'rejected';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppText(
              '${index + 1}. ${action['actionType'] ?? '行动'}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Chip(label: AppText(approved ? '裁定通过' : '裁定驳回')),
          ],
        ),
        const SizedBox(height: 12),
        AppText('原行动', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        SelectableText(intent.isEmpty ? '未保存原行动正文。' : intent),
        const SizedBox(height: 20),
        AppText('主持判词', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SelectableText(
          verdict.isEmpty ? '本项行动在结算时没有生成或填写详细判词。公开结算词不能代替主持判词。' : verdict,
          style: const TextStyle(fontSize: 17, height: 1.8),
        ),
        if (publicNarrative.isNotEmpty) ...[
          const SizedBox(height: 22),
          AppText('公开结果', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          SelectableText(publicNarrative),
        ],
      ],
    );
  }
}

String _visibilityLabel(VisibilityLevel visibility) => switch (visibility) {
  VisibilityLevel.private => '私密',
  VisibilityLevel.restricted => '部分相关方可知',
  VisibilityLevel.public => '公开',
  VisibilityLevel.creatorOnly => '仅创作者',
};

List<String> _nonEmptyLines(String value) {
  return value
      .split('\n')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

Map<String, num> _parseResources(String value) {
  final result = <String, num>{};
  for (final line in _nonEmptyLines(value)) {
    final separator = line.indexOf('=');
    if (separator <= 0) continue;
    final key = line.substring(0, separator).trim();
    final amount = num.tryParse(line.substring(separator + 1).trim());
    if (key.isNotEmpty && amount != null && amount >= 0) {
      result[key] = amount;
    }
  }
  return result;
}

int _initiativeFromRecord(WorldEntityRecord record) {
  final values = entityFromRecord(record).values;
  for (final key in const ['initiative', '主动性']) {
    final value = values[key];
    if (value is num) return value.toInt();
  }
  return 0;
}

String _runStatusLabel(SimulationRunStatus status) => switch (status) {
  SimulationRunStatus.active => '进行中',
  SimulationRunStatus.collecting => '收集命令',
  SimulationRunStatus.adjudicating => '裁定中',
  SimulationRunStatus.paused => '已暂停',
  SimulationRunStatus.completed => '已完成',
  SimulationRunStatus.cancelled => '已取消',
};

String _autoRunStatusLabel(AutoRunStatus status) => switch (status) {
  AutoRunStatus.running => '运行中',
  AutoRunStatus.paused => '已暂停',
  AutoRunStatus.stopped => '已停止',
  AutoRunStatus.completed => '已完成',
  AutoRunStatus.failed => '失败',
};

void _showError(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: AppText(error.toString()),
      backgroundColor: Theme.of(context).colorScheme.error,
    ),
  );
}
