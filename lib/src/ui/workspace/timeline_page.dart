import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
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
          Text('历史分支', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          const Text('已经发生的事件不可原地篡改；从一个节点建立另一种历史。'),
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
                    label: Text(branch.name),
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
              error: (error, stackTrace) => Text(error.toString()),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Card(
              child: events.when(
                data: (items) {
                  if (items.isEmpty) {
                    return const Center(child: Text('尚无可分支的历史事件'));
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
                                    child: Text('${item.sequence}'),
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
                                    Text(
                                      _eventTitle(event.type),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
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
                                      label: const Text('从这里建立分支'),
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
                    Center(child: Text(error.toString())),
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
        title: const Text('建立新历史分支'),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: '分支名称'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('建立分支'),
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
}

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
  'rule.created' => '创建规则',
  'rule.updated' => '编辑规则',
  'rule.deleted' => '删除规则',
  'memory.summary.created' => '生成阶段摘要',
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
