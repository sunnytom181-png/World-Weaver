import 'package:flutter/material.dart';

import '../../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/branch_comparison_service.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import '../../state/providers.dart';

enum _StoryTimelineFilter { all, turns, diplomacy, world }

class TimelinePage extends ConsumerStatefulWidget {
  const TimelinePage({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<TimelinePage> createState() => _TimelinePageState();
}

class _TimelinePageState extends ConsumerState<TimelinePage> {
  _StoryTimelineFilter _filter = _StoryTimelineFilter.all;

  @override
  Widget build(BuildContext context) {
    final project = ref.watch(projectProvider(widget.projectId)).value;
    final branches = ref.watch(branchesProvider(widget.projectId));
    if (project == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final events = ref.watch(branchEventsProvider(project.currentBranchId));
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      '剧情时间线',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    const AppText('只呈现已经进入世界的剧情、公开裁决与重要进展。'),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: events.value == null
                    ? null
                    : () => _showSystemHistory(
                        context,
                        project,
                        branches.value ?? const [],
                        events.value!,
                      ),
                icon: const Icon(Icons.history),
                label: const AppText('系统记录'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<_StoryTimelineFilter>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: _StoryTimelineFilter.all,
                  label: AppText('全部剧情'),
                  icon: Icon(Icons.auto_stories_outlined),
                ),
                ButtonSegment(
                  value: _StoryTimelineFilter.turns,
                  label: AppText('回合与裁决'),
                  icon: Icon(Icons.gavel_outlined),
                ),
                ButtonSegment(
                  value: _StoryTimelineFilter.diplomacy,
                  label: AppText('外交与关系'),
                  icon: Icon(Icons.handshake_outlined),
                ),
                ButtonSegment(
                  value: _StoryTimelineFilter.world,
                  label: AppText('世界事件'),
                  icon: Icon(Icons.public_outlined),
                ),
              ],
              selected: {_filter},
              onSelectionChanged: (selection) {
                setState(() => _filter = selection.first);
              },
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: events.when(
              data: (items) {
                final storyItems = items
                    .where((record) {
                      final event = eventFromRecord(record);
                      return _isStoryEvent(event) &&
                          (_filter == _StoryTimelineFilter.all ||
                              _storyCategory(event) == _filter);
                    })
                    .toList(growable: false);
                if (storyItems.isEmpty) {
                  return const _StoryTimelineEmptyState();
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(4, 4, 12, 24),
                  itemCount: storyItems.length,
                  itemBuilder: (context, index) {
                    final record = storyItems[index];
                    final event = eventFromRecord(record);
                    return _StoryTimelineItem(
                      event: event,
                      sequence: record.sequence,
                      isLast: index == storyItems.length - 1,
                      onFork: () =>
                          _fork(context, ref, project.currentBranchId, record),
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

  Future<void> _showSystemHistory(
    BuildContext context,
    ProjectRecord project,
    List<BranchRecord> branches,
    List<WorldEventRecord> events,
  ) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980, maxHeight: 820),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            '系统记录与历史分支',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          const AppText('创建、编辑、配置与分支审计都保存在这里。'),
                        ],
                      ),
                    ),
                    if (branches.length >= 2)
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            _compareBranches(context, ref, branches),
                        icon: const Icon(Icons.compare_arrows),
                        label: const AppText('比较分支'),
                      ),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: appText(context, '关闭'),
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (branches.isNotEmpty)
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: branches.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final branch = branches[index];
                        final isCurrent = branch.id == project.currentBranchId;
                        return ActionChip(
                          avatar: Icon(
                            isCurrent ? Icons.check_circle : Icons.call_split,
                            size: 18,
                          ),
                          label: AppText(branch.name),
                          tooltip: isCurrent ? '当前分支' : '切换到此分支',
                          onPressed: isCurrent
                              ? null
                              : () async {
                                  await ref
                                      .read(databaseProvider)
                                      .switchBranch(
                                        projectId: widget.projectId,
                                        branchId: branch.id,
                                      );
                                  if (dialogContext.mounted) {
                                    Navigator.pop(dialogContext);
                                  }
                                },
                        );
                      },
                    ),
                  ),
                const Divider(height: 20),
                Expanded(
                  child: events.isEmpty
                      ? const Center(child: AppText('尚无系统记录'))
                      : ListView.separated(
                          itemCount: events.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final record = events[index];
                            final event = eventFromRecord(record);
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 5,
                              ),
                              leading: CircleAvatar(
                                radius: 17,
                                child: AppText('${record.sequence}'),
                              ),
                              title: AppText(_eventTitle(event.type)),
                              subtitle: AppText(
                                event.publicNarrative.isEmpty
                                    ? _auditSummary(event)
                                    : event.publicNarrative,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: IconButton(
                                tooltip: appText(context, '从这里建立分支'),
                                onPressed: () => _fork(
                                  context,
                                  ref,
                                  project.currentBranchId,
                                  record,
                                ),
                                icon: const Icon(Icons.call_split),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _fork(
    BuildContext context,
    WidgetRef ref,
    String fromBranchId,
    WorldEventRecord atEvent,
  ) async {
    final name = TextEditingController(text: '分支 ${atEvent.sequence}');
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AppText('建立新历史分支'),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: InputDecoration(labelText: appText(context, '分支名称')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const AppText('建立分支'),
          ),
        ],
      ),
    );
    if (accepted != true || name.text.trim().isEmpty) return;
    await ref
        .read(databaseProvider)
        .forkBranch(
          projectId: widget.projectId,
          fromBranchId: fromBranchId,
          atEvent: atEvent,
          name: name.text.trim(),
        );
  }

