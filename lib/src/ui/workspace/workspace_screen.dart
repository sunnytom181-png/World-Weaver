import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models.dart';
import '../../state/providers.dart';
import '../motion.dart';
import '../project_transfer.dart';
import '../workspace_guided_tour.dart';
import 'control_page.dart';
import 'entities_page.dart';
import 'immersive_page.dart';
import 'simulation_page.dart';
import 'timeline_page.dart';
import 'world_page.dart';

class WorkspaceScreen extends ConsumerStatefulWidget {
  const WorkspaceScreen({
    super.key,
    required this.projectId,
    this.startTutorial = false,
  });

  final String projectId;
  final bool startTutorial;

  @override
  ConsumerState<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends ConsumerState<WorkspaceScreen> {
  var _index = 0;
  var _tourStep = 0;
  var _tourActive = false;
  final _navigationTourKey = GlobalKey();
  final _worldPageTourKey = GlobalKey();
  final _worldAiTourKey = GlobalKey();
  final _entitiesPageTourKey = GlobalKey();
  final _relationTourKey = GlobalKey();
  final _simulationPageTourKey = GlobalKey();
  final _timelinePageTourKey = GlobalKey();
  final _controlPageTourKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.startTutorial) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showOnboarding());
    }
  }

  static const _creatorDestinations = [
    _Destination('世界', '世界志', Icons.language_outlined, Icons.language),
    _Destination(
      '实体',
      '人物与政权',
      Icons.account_tree_outlined,
      Icons.account_tree,
    ),
    _Destination('推演', '推演', Icons.play_circle_outline, Icons.play_circle),
    _Destination('时间线', '时间线', Icons.timeline_outlined, Icons.timeline),
    _Destination('控制', '控制', Icons.tune_outlined, Icons.tune),
  ];

  List<WorkspaceTourStep> get _tourSteps => [
    WorkspaceTourStep(
      eyebrow: '工作台地图',
      title: '先认识五个主要区域',
      body: '左侧栏（手机上位于底部）负责切换世界志、人物与政权、推演、时间线和控制。教程会替你逐页打开真实界面。',
      hint: '高亮区域就是当前正在讲解的真实控件。导览期间不会修改世界数据。',
      pageIndex: 0,
      targetKey: _navigationTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '世界志',
      title: '这里决定“什么是真的”',
      body: '历史、地理、社会、科技和超自然规则都写在这里。草稿只是候选；标记为“正式”的内容才会进入 AI 上下文。',
      hint: '第一次只需要完成“世界概览”，不必立刻写完整百科。',
      pageIndex: 0,
      targetKey: _worldPageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: 'AI 共创',
      title: 'AI 先提出草案，你再决定是否采用',
      body: '点击这里可以补充世界背景，并选择是否同时规划政权、角色和关系图。每一项都能单独取消，不会直接覆盖正式设定。',
      hint: '没有配置模型时也可以完全手动创建；AI 永远不是必选项。',
      pageIndex: 0,
      targetKey: _worldAiTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '人物与政权',
      title: '把会做决定的对象建成实体',
      body: '人物、国家、组织和其他行动者都在这里。每个实体可以拥有目标、资源、秘密、所属关系和独立的控制方式。',
      hint: '建议从 2 个势力和 2 个角色开始，规模小一点更容易理解推演。',
      pageIndex: 1,
      targetKey: _entitiesPageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '关系图',
      title: '把“谁影响谁”连接起来',
      body: '关系是有方向的，例如领导、盟友、敌对或委任。AI 可以生成候选关系，你也可以从这里自己建立和编辑。',
      hint: '关系写入后会立即显示在图中；推荐第一个世界先建立约 3 条关系。',
      pageIndex: 1,
      targetKey: _relationTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '推演',
      title: '让实体根据设定开始行动',
      body: '人物场景适合谈判、调查和角色扮演；宏观回合适合战争、外交与长期发展。遇到冲突或人工规则时会停下来等你裁定。',
      hint: '第一次建议创建一个两人场景，只运行 1–3 个步骤。',
      pageIndex: 2,
      targetKey: _simulationPageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '时间线',
      title: '这里保存世界真正发生过的事',
      body: '已提交的行动、裁定和控制变化都会成为可审计事件。你可以搜索历史，也可以创建分支实验另一种走向。',
      hint: '草稿不会出现在正式历史里；只有提交后的事件才会改变世界。',
      pageIndex: 3,
      targetKey: _timelinePageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '控制',
      title: '决定谁来控制角色与流程',
      body: '你可以把实体设为人类控制、AI 建议、AI 自动或暂停，也可以接管主持权、设置预算并停止全部 AI 请求。',
      hint: '以后忘记时，就在这个页面的“帮助与学习”中重新开始本教程。',
      pageIndex: 4,
      targetKey: _controlPageTourKey,
    ),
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
            KeyedSubtree(
              key: _worldPageTourKey,
              child: WorldPage(
                projectId: widget.projectId,
                tutorialAiTargetKey: _worldAiTourKey,
              ),
            ),
            KeyedSubtree(
              key: _entitiesPageTourKey,
              child: EntitiesPage(
                projectId: widget.projectId,
                tutorialRelationTargetKey: _relationTourKey,
              ),
            ),
            KeyedSubtree(
              key: _simulationPageTourKey,
              child: SimulationPage(projectId: widget.projectId),
            ),
            KeyedSubtree(
              key: _timelinePageTourKey,
              child: TimelinePage(projectId: widget.projectId),
            ),
            KeyedSubtree(
              key: _controlPageTourKey,
              child: ControlPage(
                projectId: widget.projectId,
                onOpenTutorial: _showOnboarding,
              ),
            ),
          ];
    final selectedIndex = _index < pages.length ? _index : 0;
    final activeOperations =
        ref.watch(activeModelOperationsProvider).value ?? const [];
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;
    final showSectionTabs = !immersive && width >= 980;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    void selectDestination(int value) {
      if (value == selectedIndex) return;
      setState(() => _index = value);
    }

    final workspace = Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (isWide) ...[
              KeyedSubtree(
                key: _navigationTourKey,
                child: NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: selectDestination,
                  leading: Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 12),
                    child: _AppMark(onPressed: () => context.go('/')),
                  ),
                  destinations: [
                    for (final destination in destinations)
                      NavigationRailDestination(
                        icon: Tooltip(
                          message: destination.label,
                          child: Icon(destination.icon),
                        ),
                        selectedIcon: Tooltip(
                          message: destination.label,
                          child: Icon(destination.selectedIcon),
                        ),
                        label: Text(destination.label),
                      ),
                  ],
                ),
              ),
              VerticalDivider(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ],
            Expanded(
              child: Column(
                children: [
                  _WorkspaceLocationBar(
                    projectName: project.when(
                      data: (value) => value?.name ?? '世界工作台',
                      loading: () => '正在打开世界…',
                      error: (error, stackTrace) => '世界工作台',
                    ),
                    sectionName: destinations[selectedIndex].sectionLabel,
                    compact: width < 760 || textScale > 1.35,
                    showSearch: width >= 1120 && textScale <= 1.25,
                    activeOperationCount: activeOperations.length,
                    onBack: () => context.go('/'),
                    onSearch: () => _showCommandPalette(
                      context,
                      destinations,
                      selectedIndex,
                      selectDestination,
                    ),
                    onExport: immersive || projectRecord == null
                        ? null
                        : () => ProjectTransfer.exportProject(
                            context,
                            ref,
                            projectRecord,
                          ),
                    onCancelOperations: activeOperations.isEmpty
                        ? null
                        : () {
                            final count = ref
                                .read(modelRequestCoordinatorProvider)
                                .cancelAll();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('已请求取消 $count 个模型操作。')),
                            );
                          },
                    onLeaveImmersive: !immersive || projectRecord == null
                        ? null
                        : () => ref
                              .read(databaseProvider)
                              .commitPerspectiveChange(
                                projectId: widget.projectId,
                                perspective: PerspectiveMode.creator,
                              ),
                  ),
                  if (showSectionTabs)
                    _WorkspaceSectionTabs(
                      destinations: destinations,
                      selectedIndex: selectedIndex,
                      onSelected: selectDestination,
                    ),
                  Divider(color: Theme.of(context).colorScheme.outlineVariant),
                  Expanded(
                    child: IndexedStack(index: selectedIndex, children: pages),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: isWide
          ? null
          : KeyedSubtree(
              key: _navigationTourKey,
              child: NavigationBar(
                height: 72 + ((textScale - 1).clamp(0, 1.2) * 18),
                selectedIndex: selectedIndex,
                onDestinationSelected: selectDestination,
                destinations: [
                  for (final destination in destinations)
                    NavigationDestination(
                      icon: Icon(destination.icon),
                      selectedIcon: Icon(destination.selectedIcon),
                      label: destination.label,
                    ),
                ],
              ),
            ),
    );
    if (!_tourActive || immersive) return workspace;
    final steps = _tourSteps;
    return Stack(
      children: [
        workspace,
        Positioned.fill(
          child: WorkspaceGuidedTour(
            step: steps[_tourStep],
            stepIndex: _tourStep,
            stepCount: steps.length,
            onPrevious: _tourStep == 0
                ? null
                : () => _moveTourTo(_tourStep - 1),
            onNext: _tourStep == steps.length - 1
                ? _finishTour
                : () => _moveTourTo(_tourStep + 1),
            onExit: _exitTour,
          ),
        ),
      ],
    );
  }

  Future<void> _showOnboarding() async {
    if (!mounted) return;
    final project = await ref
        .read(databaseProvider)
        .findProject(widget.projectId);
    if (!mounted) return;
    final settings = project == null
        ? const <String, Object?>{}
        : decodeJsonMap(project.settingsJson);
    final perspective = enumByName(
      PerspectiveMode.values,
      settings['perspective'],
      PerspectiveMode.creator,
    );
    if (perspective == PerspectiveMode.immersive) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('界面导览需要创作者视角；请先返回创作者视角后再开始。')),
      );
      return;
    }
    setState(() {
      _tourStep = 0;
      _index = _tourSteps.first.pageIndex;
      _tourActive = true;
    });
  }

  void _moveTourTo(int step) {
    final target = _tourSteps[step];
    setState(() {
      _tourStep = step;
      _index = target.pageIndex;
    });
  }

  void _exitTour() {
    setState(() => _tourActive = false);
  }

  void _finishTour() {
    setState(() {
      _tourActive = false;
      _index = 0;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('界面导览完成。现在可以从世界志开始创建。')));
  }
}

