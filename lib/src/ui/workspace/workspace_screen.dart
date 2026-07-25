import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models.dart';
import '../../state/providers.dart';
import '../project_transfer.dart';
import 'control_page.dart';
import 'entities_page.dart';
import 'immersive_page.dart';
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

  static const _creatorDestinations = [
    _Destination('世界', Icons.auto_stories_outlined, Icons.auto_stories),
    _Destination('实体', Icons.account_tree_outlined, Icons.account_tree),
    _Destination('推演', Icons.play_circle_outline, Icons.play_circle),
    _Destination('时间线', Icons.timeline_outlined, Icons.timeline),
    _Destination('控制', Icons.tune_outlined, Icons.tune),
  ];

  @override
  Widget build(BuildContext context) {
    final project = ref.watch(projectProvider(widget.projectId));
    final projectRecord = project.value;
    final settings = projectRecord == null
        ? const <String, Object?>{}
        : decodeJsonMap(projectRecord.settingsJson);
    final perspective = enumByName(
      PerspectiveMode.values,
      settings['perspective'],
      PerspectiveMode.creator,
    );
    final immersiveEntityId = settings['immersiveEntityId'] as String?;
    final immersive =
        perspective == PerspectiveMode.immersive && immersiveEntityId != null;
    final destinations = immersive
        ? const [
            _Destination(
              '沉浸身份',
              Icons.theater_comedy_outlined,
              Icons.theater_comedy,
            ),
          ]
        : _creatorDestinations;
    final pages = immersive
        ? [
            ImmersivePage(
              projectId: widget.projectId,
              entityId: immersiveEntityId,
            ),
          ]
        : [
            WorldPage(projectId: widget.projectId),
            EntitiesPage(projectId: widget.projectId),
            SimulationPage(projectId: widget.projectId),
            TimelinePage(projectId: widget.projectId),
            ControlPage(projectId: widget.projectId),
          ];
    final selectedIndex = _index < pages.length ? _index : 0;
    final activeOperations =
        ref.watch(activeModelOperationsProvider).value ?? const [];
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64 + ((textScale - 1).clamp(0, 1.2) * 20),
        leading: IconButton(
          tooltip: '返回项目列表',
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Semantics(
          header: true,
          child: project.when(
            data: (value) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value?.name ?? '世界工作台',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  destinations[selectedIndex].label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            loading: () => const Text('正在打开世界…'),
            error: (error, stackTrace) => const Text('世界工作台'),
          ),
        ),
        actions: [
          if (!immersive)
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
          if (immersive)
            IconButton(
              tooltip: '返回创作者视角',
              onPressed: projectRecord == null
                  ? null
                  : () => ref
                        .read(databaseProvider)
                        .commitPerspectiveChange(
                          projectId: widget.projectId,
                          perspective: PerspectiveMode.creator,
                        ),
              icon: const Icon(Icons.visibility_outlined),
            ),
          IconButton(
            tooltip: activeOperations.isEmpty
                ? '当前没有模型请求'
                : '取消全部模型请求（${activeOperations.length}）',
            onPressed: activeOperations.isEmpty
                ? null
                : () {
                    final count = ref
                        .read(modelRequestCoordinatorProvider)
                        .cancelAll();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('已请求取消 $count 个模型操作。')),
                    );
                  },
            icon: activeOperations.isEmpty
                ? const Icon(Icons.stop_circle_outlined)
                : Badge.count(
                    count: activeOperations.length,
                    child: const Icon(Icons.stop_circle_outlined),
                  ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: (value) {
                setState(() => _index = value);
              },
              leading: const SizedBox(height: 8),
              destinations: [
                for (final destination in destinations)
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
            child: IndexedStack(index: selectedIndex, children: pages),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              height: 80 + ((textScale - 1).clamp(0, 1.2) * 24),
              selectedIndex: selectedIndex,
              onDestinationSelected: (value) {
                setState(() => _index = value);
              },
              destinations: [
                for (final destination in destinations)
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