  Future<void> _compareBranches(
    BuildContext context,
    WidgetRef ref,
    List<BranchRecord> branches,
  ) async {
    var leftId = branches.first.id;
    var rightId = branches[1].id;
    final selection = await showDialog<({String left, String right})>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const AppText('选择两个历史分支'),
          content: SizedBox(
            width: 560,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: leftId,
                  decoration: InputDecoration(
                    labelText: appText(context, '左侧分支'),
                  ),
                  items: [
                    for (final branch in branches)
                      DropdownMenuItem(
                        value: branch.id,
                        child: AppText(branch.name),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => leftId = value);
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: rightId,
                  decoration: InputDecoration(
                    labelText: appText(context, '右侧分支'),
                  ),
                  items: [
                    for (final branch in branches)
                      DropdownMenuItem(
                        value: branch.id,
                        child: AppText(branch.name),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => rightId = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const AppText('取消'),
            ),
            FilledButton(
              onPressed: leftId == rightId
                  ? null
                  : () => Navigator.pop(dialogContext, (
                      left: leftId,
                      right: rightId,
                    )),
              child: const AppText('生成比较'),
            ),
          ],
        ),
      ),
    );
    if (selection == null || !context.mounted) return;
    try {
      final comparison =
          await BranchComparisonService(ref.read(databaseProvider)).compare(
            projectId: widget.projectId,
            leftBranchId: selection.left,
            rightBranchId: selection.right,
          );
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) =>
            _BranchComparisonDialog(comparison: comparison),
      );
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(error.toString())));
      }
    }
  }
}

class _StoryTimelineItem extends StatelessWidget {
  const _StoryTimelineItem({
    required this.event,
    required this.sequence,
    required this.isLast,
    required this.onFork,
  });

  final SimulationEvent event;
  final int sequence;
  final bool isLast;
  final VoidCallback onFork;

