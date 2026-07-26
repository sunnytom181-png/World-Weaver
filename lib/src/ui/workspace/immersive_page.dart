import 'package:flutter/material.dart';

import '../../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import '../../simulation/agent_turn_runner.dart';
import '../../simulation/simulation_service.dart';
import '../../state/providers.dart';

class ImmersivePage extends ConsumerWidget {
  const ImmersivePage({
    super.key,
    required this.projectId,
    required this.entityId,
  });

  final String projectId;
  final String entityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId)).value;
    final entityRecords =
        ref.watch(entitiesProvider(projectId)).value ?? const [];
    final record = entityRecords
        .where((candidate) => candidate.id == entityId)
        .firstOrNull;
    if (project == null || record == null) {
      return const Center(child: AppText('沉浸身份已失效，请返回创作者视角重新选择。'));
    }
    final actor = entityFromRecord(record);
    final knowledge = ref.watch(
      entityKnowledgeProvider((projectId: projectId, observerId: entityId)),
    );
    final relationRecords =
        ref.watch(relationsProvider(projectId)).value ?? const [];
    final visibleRelations = relationRecords
        .map(relationFromRecord)
        .where(
          (relation) =>
              relation.visibility == VisibilityLevel.public ||
              relation.sourceId == entityId ||
              relation.targetId == entityId,
        )
        .toList(growable: false);
    final entityNames = {
      for (final entity in entityRecords) entity.id: entity.name,
    };
    final events =
        ref.watch(branchEventsProvider(project.currentBranchId)).value ??
        const [];
    final publicEvents = events
        .map(eventFromRecord)
        .where((event) => event.publicNarrative.trim().isNotEmpty)
        .toList(growable: false)
        .reversed
        .take(30)
        .toList(growable: false);
    final runs = ref.watch(simulationRunsProvider(projectId)).value ?? const [];
    final activeRunRecord = runs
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
    final canAct =
        activeRun != null &&
        activeRun.status != SimulationRunStatus.paused &&
        (activeRun.participantIds.isEmpty ||
            activeRun.participantIds.contains(entityId));
    final pending =
        ref.watch(pendingActionsProvider(projectId)).value ?? const [];
    final ownPending = pending
        .where((action) => action.actorId == entityId)
        .map(actionFromRecord)
        .toList(growable: false);
    final handoffRecords =
        ref.watch(memorySummariesProvider(projectId)).value ?? const [];
    final latestHandoffRecord = handoffRecords
        .where(
          (summary) =>
              summary.kind == MemorySummaryKind.handoff.name &&
              summary.observerId == entityId,
        )
        .firstOrNull;
    final latestHandoff = latestHandoffRecord == null
        ? null
        : memorySummaryFromRecord(latestHandoffRecord);
    final canSuggest =
        canAct &&
        actor.seat.providerProfileId != null &&
        actor.seat.model?.isNotEmpty == true;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 28,
              child: AppText(
                actor.name.characters.isEmpty
                    ? '?'
                    : actor.name.characters.first,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    actor.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  AppText(actor.summary),
                  const SizedBox(height: 8),
                  const Chip(
                    avatar: Icon(Icons.theater_comedy_outlined, size: 18),
                    label: AppText('沉浸身份 · 仅显示该身份可知信息'),
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: canSuggest
                      ? () => _askAiForSuggestion(
                          context,
                          ref,
                          project,
                          record,
                          activeRun,
                        )
                      : null,
                  icon: const Icon(Icons.smart_toy_outlined),
                  label: const AppText('让 AI 建议'),
                ),
                FilledButton.icon(
                  onPressed: canAct
                      ? () => _submitAction(
                          context,
                          ref,
                          project,
                          actor,
                          activeRun,
                          visibleRelations,
                          entityNames,
                        )
                      : null,
                  icon: const Icon(Icons.send_outlined),
                  label: const AppText('提交行动'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        _WideCard(
          title: '接管简报与原计划',
          icon: Icons.assignment_ind_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (latestHandoff == null)
                const AppText('暂无独立交接摘要；请以当前正式状态和已知事实继续。')
              else ...[
                AppText(
                  latestHandoff.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                SelectableText(latestHandoff.content),
              ],
              if (ownPending.isNotEmpty) ...[
                const Divider(height: 28),
                AppText(
                  'AI 或先前控制者留下的待裁定计划',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final action in ownPending)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.pending_actions_outlined),
                    title: AppText(action.intent),
                    subtitle: AppText(
                      '${action.actionType} · ${action.visibility.name}',
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _InfoCard(
              title: '当前正式状态',
              icon: Icons.badge_outlined,
              child: actor.values.isEmpty
                  ? const AppText('暂无结构化状态。')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final entry in actor.values.entries)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: AppText('${entry.key}：${entry.value}'),
                          ),
                      ],
                    ),
            ),
            _InfoCard(
              title: '当前目标',
              icon: Icons.flag_outlined,
              child: actor.seat.goals.isEmpty
                  ? const AppText('暂无明确目标。')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final goal in actor.seat.goals)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: AppText('• $goal'),
                          ),
                      ],
                    ),
            ),
            _InfoCard(
              title: '正在进行',
              icon: Icons.play_circle_outline,
              child: activeRun == null
                  ? const AppText('当前没有进行中的推演。')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(activeRun.title),
                        AppText(
                          '${activeRun.scale == SimulationScale.scene ? '场景' : '宏观'}'
                          ' · ${activeRun.currentStep}/${activeRun.stepLimit}',
                        ),
                        if (ownPending.isNotEmpty)
                          AppText('你的待裁定行动：${ownPending.length}'),
                      ],
                    ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _WideCard(
          title: '你所知道的事实',
          icon: Icons.psychology_alt_outlined,
          child: knowledge.when(
            data: (facts) => facts.isEmpty
                ? const AppText('暂无独立知识记录。')
                : Column(
                    children: [
                      for (final fact in facts)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.lightbulb_outline),
                          title: AppText(fact.content),
                          subtitle: AppText(
                            '可信度 ${(fact.confidence * 100).round()}%',
                          ),
                        ),
                    ],
                  ),
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => AppText(error.toString()),
          ),
        ),
        const SizedBox(height: 14),
        _WideCard(
          title: '可见关系',
          icon: Icons.hub_outlined,
          child: visibleRelations.isEmpty
              ? const AppText('没有可见关系。')
              : Column(
                  children: [
                    for (final relation in visibleRelations)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: AppText(
                          '${entityNames[relation.sourceId] ?? '未知实体'}'
                          ' — ${relation.type} → '
                          '${entityNames[relation.targetId] ?? '未知实体'}',
                        ),
                        subtitle: relation.values.isEmpty
                            ? null
                            : AppText(relation.values.toString()),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        _WideCard(
          title: '公开历史',
          icon: Icons.history_outlined,
          child: publicEvents.isEmpty
              ? const AppText('暂无公开事件。')
              : Column(
                  children: [
                    for (final event in publicEvents)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.public, size: 20),
                        title: AppText(event.publicNarrative),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _submitAction(
    BuildContext context,
    WidgetRef ref,
    ProjectRecord project,
    WorldEntity actor,
    SimulationRun run,
    List<RelationEdge> visibleRelations,
    Map<String, String> entityNames,
  ) async {
    final actionType = TextEditingController(
      text: run.scale == SimulationScale.scene ? '角色行动' : '宏观命令',
    );
    final intent = TextEditingController();
    var visibility = VisibilityLevel.private;
    final candidateTargets = visibleRelations
        .expand((relation) => [relation.sourceId, relation.targetId])
        .where((id) => id != actor.id && entityNames.containsKey(id))
        .toSet();
    final targets = <String>{};
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: AppText('以 ${actor.name} 的身份行动'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: appText(context, '行动意图'),
                      hintText: appText(context, '描述想做什么，不要直接宣布已经成功。'),
                    ),
                  ),
                  if (candidateTargets.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: 8,
                        children: [
                          for (final id in candidateTargets)
                            FilterChip(
                              label: AppText(entityNames[id]!),
                              selected: targets.contains(id),
                              onSelected: (selected) {
                                setDialogState(() {
                                  selected
                                      ? targets.add(id)
                                      : targets.remove(id);
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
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
                        child: AppText('相关方可知'),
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
              onPressed: () =>
                  Navigator.pop(dialogContext, intent.text.trim().isNotEmpty),
              child: const AppText('送交裁定'),
            ),
          ],
        ),
      ),
    );
    final type = actionType.text.trim();
    final actionIntent = intent.text.trim();
    actionType.dispose();
    intent.dispose();
    if (accepted != true || type.isEmpty || actionIntent.isEmpty) return;
    try {
      await SimulationService(ref.read(databaseProvider)).submitAction(
        projectId: projectId,
        branchId: project.currentBranchId,
        simulationRunId: run.id,
        actorId: actor.id,
        actionType: type,
        intent: actionIntent,
        targetIds: targets.toList(growable: false),
        visibility: visibility,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: AppText('行动已送交正式裁定队列。')));
      }
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(error.toString())));
      }
    }
  }

  Future<void> _askAiForSuggestion(
    BuildContext context,
    WidgetRef ref,
    ProjectRecord project,
    WorldEntityRecord record,
    SimulationRun run,
  ) async {
    final operation = ref
        .read(modelRequestCoordinatorProvider)
        .begin('沉浸席位 AI 建议：${record.name}');
    try {
      final result =
          await AgentTurnRunner(
            database: ref.read(databaseProvider),
            credentials: ref.read(credentialStoreProvider),
          ).runSeat(
            project: project,
            record: record,
            simulationRunId: run.id,
            cancellation: operation.cancellation,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(result.message)));
      }
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(error.toString())));
      }
    } finally {
      operation.complete();
    }
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: _WideCard(title: title, icon: icon, child: child),
    );
  }
}

class _WideCard extends StatelessWidget {
  const _WideCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                AppText(title, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
