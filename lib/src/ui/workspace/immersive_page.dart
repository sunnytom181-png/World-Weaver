import 'dart:async';

import 'package:flutter/material.dart';

import '../../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import '../../simulation/actor_participation_policy.dart';
import '../../simulation/agent_turn_runner.dart';
import '../../simulation/immersive_host_controller.dart';
import '../../simulation/model_request_coordinator.dart';
import '../../simulation/simulation_service.dart';
import '../../state/providers.dart';

typedef _ImmersiveDraftKey = ({
  String projectId,
  String branchId,
  String entityId,
});

final _immersiveDraftProvider =
    StreamProvider.family<WorkspaceDraftRecord?, _ImmersiveDraftKey>((
      ref,
      key,
    ) {
      return ref
          .watch(databaseProvider)
          .watchWorkspaceDraft(
            projectId: key.projectId,
            branchId: key.branchId,
            surface: 'immersive_action',
            contextKey: key.entityId,
          );
    });

final _immersiveHostDraftProvider =
    StreamProvider.family<
      WorkspaceDraftRecord?,
      ({String projectId, String runId})
    >((ref, key) {
      return ref
          .watch(databaseProvider)
          .watchWorkspaceDraft(
            projectId: key.projectId,
            surface: ImmersiveHostController.draftSurface,
            contextKey: key.runId,
          );
    });

enum _ImmersiveSection { action, profile, intelligence, history }

class ImmersivePage extends ConsumerStatefulWidget {
  const ImmersivePage({
    super.key,
    required this.projectId,
    required this.entityId,
    this.onOpenCommunication,
  });

  final String projectId;
  final String entityId;
  final VoidCallback? onOpenCommunication;

  @override
  ConsumerState<ImmersivePage> createState() => _ImmersivePageState();
}

class _ImmersivePageState extends ConsumerState<ImmersivePage> {
  _ImmersiveSection _section = _ImmersiveSection.action;
  String? _lastHostSyncSignature;

  String get projectId => widget.projectId;
  String get entityId => widget.entityId;

