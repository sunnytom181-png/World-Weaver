import 'package:flutter/material.dart';

import '../../localization/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/branch_comparison_service.dart';
import '../../data/mappers.dart';
import '../../domain/models.dart';
import '../../state/providers.dart';

class TimelinePage extends ConsumerWidget {
  const TimelinePage({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId)).value;
    final branches = ref.watch(branchesProvider(projectId));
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
                      '历史分支',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    const AppText('已经发生的事件不可原地篡改；从一个节点建立另一种历史。'),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: (branches.value ?? const []).length < 2
                    ? null
                    : () => _compareBranches(context, ref, branches.value!),
                icon: const Icon(Icons.compare_arrows),
                label: const AppText('比较分支'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 54,
            child: branches.when(
              data: (items) => ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final branch = items[index];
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
                        : () => ref
                              .read(databaseProvider)
                              .switchBranch(
                                projectId: projectId,
                                branchId: branch.id,
                              ),
                  );
                },
              ),
              loading: () => const LinearProgressIndicator(),
              error: (error, stackTrace) => AppText(error.toString()),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Card(
              child: events.when(
                data: (items) {
                  if (items.isEmpty) {
                    return const Center(child: AppText('尚无可分支的历史事件'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(18),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final event = eventFromRecord(item);
                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              width: 44,
                              child: Column(
                                children: [
                                  CircleAvatar(
                                    radius: 15,
                                    child: AppText('${item.sequence}'),
                                  ),
                                  if (index != items.length - 1)
                                    Expanded(
                                      child: VerticalDivider(
                                        width: 1,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.outlineVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      _eventTitle(event.type),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 5),
                                    AppText(
                                      event.publicNarrative.isEmpty
                                          ? _auditSummary(event)
                                          : event.publicNarrative,
                                    ),
                                    const SizedBox(height: 8),
                                    TextButton.icon(
                                      onPressed: () => _fork(
                                        context,
                                        ref,
                                        project.currentBranchId,
                                        item,
                                      ),
                                      icon: const Icon(Icons.call_split),
                                      label: const AppText('从这里建立分支'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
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
          ),
        ],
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
          projectId: projectId,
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
            projectId: projectId,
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
  'control.seat.changed' => '席位控制权变更',
  'control.seat.configured' => '席位配置变更',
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
  _ => type,
};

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
