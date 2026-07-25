import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../state/providers.dart';
import '../project_transfer.dart';
import 'control_page.dart';
import 'entities_page.dart';
import 'simulation_page.dart';
import 'timeline_page.dart';
import 'world_page.dart';

class WorkspaceScreen extends ConsumerStatefulWidget {
  const WorkspaceScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends ConsumerState<WorkspaceScreen> {
  var _index = 0;

  static const _destinations = [
    _Destination('世界', Icons.auto_stories_outlined, Icons.auto_stories),
    _Destination('实体', Icons.account_tree_outlined, Icons.account_tree),
    _Destination('推演', Icons.play_circle_outline, Icons.play_circle),
    _Destination('时间线', Icons.timeline_outlined, Icons.timeline),
    _Destination('控制', Icons.tune_outlined, Icons.tune),
  ];

  @override
  Widget build(BuildContext context) {
    final project = ref.watch(projectProvider(widget.projectId));
    final pages = [
      WorldPage(projectId: widget.projectId),
      EntitiesPage(projectId: widget.projectId),
      SimulationPage(projectId: widget.projectId),
      TimelinePage(projectId: widget.projectId),
      ControlPage(projectId: widget.projectId),
    ];
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: '返回项目列表',
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back),
        ),
        title: project.when(
          data: (value) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value?.name ?? '世界工作台'),
              Text(
                _destinations[_index].label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          loading: () => const Text('正在打开世界…'),
          error: (error, stackTrace) => const Text('世界工作台'),
        ),
        actions: [
          IconButton(
            tooltip: '加密导出 .worldsim',
            onPressed: project.value == null
                ? null
                : () => ProjectTransfer.exportProject(
                    context,
                    ref,
                    project.value!,
                  ),
            icon: const Icon(Icons.ios_share_outlined),
          ),
          IconButton(
            tooltip: '暂停所有自动推演',
            onPressed: () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('已暂停新的 AI 调度')));
            },
            icon: const Icon(Icons.pause_circle_outline),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (value) {
                setState(() => _index = value);
              },
              leading: const SizedBox(height: 8),
              destinations: [
                for (final destination in _destinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: Text(destination.label),
                  ),
              ],
            ),
          if (isWide)
            VerticalDivider(
              width: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          Expanded(
            child: IndexedStack(index: _index, children: pages),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (value) {
                setState(() => _index = value);
              },
              destinations: [
                for (final destination in _destinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: destination.label,
                  ),
              ],
            ),
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