  @override
  Widget build(BuildContext context) {
    final project = ref.watch(projectProvider(projectId)).value;
    final actorViewAsync = ref.watch(
      actorViewProvider((projectId: projectId, actorId: entityId)),
    );
    if (project == null || actorViewAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (actorViewAsync.hasError || actorViewAsync.value == null) {
      return const Center(child: AppText('沉浸身份已失效，请返回创作者视角重新选择。'));
    }
    final actorView = actorViewAsync.value!;
    final actor = actorView.actor;
    final entityTypes =
        ref.watch(entityTypesProvider(projectId)).value ??
        const <EntityTypeRecord>[];
    final typeName = entityTypes
        .where((type) => type.id == actor.typeId)
        .firstOrNull
        ?.name;
    final settings = decodeJsonMap(project.settingsJson);
    final preferences = WorldPreferences.fromSettings(settings);
    final hostConfig = ImmersiveHostConfig.fromSettings(settings);
    final eligibleActor = isEligibleSimulationParticipant(
      entity: actor,
      typeName: typeName ?? '',
      gameType: preferences.gameType,
    );
    final visibleRelations = actorView.relations;
    final entityNames = {
      for (final entity in actorView.entities) entity.id: entity.name,
    };
    final publicEvents = actorView.recentEvents
        .where(
          (event) =>
              event.publicNarrative.trim().isNotEmpty ||
              event.actorId == entityId ||
              event.perceptionDeltas.containsKey(entityId),
        )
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
    final baseCanAct =
        eligibleActor &&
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
    final canAct =
        baseCanAct &&
        (!hostConfig.enabled || ownPending.length < hostConfig.actionsPerSeat);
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
    final draftRecord = ref
        .watch(
          _immersiveDraftProvider((
            projectId: projectId,
            branchId: project.currentBranchId,
            entityId: entityId,
          )),
        )
        .value;
    final draft = _ImmersiveActionDraft.fromRecord(draftRecord);
    final suggestionScope = _suggestionScope(
      project.currentBranchId,
      activeRun?.id,
    );
    final activeOperations =
        ref.watch(activeModelOperationsProvider).value ?? const [];
    final suggestionOperation = activeOperations
        .where((operation) => operation.scopeKey == suggestionScope)
        .firstOrNull;
    final hostDraft = activeRun == null
        ? null
        : ref
              .watch(
                _immersiveHostDraftProvider((
                  projectId: projectId,
                  runId: activeRun.id,
                )),
              )
              .value;
    final hostOperation = activeRun == null
        ? null
        : activeOperations
              .where(
                (operation) =>
                    operation.scopeKey ==
                    ref
                        .read(immersiveHostControllerProvider)
                        .scopeKey(projectId, activeRun.id),
              )
              .firstOrNull;
    final profiles =
        ref.watch(providerProfilesProvider).value ??
        const <ProviderProfileRecord>[];
    final hostProfile = profiles
        .where((profile) => profile.id == hostConfig.providerProfileId)
        .firstOrNull;
    if (activeRun != null && hostConfig.enabled) {
      final signature = [
        activeRun.id,
        for (final action in pending) action.id,
      ].join(':');
      _scheduleHostSync(activeRun.id, signature);
    }

    final sectionBody = _buildSection(
      context: context,
      project: project,
      actor: actor,
      activeRun: activeRun,
      canAct: canAct,
      canSuggest: canSuggest,
      ownPending: ownPending,
      latestHandoff: latestHandoff,
      draftRecord: draftRecord,
      draft: draft,
      suggestionOperation: suggestionOperation,
      hostConfig: hostConfig,
      hostDraft: hostDraft,
      hostOperation: hostOperation,
      hostModelLabel: hostProfile == null
          ? null
          : '${hostProfile.name} · ${hostProfile.defaultModel}',
      visibleRelations: visibleRelations,
      entityNames: entityNames,
      knowledge: actorView.knowledge,
      publicEvents: publicEvents,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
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
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 3),
                        AppText(
                          actor.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Chip(
                    avatar: Icon(Icons.visibility_off_outlined, size: 18),
                    label: AppText('仅显示该身份可知信息'),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            if (!wide)
              SizedBox(
                height: 58,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final section in _ImmersiveSection.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          selected: _section == section,
                          label: AppText(_sectionLabel(section)),
                          avatar: Icon(_sectionIcon(section), size: 18),
                          onSelected: (_) => setState(() => _section = section),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (wide) ...[
                    SizedBox(
                      width: 216,
                      child: _ImmersiveSubmenu(
                        selected: _section,
                        onSelected: (section) =>
                            setState(() => _section = section),
                      ),
                    ),
                    VerticalDivider(
                      width: 1,
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ],
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: sectionBody,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _suggestionScope(String branchId, String? runId) =>
      'immersive-suggestion:$projectId:$branchId:$entityId:${runId ?? 'none'}';

  void _scheduleHostSync(String runId, String signature) {
    if (_lastHostSyncSignature == signature) return;
    _lastHostSyncSignature = signature;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ref
            .read(immersiveHostControllerProvider)
            .sync(
              projectId: projectId,
              humanActorId: entityId,
              simulationRunId: runId,
            ),
      );
    });
  }

  Widget _buildSection({
    required BuildContext context,
    required ProjectRecord project,
    required WorldEntity actor,
    required SimulationRun? activeRun,
    required bool canAct,
    required bool canSuggest,
    required List<ActionProposal> ownPending,
    required MemorySummary? latestHandoff,
    required WorkspaceDraftRecord? draftRecord,
    required _ImmersiveActionDraft? draft,
    required ModelOperation? suggestionOperation,
    required ImmersiveHostConfig hostConfig,
    required WorkspaceDraftRecord? hostDraft,
    required ModelOperation? hostOperation,
    required String? hostModelLabel,
    required List<RelationEdge> visibleRelations,
    required Map<String, String> entityNames,
    required List<KnowledgeFact> knowledge,
    required List<SimulationEvent> publicEvents,
  }) {
    switch (_section) {
      case _ImmersiveSection.action:
        return _ActionDesk(
          actor: actor,
          run: activeRun,
          canAct: canAct,
          canSuggest: canSuggest,
          pending: ownPending,
          draftRecord: draftRecord,
          draft: draft,
          operation: suggestionOperation,
          hostConfig: hostConfig,
          hostDraft: hostDraft,
          hostOperation: hostOperation,
          hostModelLabel: hostModelLabel,
          onRetryHost: activeRun == null
              ? null
              : () => ref
                    .read(immersiveHostControllerProvider)
                    .sync(
                      projectId: projectId,
                      humanActorId: entityId,
                      simulationRunId: activeRun.id,
                      force: true,
                    ),
          onSuggest: activeRun == null
              ? null
              : () => _askAiForSuggestion(
                  context,
                  ref,
                  project,
                  actor,
                  activeRun,
                ),
          onCancelSuggestion: suggestionOperation == null
              ? null
              : () => ref
                    .read(modelRequestCoordinatorProvider)
                    .cancel(suggestionOperation.id),
          onReviewDraft: activeRun == null || draft == null
              ? null
              : () => _submitAction(
                  context,
                  ref,
                  project,
                  actor,
                  activeRun,
                  visibleRelations,
                  entityNames,
                  draft: draft,
                ),
          onDiscardDraft: () => _deleteActionDraft(project.currentBranchId),
          onManualAction: activeRun == null
              ? null
              : () => _submitAction(
                  context,
                  ref,
                  project,
                  actor,
                  activeRun,
                  visibleRelations,
                  entityNames,
                ),
          onOpenCommunication: widget.onOpenCommunication,
        );
      case _ImmersiveSection.profile:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionIntro(
              title: '身份与目标',
              body: '查看自己的完整设定、正式状态和当前目标。',
              icon: Icons.badge_outlined,
            ),
            _WideCard(
              title: '身份背景',
              icon: Icons.account_box_outlined,
              child: SelectableText(actor.summary),
            ),
            const SizedBox(height: 14),
            _WideCard(
              title: '当前正式状态',
              icon: Icons.fact_check_outlined,
              child: actor.values.isEmpty
                  ? const AppText('暂无结构化状态。')
                  : _KeyValueList(values: actor.values),
            ),
            const SizedBox(height: 14),
            _WideCard(
              title: '当前目标',
              icon: Icons.flag_outlined,
              child: actor.seat.goals.isEmpty
                  ? const AppText('暂无明确目标。')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final goal in actor.seat.goals)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: AppText('• $goal'),
                          ),
                      ],
                    ),
            ),
          ],
        );
      case _ImmersiveSection.intelligence:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionIntro(
              title: '情报与关系',
              body: '这里只呈现当前身份已经获知的事实与可见关系。',
              icon: Icons.radar_outlined,
            ),
            _WideCard(
              title: '你所知道的事实',
              icon: Icons.psychology_alt_outlined,
              child: knowledge.isEmpty
                  ? const AppText('暂无独立知识记录。')
                  : Column(
                      children: [
                        for (final fact in knowledge)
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
          ],
        );
      case _ImmersiveSection.history:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionIntro(
              title: '简报与历史',
              body: '交接内容和公开剧情集中放在这里，不再占据行动台。',
              icon: Icons.history_edu_outlined,
            ),
            _WideCard(
              title: '接管简报与原计划',
              icon: Icons.assignment_ind_outlined,
              child: latestHandoff == null
                  ? const AppText('暂无独立交接摘要；请以当前正式状态和已知事实继续。')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          latestHandoff.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        SelectableText(latestHandoff.content),
                      ],
                    ),
            ),
            const SizedBox(height: 14),
            _WideCard(
              title: '公开历史',
              icon: Icons.public_outlined,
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
  }

  Future<void> _submitAction(
    BuildContext context,
    WidgetRef ref,
    ProjectRecord project,
    WorldEntity actor,
    SimulationRun run,
    List<RelationEdge> visibleRelations,
    Map<String, String> entityNames, {
    _ImmersiveActionDraft? draft,
  }) async {
    final actionType = TextEditingController(
      text:
          draft?.actionType ??
          (run.scale == SimulationScale.scene ? '角色行动' : '宏观命令'),
    );
    final intent = TextEditingController(text: draft?.intent);
    var visibility = draft?.visibility ?? VisibilityLevel.private;
    final candidateTargets = visibleRelations
        .expand((relation) => [relation.sourceId, relation.targetId])
        .where((id) => id != actor.id && entityNames.containsKey(id))
        .toSet();
    final targets = <String>{
      ...?draft?.targetIds.where(candidateTargets.contains),
    };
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
        arguments: draft?.arguments ?? const [],
        targetIds: targets.toList(growable: false),
        requestedResources: draft?.requestedResources ?? const {},
        initiative: draft?.initiative,
        visibility: visibility,
      );
      if (draft != null) {
        await _deleteActionDraft(project.currentBranchId);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: AppText('行动已提交。下一步可以等待裁定或前往通讯。')),
        );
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
    WorldEntity actor,
    SimulationRun run,
  ) async {
    final record = await ref.read(databaseProvider).findEntity(actor.id);
    if (record == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: AppText('当前身份已不存在。')));
      }
      return;
    }
    final scopeKey = _suggestionScope(project.currentBranchId, run.id);
    final coordinator = ref.read(modelRequestCoordinatorProvider);
    if (coordinator.operationForScope(scopeKey) != null) return;
    await ref
        .read(databaseProvider)
        .saveWorkspaceDraft(
          projectId: projectId,
          branchId: project.currentBranchId,
          surface: 'immersive_action',
          contextKey: entityId,
          payload: {
            'runId': run.id,
            'startedAt': DateTime.now().toUtc().toIso8601String(),
          },
          status: 'generating',
        );
    final operation = coordinator.begin(
      '沉浸席位 AI 建议：${actor.name}',
      scopeKey: scopeKey,
    );
    operation.updateProgress(
      const ModelOperationProgress(
        completed: 0,
        total: 3,
        activeLabels: ['整理身份资料'],
        detail: '正在汇总已知事实、目标和可见关系',
      ),
    );
    try {
      operation.updateProgress(
        const ModelOperationProgress(
          completed: 1,
          total: 3,
          activeLabels: ['模型正在规划行动'],
          detail: '模型只能使用当前身份可知的信息',
        ),
      );
      final result =
          await AgentTurnRunner(
            database: ref.read(databaseProvider),
            credentials: ref.read(credentialStoreProvider),
          ).runSeat(
            project: project,
            record: record,
            simulationRunId: run.id,
            cancellation: operation.cancellation,
            persistActions: false,
          );
      if (!result.success || result.proposals.isEmpty) {
        await ref
            .read(databaseProvider)
            .saveWorkspaceDraft(
              projectId: projectId,
              branchId: project.currentBranchId,
              surface: 'immersive_action',
              contextKey: entityId,
              payload: {'runId': run.id, 'error': result.message},
              status: result.cancelled ? 'cancelled' : 'failed',
            );
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: AppText(result.message)));
        }
        return;
      }
      operation.updateProgress(
        const ModelOperationProgress(
          completed: 2,
          total: 3,
          activeLabels: ['保存建议草稿'],
          detail: '生成完成，正在准备审阅内容',
        ),
      );
      final proposal = result.proposals.first;
      await ref
          .read(databaseProvider)
          .saveWorkspaceDraft(
            projectId: projectId,
            branchId: project.currentBranchId,
            surface: 'immersive_action',
            contextKey: entityId,
            payload: _ImmersiveActionDraft.fromProposal(proposal).toJson(),
            status: 'ready',
          );
      operation.updateProgress(
        const ModelOperationProgress(
          completed: 3,
          total: 3,
          detail: '建议已经生成，等待玩家审阅',
        ),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: AppText('AI 建议已生成，请审阅后再提交。')));
      }
    } on Object catch (error) {
      await ref
          .read(databaseProvider)
          .saveWorkspaceDraft(
            projectId: projectId,
            branchId: project.currentBranchId,
            surface: 'immersive_action',
            contextKey: entityId,
            payload: {'runId': run.id, 'error': error.toString()},
            status: 'failed',
          );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(error.toString())));
      }
    } finally {
      operation.complete();
    }
  }

  Future<void> _deleteActionDraft(String branchId) {
    return ref
        .read(databaseProvider)
        .deleteWorkspaceDraft(
          projectId: projectId,
          branchId: branchId,
          surface: 'immersive_action',
          contextKey: entityId,
        );
  }
}