class _WorkspaceLocationBar extends StatelessWidget {
  const _WorkspaceLocationBar({
    required this.projectName,
    required this.sectionName,
    required this.compact,
    required this.showSearch,
    required this.activeOperationCount,
    required this.onBack,
    required this.onSearch,
    required this.onExport,
    required this.onCancelOperations,
    required this.onLeaveImmersive,
  });

  final String projectName;
  final String sectionName;
  final bool compact;
  final bool showSearch;
  final int activeOperationCount;
  final VoidCallback onBack;
  final VoidCallback onSearch;
  final VoidCallback? onExport;
  final VoidCallback? onCancelOperations;
  final VoidCallback? onLeaveImmersive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final title = Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            projectName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 1),
          Text(
            sectionName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 64 : 56),
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 14, vertical: 6),
      color: colors.surfaceContainerLowest,
      child: Row(
        children: [
          IconButton(
            tooltip: '返回项目列表',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(width: 4),
          title,
          if (showSearch) ...[
            const SizedBox(width: 16),
            ConstrainedBox(
              constraints: const BoxConstraints.tightFor(
                width: 300,
                height: 38,
              ),
              child: PressableScale(
                child: OutlinedButton(
                  onPressed: onSearch,
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    foregroundColor: colors.onSurfaceVariant,
                    backgroundColor: colors.surface,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, size: 18),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('搜索或运行命令…')),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          child: Text(
                            'Ctrl K',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (onLeaveImmersive != null)
            IconButton(
              tooltip: '返回创作者视角',
              onPressed: onLeaveImmersive,
              icon: const Icon(Icons.visibility_outlined),
            ),
          if (onExport != null)
            IconButton(
              tooltip: '加密导出 .worldsim',
              onPressed: onExport,
              icon: const Icon(Icons.ios_share_outlined),
            ),
          IconButton(
            tooltip: activeOperationCount == 0
                ? '当前没有模型请求'
                : '取消全部模型请求（$activeOperationCount）',
            onPressed: onCancelOperations,
            icon: activeOperationCount == 0
                ? const Icon(Icons.stop_circle_outlined)
                : Badge.count(
                    count: activeOperationCount,
                    child: const Icon(Icons.stop_circle_outlined),
                  ),
          ),
        ],
      ),
    );
  }
}

class _WorkspaceSectionTabs extends StatelessWidget {
  const _WorkspaceSectionTabs({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 46,
      color: colors.surfaceContainerLowest,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (
              var index = 0;
              index < destinations.length && index < 4;
              index++
            )
              _SectionTab(
                label: destinations[index].sectionLabel,
                selected: index == selectedIndex,
                onPressed: () => onSelected(index),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionTab extends StatelessWidget {
  const _SectionTab({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(7),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: SizedBox(
          height: 46,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: Center(
                  child: AnimatedDefaultTextStyle(
                    duration: AppMotion.fast,
                    curve: AppMotion.easeOut,
                    style:
                        Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: selected
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ) ??
                        const TextStyle(),
                    child: Text(label),
                  ),
                ),
              ),
              AnimatedContainer(
                duration: AppMotion.fast,
                curve: AppMotion.easeOut,
                width: selected ? 34 : 0,
                height: 2,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppMark extends StatelessWidget {
  const _AppMark({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Tooltip(
      message: '世界织机 · 返回项目列表',
      child: PressableScale(
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Ink(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.hub_outlined, color: colors.onPrimary, size: 22),
          ),
        ),
      ),
    );
  }
}

Future<void> _showCommandPalette(
  BuildContext context,
  List<_Destination> destinations,
  int selectedIndex,
  ValueChanged<int> onSelected,
) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('快速前往'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: '搜索世界、实体或命令…',
              ),
            ),
            const SizedBox(height: 12),
            for (var index = 0; index < destinations.length; index++)
              ListTile(
                selected: index == selectedIndex,
                leading: Icon(destinations[index].icon),
                title: Text(destinations[index].sectionLabel),
                trailing: index == selectedIndex
                    ? const Icon(Icons.check, size: 18)
                    : null,
                onTap: () {
                  Navigator.pop(dialogContext);
                  onSelected(index);
                },
              ),
          ],
        ),
      ),
    ),
  );
}

class _Destination {
  const _Destination(
    this.label,
    this.sectionLabel,
    this.icon,
    this.selectedIcon,
  );

  final String label;
  final String sectionLabel;
  final IconData icon;
  final IconData selectedIcon;
}
