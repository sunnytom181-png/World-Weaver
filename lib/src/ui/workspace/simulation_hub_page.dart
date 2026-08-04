import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../localization/app_locale.dart';
import '../../state/providers.dart';
import 'simulation_page.dart';
import 'timeline_page.dart';
import 'workspace_feature_scene.dart';

class SimulationHubPage extends StatelessWidget {
  const SimulationHubPage({
    super.key,
    required this.projectId,
    required this.selectedIndex,
    required this.onSelected,
    this.simulationPageKey,
    this.timelinePageKey,
  });
  final String projectId;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final GlobalKey? simulationPageKey;
  final GlobalKey? timelinePageKey;

  @override
  Widget build(BuildContext context) {
    final safeIndex = selectedIndex.clamp(0, 2);
    return WWWorkspaceFeatureScene(
      kind: WorkspaceFeatureKind.simulation,
      title: '推演观测台',
      subtitle: '运行角色行动，审阅裁决，沿时间线追踪变化，并在分支之间比较世界。',
      child: Column(
        children: [
          Container(
            height: 52,
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              children: [
                _HubChip(
                  index: 0,
                  selectedIndex: safeIndex,
                  icon: Icons.play_circle_outline,
                  label: '运行',
                  onSelected: onSelected,
                ),
                const SizedBox(width: 6),
                _HubChip(
                  index: 1,
                  selectedIndex: safeIndex,
                  icon: Icons.timeline_outlined,
                  label: '时间线',
                  onSelected: onSelected,
                ),
                const SizedBox(width: 6),
                _HubChip(
                  index: 2,
                  selectedIndex: safeIndex,
                  icon: Icons.call_split_outlined,
                  label: '分支',
                  onSelected: onSelected,
                ),
              ],
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: safeIndex,
              children: [
                KeyedSubtree(
                  key: simulationPageKey,
                  child: SimulationPage(projectId: projectId),
                ),
                KeyedSubtree(
                  key: timelinePageKey,
                  child: TimelinePage(projectId: projectId),
                ),
                _BranchOverviewPage(projectId: projectId),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HubChip extends StatelessWidget {
  const _HubChip({
    required this.index,
    required this.selectedIndex,
    required this.icon,
    required this.label,
    required this.onSelected,
  });
  final int index;
  final int selectedIndex;
  final IconData icon;
  final String label;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    selected: index == selectedIndex,
    avatar: Icon(icon, size: 17),
    label: AppText(label),
    onSelected: (_) => onSelected(index),
  );
}

class _BranchOverviewPage extends ConsumerWidget {
  const _BranchOverviewPage({required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId)).value;
    final branches = ref.watch(branchesProvider(projectId)).value ?? const [];
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
      children: [
        AppText('时间分支', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        AppText(
          '从时间线中的正式事件创建新分支；在这里切换并比较已经存在的世界线。',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 18),
        for (final branch in branches)
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: branch.id == project?.currentBranchId
                    ? colors.primaryContainer
                    : colors.surfaceContainerHighest,
                child: Icon(
                  branch.parentBranchId == null
                      ? Icons.account_tree
                      : Icons.call_split,
                ),
              ),
              title: AppText(branch.name),
              subtitle: AppText(
                branch.parentBranchId == null
                    ? '主时间线'
                    : '从事件序号 ${branch.forkSequence ?? 0} 分出',
              ),
              trailing: branch.id == project?.currentBranchId
                  ? const Chip(label: AppText('当前'))
                  : FilledButton.tonal(
                      onPressed: () => ref
                          .read(databaseProvider)
                          .switchBranch(
                            projectId: projectId,
                            branchId: branch.id,
                          ),
                      child: const AppText('切换'),
                    ),
            ),
          ),
      ],
    );
  }
}
