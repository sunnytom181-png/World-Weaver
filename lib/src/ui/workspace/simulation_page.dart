import 'package:flutter/material.dart';

import '../../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import '../../models/model_pricing.dart';
import '../../simulation/agent_turn_runner.dart';
import '../../simulation/auto_run_controller.dart';
import '../../simulation/long_term_memory_service.dart';
import '../../simulation/simulation_coordinator.dart';
import '../../simulation/simulation_service.dart';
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
    final worldClock = WorldClockState.fromJson(settings['worldClock']);
    final selectedScale =
        activeRun?.scale ??
        enumByName(
          SimulationScale.values,
          settings['scale'],
          SimulationScale.strategic,
        );
    final eligibleAgents = entities.where((record) {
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
    final automaticAgents = entities.where((record) {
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

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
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
                    const AppText('行动先成为提案；场景逐步裁定，宏观命令统一结算。'),
                  ],
                ),
              ),
              _ScaleSegment(
                scale: selectedScale,
                enabled: activeRun == null,
                onChanged: (scale) =>
                    _updateScale(ref, project, settings, scale),
              ),
              Chip(
                avatar: const Icon(Icons.schedule_outlined, size: 18),
                label: AppText(
                  activeRun?.scale == SimulationScale.scene
                      ? '场景锚点：第 ${activeRun!.anchorTimeStep} ${worldClock.unit}'
                      : '世界时间：${worldClock.label}',
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () =>
                    _showMemorySummaries(context, ref, project.currentBranchId),
                icon: const Icon(Icons.history_edu_outlined),
                label: const AppText('长期记忆'),
              ),
              if (activeRun == null)
                FilledButton.tonalIcon(
                  onPressed: entities.isEmpty
                      ? null
                      : () => _createRun(
                          context,
                          ref,
                          project,
                          entities,
                          selectedScale,
                        ),
                  icon: const Icon(Icons.add_circle_outline),
                  label: AppText(
                    selectedScale == SimulationScale.strategic
                        ? '开始宏观回合'
                        : '创建人物场景',
                  ),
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
                if (activeRun.scale == SimulationScale.strategic)
                  FilledButton.icon(
                    onPressed: pendingItems.isEmpty || runPaused || autoRunning
                        ? null
                        : () => _commitStrategicTurn(context, ref, activeRun),
                    icon: const Icon(Icons.gavel_outlined),
                    label: AppText('预检并结算（${pendingItems.length}）'),
                  )
                else
                  FilledButton.icon(
                    onPressed: autoRunning
                        ? null
                        : () => _closeScene(context, ref, project, activeRun),
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const AppText('关闭场景'),
                  ),
              ],
              FilledButton.tonalIcon(
                onPressed:
                    eligibleAgents == 0 ||
                        activeRun == null ||
                        runPaused ||
                        autoRunning
                    ? null
                    : () => _runAgents(context, ref, activeRun),
                icon: const Icon(Icons.smart_toy_outlined),
                label: AppText('让 AI 行动（$eligibleAgents）'),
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
                    entities.isEmpty ||
                        activeRun == null ||
                        runPaused ||
                        autoRunning
                    ? null
                    : () => _submitAction(
                        context,
                        ref,
                        project,
                        entities,
                        activeRun,
                      ),
                icon: const Icon(Icons.send_outlined),
                label: const AppText('提交行动'),
              ),
            ],
          ),
          if (latestAutoRun != null) ...[
            const SizedBox(height: 12),
            _AutoRunBanner(session: latestAutoRun),
          ],
          const SizedBox(height: 18),
          Expanded(
            child: isWide
                ? Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: _EventFeed(
                          events: events,
                          onZoom: activeRun == null
                              ? (event) => _createRun(
                                  context,
                                  ref,
                                  project,
                                  entities,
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
                          batchMode:
                              activeRun?.scale == SimulationScale.strategic,
                          onApprove:
                              activeRun?.scale == SimulationScale.strategic
                              ? null
                              : (record) => _approve(context, ref, record),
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
                          onZoom: activeRun == null
                              ? (event) => _createRun(
                                  context,
                                  ref,
                                  project,
                                  entities,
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
                          batchMode:
                              activeRun?.scale == SimulationScale.strategic,
                          onApprove:
                              activeRun?.scale == SimulationScale.strategic
                              ? null
                              : (record) => _approve(context, ref, record),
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

  Future<void> _submitAction(
    BuildContext context,
    WidgetRef ref,
    ProjectRecord project,
    List<WorldEntityRecord> allEntities,
    SimulationRun run,
  ) async {
    final entities = allEntities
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
    if (accepted != true) return;
    try {
      await SimulationService(ref.read(databaseProvider)).submitAction(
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
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _approve(
    BuildContext context,
    WidgetRef ref,
    ActionProposalRecord record,
  ) async {
    final action = actionFromRecord(record);
    final narrative = TextEditingController(text: action.intent);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AppText('裁定并提交场景事件'),
        content: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                action.intent,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (action.arguments.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final item in action.arguments) AppText('• $item'),
              ],
              const SizedBox(height: 18),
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const AppText('返回'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const AppText('确认发生'),
          ),
        ],
      ),
    );
    if (accepted != true) return;
    try {
      await SimulationService(
        ref.read(databaseProvider),
      ).approveAction(record, publicNarrative: narrative.text.trim());
    } on Object catch (error) {
      if (context.mounted) _showError(context, error);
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
  ) async {
    try {
      final coordinator = SimulationCoordinator(ref.read(databaseProvider));
      final preview = await coordinator.previewStrategicTurn(runId: run.id);
      if (!context.mounted) return;
      final conflictActionIds = preview.conflicts
          .expand((conflict) => conflict.actionIds)
          .toSet();
      final actionDecisions = {
        for (final action in preview.actions)
          action.id: !preview.validationIssues.containsKey(action.id),
      };
      final ruleDecisions = <String, bool?>{
        for (final request in preview.ruleAdjudications) request.id: null,
      };
      final actionById = {
        for (final action in preview.actions) action.id: action,
      };
      final adjudication = await showDialog<StrategicTurnAdjudication>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) {
            final unresolvedRules = preview.ruleAdjudications.where(
              (request) =>
                  (actionDecisions[request.actionId] ?? true) &&
                  ruleDecisions[request.id] == null,
            );
            return AlertDialog(
              title: AppText('提交前裁定 · ${run.title}'),
              content: SizedBox(
                width: 720,
                height: 650,
                child: ListView(
                  children: [
                    AppText(
                      '预检发现 ${preview.conflicts.length} 组冲突、'
                      '${preview.ruleAdjudications.length} 项规则裁定和 '
                      '${preview.validationIssues.length} 项资源问题。',
                    ),
                    const SizedBox(height: 16),
                    AppText(
                      '行动去留',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    for (final action in preview.actions)
                      Card(
                        child: SwitchListTile(
                          value: actionDecisions[action.id] ?? true,
                          onChanged:
                              preview.validationIssues.containsKey(action.id)
                              ? null
                              : (value) => setDialogState(
                                  () => actionDecisions[action.id] = value,
                                ),
                          secondary: Icon(
                            conflictActionIds.contains(action.id)
                                ? Icons.warning_amber_rounded
                                : Icons.check_circle_outline,
                          ),
                          title: AppText(action.intent),
                          subtitle: AppText(
                            [
                              action.actionType,
                              if (conflictActionIds.contains(action.id))
                                '涉及冲突/反制',
                              ?preview.validationIssues[action.id],
                            ].join(' · '),
                          ),
                        ),
                      ),
                    if (preview.conflicts.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      AppText(
                        '冲突与反制',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      for (final conflict in preview.conflicts)
                        ListTile(
                          leading: Icon(
                            conflict.reciprocal
                                ? Icons.swap_horiz
                                : Icons.call_merge,
                          ),
                          title: AppText(
                            conflict.reciprocal ? '双方互相反制' : '争夺同一目标',
                          ),
                          subtitle: AppText(
                            conflict.actionIds
                                .map((id) => actionById[id]?.intent ?? id)
                                .join(' ↔ '),
                          ),
                        ),
                    ],
                    if (preview.ruleAdjudications.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      AppText(
                        '规则裁定',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      for (final request in preview.ruleAdjudications)
                        if (actionDecisions[request.actionId] ?? true)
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
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    0,
                                    12,
                                    12,
                                  ),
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
                                    selected: {?ruleDecisions[request.id]},
                                    onSelectionChanged: (selection) {
                                      setDialogState(() {
                                        ruleDecisions[request.id] =
                                            selection.firstOrNull;
                                      });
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
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const AppText('返回收集命令'),
                ),
                FilledButton(
                  onPressed: unresolvedRules.isNotEmpty
                      ? null
                      : () => Navigator.pop(
                          dialogContext,
                          StrategicTurnAdjudication(
                            actionDecisions: Map.unmodifiable(actionDecisions),
                            ruleDecisions: Map.unmodifiable({
                              for (final entry in ruleDecisions.entries)
                                if (entry.value != null)
                                  entry.key: entry.value!,
                            }),
                          ),
                        ),
                  child: const AppText('执行裁定并提交'),
                ),
              ],
            );
          },
        ),
      );
      if (adjudication == null) return;
      final result = await coordinator.commitStrategicTurn(
        runId: run.id,
        adjudication: adjudication,
        randomSeed: preview.randomSeed,
      );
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
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: AppText('正在让有资格的 AI 席位分别思考…')),
    );
    final operation = ref
        .read(modelRequestCoordinatorProvider)
        .begin('手动席位行动：${run.title}');
    late final List<AgentTurnResult> results;
    try {
      results =
          await AgentTurnRunner(
            database: ref.read(databaseProvider),
            credentials: ref.read(credentialStoreProvider),
          ).runEligibleSeats(
            projectId: projectId,
            simulationRunId: run.id,
            cancellation: operation.cancellation,
          );
    } finally {
      operation.complete();
    }
    if (!context.mounted) return;
    messenger.hideCurrentSnackBar();
    final succeeded = results.where((result) => result.success).length;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: AppText('AI 行动完成 · $succeeded/${results.length}'),
        content: SizedBox(
          width: 560,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final result in results)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    result.success
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    color: result.success
                        ? Theme.of(context).colorScheme.secondary
                        : Theme.of(context).colorScheme.error,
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
            child: const AppText('查看裁定收件箱'),
          ),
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

class _ScaleSegment extends StatelessWidget {
  const _ScaleSegment({
    required this.scale,
    required this.enabled,
    required this.onChanged,
  });

  final SimulationScale scale;
  final bool enabled;
  final ValueChanged<SimulationScale> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<SimulationScale>(
      segments: const [
        ButtonSegment(
          value: SimulationScale.strategic,
          icon: Icon(Icons.public),
          label: AppText('宏观回合'),
        ),
        ButtonSegment(
          value: SimulationScale.scene,
          icon: Icon(Icons.forum_outlined),
          label: AppText('人物场景'),
        ),
      ],
      selected: {scale},
      onSelectionChanged: enabled ? (value) => onChanged(value.first) : null,
    );
  }
}

class _EventFeed extends StatelessWidget {
  const _EventFeed({required this.events, this.onZoom});

  final AsyncValue<List<WorldEventRecord>> events;
  final ValueChanged<WorldEventRecord>? onZoom;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: events.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.history_toggle_off, size: 48),
                    SizedBox(height: 12),
                    AppText('历史尚未开始'),
                    SizedBox(height: 4),
                    AppText('创建一次推演并提交结果，第一条世界事件会出现在这里。'),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 24),
            itemBuilder: (context, index) {
              final event = items[index];
              final domain = eventFromRecord(event);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(radius: 18, child: AppText('${event.sequence}')),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          domain.type,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        AppText(
                          domain.publicNarrative.isEmpty
                              ? '这是一项未公开事件。'
                              : domain.publicNarrative,
                        ),
                        if (onZoom != null &&
                            domain.type != 'scene.closed') ...[
                          const SizedBox(height: 6),
                          TextButton.icon(
                            onPressed: () => onZoom!(event),
                            icon: const Icon(Icons.zoom_in_map_outlined),
                            label: const AppText('放大到人物场景'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: AppText(error.toString())),
      ),
    );
  }
}

class _AdjudicationInbox extends StatelessWidget {
  const _AdjudicationInbox({
    required this.actions,
    required this.onReject,
    this.onApprove,
    this.batchMode = false,
  });

  final AsyncValue<List<ActionProposalRecord>> actions;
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
                  batchMode ? '秘密命令箱' : '裁定收件箱',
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
                    child: AppText(batchMode ? '等待各方提交命令' : '没有待处理行动'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final action = actionFromRecord(item);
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
                              action.actionType,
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
                            const SizedBox(height: 12),
                            AppText(
                              batchMode
                                  ? '同时结算'
                                  : '队列 ${index + 1} · 主动性 ${action.initiative}',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                TextButton(
                                  onPressed: !batchMode && index > 0
                                      ? null
                                      : () => onReject(item),
                                  child: const AppText('拒绝'),
                                ),
                                const Spacer(),
                                FilledButton.tonal(
                                  onPressed:
                                      onApprove == null ||
                                          (!batchMode && index > 0)
                                      ? null
                                      : () => onApprove!(item),
                                  child: AppText(
                                    batchMode
                                        ? '等待统一结算'
                                        : index == 0
                                        ? '裁定队首'
                                        : '等待前序行动',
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
