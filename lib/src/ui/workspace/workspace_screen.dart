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
import 'factions_page.dart';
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
  final _factionsPageTourKey = GlobalKey();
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
    _Destination('阵营', '阵营与派系', Icons.groups_outlined, Icons.groups),
    _Destination('推演', '推演', Icons.play_circle_outline, Icons.play_circle),
    _Destination('时间线', '时间线', Icons.timeline_outlined, Icons.timeline),
    _Destination('控制', '控制', Icons.tune_outlined, Icons.tune),
  ];

  List<WorkspaceTourStep> get _tourSteps => [
    WorkspaceTourStep(
      eyebrow: '工作台地图',
      title: '先看清这几个入口',
      body: '左侧栏在手机上会移到底部。你可以从这里进入世界志、人物与政权、阵营、推演、时间线和控制台。',
      hint: '教程会逐页打开实际界面，但不会改动你的世界。',
      pageIndex: 0,
      targetKey: _navigationTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '世界志',
      title: '世界志保存已经确认的设定',
      body: '历史、地理、社会、科技和超自然规则都写在这里。草稿不会自动当成正式设定，确认后才会交给 AI 参考。',
      hint: '第一次写一份简短的世界概览就够了。',
      pageIndex: 0,
      targetKey: _worldPageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: 'AI 草稿',
      title: 'AI 先写草稿，你来决定要不要用',
      body: '它可以补充世界背景，也可以顺手拟出政权、角色和关系。生成结果先放在草稿里，你可以逐项取舍。',
      hint: '不用 AI 也能完成所有编辑。',
      pageIndex: 0,
      targetKey: _worldAiTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '人物与政权',
      title: '角色和政权都在这里',
      body: '人物、国家、组织和其他行动者都放在这一页。打开详情后，可以指定由你还是某个 AI 模型来扮演。',
      hint: '先建两三个行动者，更容易看懂第一次推演。',
      pageIndex: 1,
      targetKey: _entitiesPageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '关系图',
      title: '关系图表示行动者之间的联系',
      body: '关系有方向，例如领导、盟友、敌对或委任。你可以自己创建，也可以审核 AI 提出的关系草稿。',
      hint: '第一个世界先建三条左右的关系就够了。',
      pageIndex: 1,
      targetKey: _relationTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '阵营与派系',
      title: '阵营单独管理，也可以分层',
      body: '先建顶层阵营，再在下面添加派系。人物和政权可以同时加入多个阵营，不必和实体类型混在一起。',
      hint: '没有派系时只建顶层阵营即可，之后随时可以继续细分。',
      pageIndex: 2,
      targetKey: _factionsPageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '推演',
      title: '从这里创建场景或推进回合',
      body: '人物场景适合谈判、调查和角色扮演；宏观回合适合战争、外交和长期变化。需要你裁定时，推演会停下来。',
      hint: '第一次可以建一个两人场景，只运行一到三个步骤。',
      pageIndex: 3,
      targetKey: _simulationPageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '时间线',
      title: '发生过的事按顺序记在这里',
      body: '已提交的行动、裁定和控制变化都会留下记录。你可以搜索历史，也可以从某个节点创建另一条分支。',
      hint: '草稿不算历史，提交后的事件才会改变世界。',
      pageIndex: 4,
      targetKey: _timelinePageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '控制',
      title: '在这里分配人类或 AI 控制',
      body: '这里能细调每个行动者使用的模型、目标和扮演方式，也能设置预算、主持权和备用模型。',
      hint: '以后忘了怎么操作，可以从“帮助与学习”重新打开本教程。',
      pageIndex: 5,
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
              key: _factionsPageTourKey,
              child: FactionsPage(projectId: widget.projectId),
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
                labelBehavior:
                    NavigationDestinationLabelBehavior.onlyShowSelected,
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
            for (var index = 0; index < destinations.length; index++)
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