  @override
  Widget build(BuildContext context) {
    final category = _storyCategory(event);
    final colorScheme = Theme.of(context).colorScheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 54,
            child: Column(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _storyCategoryIcon(category),
                    size: 20,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: colorScheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(
                                  _storyTimeLabel(event, sequence),
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 5),
                                AppText(
                                  _storyEventTitle(event),
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            tooltip: appText(context, '更多'),
                            onSelected: (value) {
                              if (value == 'fork') onFork();
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'fork',
                                child: Row(
                                  children: [
                                    Icon(Icons.call_split),
                                    SizedBox(width: 10),
                                    AppText('从这里建立分支'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SelectionArea(
                        child: AppText(
                          _storyNarrative(event),
                          style: Theme.of(
                            context,
                          ).textTheme.bodyLarge?.copyWith(height: 1.65),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Chip(
                        avatar: Icon(_storyCategoryIcon(category), size: 17),
                        label: AppText(_storyCategoryLabel(category)),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryTimelineEmptyState extends StatelessWidget {
  const _StoryTimelineEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_stories_outlined,
                size: 42,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 14),
              AppText(
                '还没有进入剧情的事件',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const AppText(
                '完成一次推演并结算后，公开裁决、回合结果和重要世界变化会按剧情顺序出现在这里。',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BranchComparisonDialog extends StatelessWidget {
  const _BranchComparisonDialog({required this.comparison});

  final BranchComparison comparison;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920, maxHeight: 760),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppText(
                      '${comparison.leftBranch.name} ↔ '
                      '${comparison.rightBranch.name}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: appText(context, '关闭'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: AppText('共同事件 ${comparison.commonEventCount}')),
                  Chip(
                    label: AppText(
                      '${comparison.leftBranch.name} 独有 '
                      '${comparison.leftEvents.length}',
                    ),
                  ),
                  Chip(
                    label: AppText(
                      '${comparison.rightBranch.name} 独有 '
                      '${comparison.rightEvents.length}',
                    ),
                  ),
                  Chip(
                    label: AppText('状态差异 ${comparison.stateChanges.length}'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child:
                    comparison.stateChanges.isEmpty &&
                        comparison.leftEvents.isEmpty &&
                        comparison.rightEvents.isEmpty
                    ? const Center(child: AppText('两个分支没有可见差异。'))
                    : ListView(
                        children: [
                          AppText(
                            '物化状态差异',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          if (comparison.stateChanges.isEmpty)
                            const AppText('没有实体、关系、规则、设定或记忆差异。')
                          else
                            for (final change in comparison.stateChanges)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(_changeIcon(change.changeKind)),
                                title: AppText(change.label),
                                subtitle: AppText(
                                  '${_stateKindLabel(change.stateKind)} · '
                                  '${_changeLabel(change.changeKind, comparison)}'
                                  '${change.changedFields.isEmpty ? '' : '\n'
                                            '变化字段：${change.changedFields.join('、')}'}',
                                ),
                                isThreeLine: change.changedFields.isNotEmpty,
                              ),
                          const Divider(height: 28),
                          AppText(
                            '分叉后事件',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final columns = [
                                _BranchEventColumn(
                                  title: comparison.leftBranch.name,
                                  events: comparison.leftEvents,
                                ),
                                _BranchEventColumn(
                                  title: comparison.rightBranch.name,
                                  events: comparison.rightEvents,
                                ),
                              ];
                              return constraints.maxWidth >= 680
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(child: columns[0]),
                                        const SizedBox(width: 14),
                                        Expanded(child: columns[1]),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        columns[0],
                                        const SizedBox(height: 14),
                                        columns[1],
                                      ],
                                    );
                            },
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BranchEventColumn extends StatelessWidget {
  const _BranchEventColumn({required this.title, required this.events});

  final String title;
  final List<BranchEventSummary> events;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            if (events.isEmpty)
              const AppText('无独有事件')
            else
              for (final event in events.take(20))
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: AppText(
                    '#${event.sequence} ${_eventTitle(event.type)}'
                    '${event.publicNarrative.isEmpty ? '' : '\n'
                              '${event.publicNarrative}'}',
                  ),
                ),
            if (events.length > 20)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: AppText('另有 ${events.length - 20} 个事件未展开'),
              ),
          ],
        ),
      ),
    );
  }
}

IconData _changeIcon(BranchChangeKind kind) => switch (kind) {
  BranchChangeKind.leftOnly => Icons.arrow_back,
  BranchChangeKind.rightOnly => Icons.arrow_forward,
  BranchChangeKind.modified => Icons.compare_arrows,
};

String _changeLabel(BranchChangeKind kind, BranchComparison comparison) =>
    switch (kind) {
      BranchChangeKind.leftOnly => '仅 ${comparison.leftBranch.name}',
      BranchChangeKind.rightOnly => '仅 ${comparison.rightBranch.name}',
      BranchChangeKind.modified => '两侧内容不同',
    };

String _stateKindLabel(BranchStateKind kind) => switch (kind) {
  BranchStateKind.entity => '实体',
  BranchStateKind.canonDocument => '世界文档',
  BranchStateKind.entityType => '实体类型',
  BranchStateKind.relation => '关系',
  BranchStateKind.rule => '规则',
  BranchStateKind.memorySummary => '长期记忆',
  BranchStateKind.setting => '世界设置',
};

String _eventTitle(String type) => switch (type) {
  'entity.created' => '创建实体',
  'entity.updated' => '编辑实体',
  'entity.enriched' => '丰富实体资料',
  'faction.created' => '创建阵营或派系',
  'faction.membership.updated' => '调整阵营归属',
  'control.seat.changed' => '席位控制权变更',
  'control.seat.configured' => '席位配置变更',
  'control.seat.bulk_configured' => '批量配置席位模型',
  'control.seat.bulk_enabled' => '批量启用席位',
  'control.host_authority.changed' => '主持权变更',
  'control.perspective.changed' => '观察视角变更',
  'canon.document.created' => '创建世界文档',
  'canon.document.updated' => '编辑世界文档',
  'entity_type.created' => '创建实体类型',
  'entity_type.updated' => '编辑实体类型',
  'relation.created' => '创建关系',
  'relation.updated' => '编辑关系',
  'relation.deleted' => '删除关系',
  'entity.deleted' => '删除人物或政权',
  'entity.reference.cleaned' => '清理实体引用',
  'control.provider.removed' => '移除席位模型服务',
  'rule.created' => '创建规则',
  'rule.updated' => '编辑规则',
  'rule.deleted' => '删除规则',
  'memory.summary.created' => '生成阶段摘要',
  'memory.summary.deleted' => '删除专属摘要',
  'attachment.added' => '添加资源附件',
  'attachment.removed' => '删除资源附件',
  'automation.run.started' => '启动有限自动运行',
  'automation.run.resumed' => '恢复有限自动运行',
  'automation.run.paused' => '暂停有限自动运行',
  'automation.run.stopped' => '结束有限自动运行',
  'strategic.turn.committed' => '宏观回合结算',
  'scene.closed' => '场景结算',
  _ => type,
};

bool _isStoryEvent(SimulationEvent event) {
  if (event.type == 'strategic.turn.committed' ||
      event.type == 'scene.closed') {
    return true;
  }
  if (_isSystemEventType(event.type)) return false;
  return event.publicNarrative.trim().isNotEmpty;
}

bool _isSystemEventType(String type) {
  const exactTypes = {
    'entity.created',
    'entity.updated',
    'entity.enriched',
    'entity.deleted',
    'entity.reference.cleaned',
    'entity_type.created',
    'entity_type.updated',
    'canon.document.created',
    'canon.document.updated',
    'relation.created',
    'relation.updated',
    'relation.deleted',
    'faction.created',
    'faction.membership.updated',
    'control.seat.changed',
    'control.seat.configured',
    'control.seat.bulk_configured',
    'control.seat.bulk_enabled',
    'control.host_authority.changed',
    'control.perspective.changed',
    'control.provider.removed',
    'rule.created',
    'rule.updated',
    'rule.deleted',
    'memory.summary.created',
    'memory.summary.deleted',
    'attachment.added',
    'attachment.removed',
  };
  return exactTypes.contains(type) ||
      type.startsWith('automation.run.') ||
      type.startsWith('control.') ||
      type.startsWith('editor.');
}

_StoryTimelineFilter _storyCategory(SimulationEvent event) {
  final type = event.type.toLowerCase();
  if (type == 'strategic.turn.committed' ||
      type == 'scene.closed' ||
      type.contains('adjudicat') ||
      type.contains('turn') ||
      type.contains('scene')) {
    return _StoryTimelineFilter.turns;
  }
  if (type.contains('diplom') ||
      type.contains('negotiat') ||
      type.contains('relation') ||
      type.contains('trade') ||
      type.contains('treaty') ||
      type.contains('alliance')) {
    return _StoryTimelineFilter.diplomacy;
  }
  return _StoryTimelineFilter.world;
}

IconData _storyCategoryIcon(_StoryTimelineFilter category) =>
    switch (category) {
      _StoryTimelineFilter.turns => Icons.gavel_outlined,
      _StoryTimelineFilter.diplomacy => Icons.handshake_outlined,
      _StoryTimelineFilter.world => Icons.public_outlined,
      _StoryTimelineFilter.all => Icons.auto_stories_outlined,
    };

String _storyCategoryLabel(_StoryTimelineFilter category) => switch (category) {
  _StoryTimelineFilter.turns => '回合与裁决',
  _StoryTimelineFilter.diplomacy => '外交与关系',
  _StoryTimelineFilter.world => '世界事件',
  _StoryTimelineFilter.all => '全部剧情',
};

String _storyEventTitle(SimulationEvent event) {
  final payloadTitle = event.truePayload['title'];
  if (payloadTitle is String && payloadTitle.trim().isNotEmpty) {
    return payloadTitle.trim();
  }
  if (event.type == 'strategic.turn.committed') return '宏观回合结算';
  if (event.type == 'scene.closed') return '人物场景结算';
  final type = event.type.toLowerCase();
  if (type.contains('diplom') || type.contains('negotiat')) return '外交行动';
  if (type.contains('trade')) return '贸易与协商';
  if (type.contains('intelligence') || type.contains('espionage')) {
    return '情报行动';
  }
  if (type.contains('military') || type.contains('war')) return '军事行动';
  if (type.contains('economic') || type.contains('industry')) return '经济行动';
  if (type.contains('propaganda')) return '宣传行动';
  if (type.contains('relation') ||
      type.contains('alliance') ||
      type.contains('treaty')) {
    return '关系变化';
  }
  return '重要世界事件';
}

String _storyTimeLabel(SimulationEvent event, int sequence) {
  final worldTime = event.truePayload['worldTime'];
  if (worldTime is Map) {
    final step = worldTime['step'];
    final unit = worldTime['unit'];
    if (step is num && unit is String && unit.trim().isNotEmpty) {
      return '世界时间 · 第 ${step.toInt()} ${unit.trim()}';
    }
  }
  final timeStep = event.truePayload['timeStep'];
  final timeUnit = event.truePayload['timeUnit'];
  if (timeStep is num && timeUnit is String && timeUnit.trim().isNotEmpty) {
    return '世界时间 · 第 ${timeStep.toInt()} ${timeUnit.trim()}';
  }
  return '剧情节点 #$sequence';
}

String _storyNarrative(SimulationEvent event) {
  final publicNarrative = event.publicNarrative.trim();
  if (publicNarrative.isNotEmpty) return publicNarrative;
  final adjudicationSummary = event.truePayload['adjudicationSummary'];
  if (adjudicationSummary is String && adjudicationSummary.trim().isNotEmpty) {
    return adjudicationSummary.trim();
  }
  final narrative = event.truePayload['narrative'];
  if (narrative is String && narrative.trim().isNotEmpty) {
    return narrative.trim();
  }
  final actions = event.truePayload['actions'];
  if (actions is List) {
    final visibleLines = <String>[];
    for (final item in actions) {
      if (item is! Map) continue;
      for (final key in const ['publicNarrative', 'adjudicationNarrative']) {
        final value = item[key];
        if (value is String && value.trim().isNotEmpty) {
          visibleLines.add(value.trim());
          break;
        }
      }
    }
    if (visibleLines.isNotEmpty) return visibleLines.join('\n\n');
    final conflicts = event.truePayload['conflicts'];
    final conflictCount = conflicts is List ? conflicts.length : 0;
    return '本回合已完成结算，共处理 ${actions.length} 项行动'
        '${conflictCount == 0 ? '。' : '与 $conflictCount 项冲突。'}';
  }
  return '这一剧情节点已进入世界状态，详细过程可在推演记录中查看。';
}

String _auditSummary(SimulationEvent event) {
  final entityName = event.truePayload['entityName'];
  if (entityName is String && entityName.isNotEmpty) {
    return '$entityName · 仅创作者可见的审计事件';
  }
  final recordName = event.truePayload['recordName'];
  if (recordName is String && recordName.isNotEmpty) {
    return '$recordName · 仅创作者可见的审计事件';
  }
  if (event.type == 'control.host_authority.changed') {
    final kind = enumByName(
      HostAuthorityKind.values,
      event.truePayload['authorityKind'],
      HostAuthorityKind.flow,
    );
    final controller = enumByName(
      AuthorityController.values,
      event.truePayload['controller'],
      AuthorityController.ai,
    );
    return '${_authorityLabel(kind)} → ${controller == AuthorityController.human ? '人类' : 'AI'}';
  }
  if (event.type.startsWith('automation.run.')) {
    final detail = event.truePayload['detail'];
    final completedSteps = event.truePayload['completedSteps'];
    final totalTokens = event.truePayload['totalTokens'];
    if (detail is String && detail.isNotEmpty) {
      return '$detail'
          '${completedSteps is num ? ' · ${completedSteps.toInt()} 步' : ''}'
          '${totalTokens is num ? ' · ${totalTokens.toInt()} Token' : ''}';
    }
    return '受预算保护的自动运行审计事件';
  }
  return '未公开事件';
}

String _authorityLabel(HostAuthorityKind kind) => switch (kind) {
  HostAuthorityKind.flow => '流程主持',
  HostAuthorityKind.adjudication => '裁定主持',
  HostAuthorityKind.narration => '叙述主持',
  HostAuthorityKind.canonManagement => '设定主持',
};