String _sectionLabel(_ImmersiveSection section) => switch (section) {
  _ImmersiveSection.action => '行动台',
  _ImmersiveSection.profile => '身份与目标',
  _ImmersiveSection.intelligence => '情报与关系',
  _ImmersiveSection.history => '简报与历史',
};

IconData _sectionIcon(_ImmersiveSection section) => switch (section) {
  _ImmersiveSection.action => Icons.campaign_outlined,
  _ImmersiveSection.profile => Icons.badge_outlined,
  _ImmersiveSection.intelligence => Icons.radar_outlined,
  _ImmersiveSection.history => Icons.history_edu_outlined,
};

class _ImmersiveSubmenu extends StatelessWidget {
  const _ImmersiveSubmenu({required this.selected, required this.onSelected});

  final _ImmersiveSection selected;
  final ValueChanged<_ImmersiveSection> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: AppText(
            '接管工作台',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        for (final section in _ImmersiveSection.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: ListTile(
              selected: selected == section,
              selectedTileColor: Theme.of(
                context,
              ).colorScheme.secondaryContainer.withValues(alpha: 0.55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: Icon(_sectionIcon(section)),
              title: AppText(_sectionLabel(section)),
              onTap: () => onSelected(section),
            ),
          ),
      ],
    );
  }
}

class _SectionIntro extends StatelessWidget {
  const _SectionIntro({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 3),
                AppText(body, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionDesk extends StatelessWidget {
  const _ActionDesk({
    required this.actor,
    required this.run,
    required this.canAct,
    required this.canSuggest,
    required this.pending,
    required this.draftRecord,
    required this.draft,
    required this.operation,
    required this.hostConfig,
    required this.hostDraft,
    required this.hostOperation,
    required this.hostModelLabel,
    required this.onRetryHost,
    required this.onSuggest,
    required this.onCancelSuggestion,
    required this.onReviewDraft,
    required this.onDiscardDraft,
    required this.onManualAction,
    required this.onOpenCommunication,
  });

  final WorldEntity actor;
  final SimulationRun? run;
  final bool canAct;
  final bool canSuggest;
  final List<ActionProposal> pending;
  final WorkspaceDraftRecord? draftRecord;
  final _ImmersiveActionDraft? draft;
  final ModelOperation? operation;
  final ImmersiveHostConfig hostConfig;
  final WorkspaceDraftRecord? hostDraft;
  final ModelOperation? hostOperation;
  final String? hostModelLabel;
  final VoidCallback? onRetryHost;
  final VoidCallback? onSuggest;
  final VoidCallback? onCancelSuggestion;
  final VoidCallback? onReviewDraft;
  final VoidCallback onDiscardDraft;
  final VoidCallback? onManualAction;
  final VoidCallback? onOpenCommunication;

  @override
  Widget build(BuildContext context) {
    final ready = draftRecord?.status == 'ready' && draft != null;
    final interrupted =
        operation == null &&
        {'generating', 'failed', 'cancelled'}.contains(draftRecord?.status);
    final error = draftRecord == null
        ? null
        : decodeJsonMap(draftRecord!.payloadJson)['error'] as String?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionIntro(
          title: '本轮行动台',
          body: '先生成或填写行动，审阅无误后再送交主持裁定。',
          icon: Icons.campaign_outlined,
        ),
        if (hostConfig.enabled) ...[
          _ImmersiveHostStatusCard(
            config: hostConfig,
            draft: hostDraft,
            operation: hostOperation,
            modelLabel: hostModelLabel,
            onRetry: onRetryHost,
          ),
          const SizedBox(height: 14),
        ],
        if (operation != null) ...[
          _SuggestionProgress(
            operation: operation!,
            onCancel: onCancelSuggestion,
          ),
          const SizedBox(height: 14),
        ],
        _WideCard(
          title: '当前回合',
          icon: Icons.schedule_outlined,
          child: run == null
              ? const AppText('当前没有进行中的推演，暂时不能提交行动。')
              : Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            run!.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          AppText(
                            '${run!.scale == SimulationScale.scene ? '场景' : '宏观'}'
                            ' · ${run!.currentStep}/${run!.stepLimit}'
                            ' · ${pending.length}'
                            '${hostConfig.enabled ? '/${hostConfig.actionsPerSeat}' : ''}'
                            ' 项行动已提交',
                          ),
                        ],
                      ),
                    ),
                    Chip(
                      avatar: Icon(
                        canAct
                            ? Icons.check_circle_outline
                            : Icons.pause_circle,
                        size: 18,
                      ),
                      label: AppText(canAct ? '可以行动' : '暂不可行动'),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        if (ready)
          _WideCard(
            title: 'AI 行动建议 · 等待审阅',
            icon: Icons.auto_awesome_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  draft!.actionType,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                AppText(
                  draft!.intent,
                  maxLines: 8,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: onReviewDraft,
                      icon: const Icon(Icons.rate_review_outlined),
                      label: const AppText('审阅、修改并提交'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onSuggest,
                      icon: const Icon(Icons.refresh),
                      label: const AppText('重新生成'),
                    ),
                    TextButton.icon(
                      onPressed: onDiscardDraft,
                      icon: const Icon(Icons.delete_outline),
                      label: const AppText('放弃草稿'),
                    ),
                  ],
                ),
              ],
            ),
          )
        else if (interrupted)
          _WideCard(
            title: '上次建议没有完成',
            icon: Icons.error_outline,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(error ?? '生成已中断，没有把任何内容提交到正式行动队列。'),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: onSuggest,
                  icon: const Icon(Icons.refresh),
                  label: const AppText('重新生成建议'),
                ),
              ],
            ),
          )
        else if (operation == null)
          _WideCard(
            title: '准备行动',
            icon: Icons.edit_note_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText('AI 生成的内容只会保存为草稿，不会替你直接提交。'),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: canSuggest ? onSuggest : null,
                      icon: const Icon(Icons.smart_toy_outlined),
                      label: const AppText('让 AI 建议'),
                    ),
                    FilledButton.icon(
                      onPressed: canAct ? onManualAction : null,
                      icon: const Icon(Icons.edit_outlined),
                      label: const AppText('自己填写行动'),
                    ),
                  ],
                ),
                if (canAct && !canSuggest) ...[
                  const SizedBox(height: 10),
                  const AppText('当前身份还没有配置模型，可以先自己填写行动。'),
                ],
              ],
            ),
          ),
        if (pending.isNotEmpty) ...[
          const SizedBox(height: 14),
          _WideCard(
            title: '已提交 · 等待主持裁定',
            icon: Icons.hourglass_top_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final action in pending)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: AppText(action.actionType),
                    subtitle: AppText(
                      action.intent,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SelectableText(action.intent),
                      ),
                    ],
                  ),
                const SizedBox(height: 10),
                AppText(
                  hostConfig.enabled &&
                          pending.length >= hostConfig.actionsPerSeat
                      ? '你的行动已经交齐。AI 主持会在所有参演者提交后自动裁定并推进回合。'
                      : '你的行动已经进入裁定队列。现在可以去通讯等待其他人回应，'
                            '也可以继续补充一项行动。',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: onOpenCommunication,
                      icon: const Icon(Icons.forum_outlined),
                      label: const AppText('下一步：前往通讯'),
                    ),
                    OutlinedButton.icon(
                      onPressed: canAct ? onManualAction : null,
                      icon: const Icon(Icons.add),
                      label: AppText(
                        hostConfig.enabled &&
                                pending.length >= hostConfig.actionsPerSeat
                            ? '本轮行动已交齐'
                            : '继续补充行动',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ImmersiveHostStatusCard extends StatelessWidget {
  const _ImmersiveHostStatusCard({
    required this.config,
    required this.draft,
    required this.operation,
    required this.modelLabel,
    required this.onRetry,
  });

  final ImmersiveHostConfig config;
  final WorkspaceDraftRecord? draft;
  final ModelOperation? operation;
  final String? modelLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final payload = draft == null
        ? const <String, Object?>{}
        : decodeJsonMap(draft!.payloadJson);
    final participants = <Map<String, Object?>>[];
    final rawParticipants = payload['participants'];
    if (rawParticipants is List<Object?>) {
      for (final item in rawParticipants) {
        if (item is Map<Object?, Object?>) {
          participants.add(
            item.map((key, value) => MapEntry(key.toString(), value)),
          );
        }
      }
    }
    final status =
        draft?.status ?? (operation == null ? 'starting' : 'generating');
    final detail =
        payload['detail'] as String? ??
        operation?.progress?.detail ??
        'AI 主持正在接管回合流程';
    final progress = operation?.progress;
    final error = status == 'error';
    return Material(
      color: error
          ? Theme.of(context).colorScheme.errorContainer
          : Theme.of(
              context,
            ).colorScheme.secondaryContainer.withValues(alpha: 0.56),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.smart_toy_outlined)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        'AI 主持已接管',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        modelLabel ?? '所选主持模型暂时不可用',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Chip(label: AppText(_hostStatusLabel(status))),
              ],
            ),
            const SizedBox(height: 12),
            AppText(
              '本轮每名参演者可提交 ${config.actionsPerSeat} 项行动。'
              '所有人交齐后，AI 主持会自动生成判词并结算。',
            ),
            const SizedBox(height: 8),
            AppText(
              detail,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (progress != null) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(value: progress.fraction),
              const SizedBox(height: 5),
              AppText(
                '${progress.completed}/${progress.total}'
                '${progress.activeLabels.isEmpty ? '' : ' · ${progress.activeLabels.join('、')}'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (participants.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final participant in participants)
                    Chip(
                      avatar: Icon(
                        ((participant['submitted'] as num?)?.toInt() ?? 0) >=
                                ((participant['required'] as num?)?.toInt() ??
                                    config.actionsPerSeat)
                            ? Icons.check_circle_outline
                            : Icons.hourglass_bottom,
                        size: 17,
                      ),
                      label: AppText(
                        '${participant['name'] ?? '未知参演者'} '
                        '${(participant['submitted'] as num?)?.toInt() ?? 0}/'
                        '${(participant['required'] as num?)?.toInt() ?? config.actionsPerSeat}',
                      ),
                    ),
                ],
              ),
            ],
            if (error) ...[
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const AppText('重试 AI 主持'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _hostStatusLabel(String status) => switch (status) {
  'collecting' => '收集行动',
  'generating' => '其他参演者行动中',
  'adjudicating' => '正在裁定',
  'completed' => '本轮已结算',
  'paused' => '已暂停',
  'error' => '需要处理',
  _ => '正在启动',
};

class _SuggestionProgress extends StatelessWidget {
  const _SuggestionProgress({required this.operation, required this.onCancel});

  final ModelOperation operation;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final progress = operation.progress;
    final detail =
        progress?.detail ?? progress?.activeLabels.firstOrNull ?? '正在准备模型请求';
    return Material(
      color: Theme.of(
        context,
      ).colorScheme.secondaryContainer.withValues(alpha: 0.68),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 28,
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
                        ? 'AI 建议正在启动'
                        : 'AI 建议进度 · ${progress.completed}/${progress.total}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: progress?.fraction),
                  const SizedBox(height: 6),
                  AppText(detail, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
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

class _ImmersiveActionDraft {
  const _ImmersiveActionDraft({
    required this.runId,
    required this.actionType,
    required this.intent,
    required this.arguments,
    required this.targetIds,
    required this.requestedResources,
    required this.initiative,
    required this.visibility,
  });

  final String? runId;
  final String actionType;
  final String intent;
  final List<String> arguments;
  final List<String> targetIds;
  final Map<String, num> requestedResources;
  final int initiative;
  final VisibilityLevel visibility;

  factory _ImmersiveActionDraft.fromProposal(ActionProposal proposal) {
    return _ImmersiveActionDraft(
      runId: proposal.simulationRunId,
      actionType: proposal.actionType,
      intent: proposal.intent,
      arguments: proposal.arguments,
      targetIds: proposal.targetIds,
      requestedResources: proposal.requestedResources,
      initiative: proposal.initiative,
      visibility: proposal.visibility,
    );
  }

  static _ImmersiveActionDraft? fromRecord(WorkspaceDraftRecord? record) {
    if (record == null || record.status != 'ready') return null;
    final json = decodeJsonMap(record.payloadJson);
    final actionType = json['actionType'] as String? ?? '';
    final intent = json['intent'] as String? ?? '';
    if (actionType.trim().isEmpty || intent.trim().isEmpty) return null;
    final resources = <String, num>{};
    final rawResources = json['requestedResources'];
    if (rawResources is Map<Object?, Object?>) {
      for (final entry in rawResources.entries) {
        final value = entry.value;
        if (value is num) resources[entry.key.toString()] = value;
      }
    }
    final visibilityName = json['visibility'] as String?;
    final visibility = VisibilityLevel.values.firstWhere(
      (value) => value.name == visibilityName,
      orElse: () => VisibilityLevel.private,
    );
    return _ImmersiveActionDraft(
      runId: json['runId'] as String?,
      actionType: actionType,
      intent: intent,
      arguments: (json['arguments'] as List<Object?>? ?? const [])
          .map((value) => value.toString())
          .toList(growable: false),
      targetIds: (json['targetIds'] as List<Object?>? ?? const [])
          .map((value) => value.toString())
          .toList(growable: false),
      requestedResources: resources,
      initiative: (json['initiative'] as num?)?.toInt() ?? 0,
      visibility: visibility,
    );
  }

  Map<String, Object?> toJson() => {
    if (runId != null) 'runId': runId,
    'actionType': actionType,
    'intent': intent,
    'arguments': arguments,
    'targetIds': targetIds,
    'requestedResources': requestedResources,
    'initiative': initiative,
    'visibility': visibility.name,
    'generatedAt': DateTime.now().toUtc().toIso8601String(),
  };
}

class _KeyValueList extends StatelessWidget {
  const _KeyValueList({required this.values});

  final Map<String, Object?> values;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final entry in values.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 180,
                  child: AppText(
                    entry.key,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: AppText(entry.value.toString())),
              ],
            ),
          ),
      ],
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
