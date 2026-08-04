import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models.dart';
import '../../domain/appearance.dart';
import '../../localization/app_locale.dart';
import '../../state/providers.dart';
import '../motion.dart';
import '../app_theme.dart';
import '../world_weaver_theme.dart';
import '../project_transfer.dart';
import '../themed_surfaces.dart';
import '../workspace_guided_tour.dart';
import 'creation_hub_page.dart';
import 'control_page.dart';
import 'entities_page.dart';
import 'immersive_page.dart';
import 'simulation_hub_page.dart';
import 'simulation_page.dart';
import 'social_page.dart';
import 'world_page.dart';
import 'world_home_page.dart';
import 'workspace_destination.dart';
import 'workspace_mode.dart';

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
  var _destinationId = WorkspaceDestinationId.home;
  var _creationIndex = 0;
  var _simulationIndex = 0;
  var _tourStep = 0;
  var _tourActive = false;
  var _tourSimple = false;
  List<WorkspaceTourStep> _activeTourSteps = const [];
  final _navigationTourKey = GlobalKey();
  final _simpleStartTourKey = GlobalKey();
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
    unawaited(_restoreWorkspaceLocation());
    if (widget.startTutorial) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showOnboarding());
    }
  }

  static const _advancedDestinations = [
    _Destination(
      WorkspaceDestinationId.home,
      '首页',
      '世界首页',
      Icons.home_outlined,
      Icons.home,
    ),
    _Destination(
      WorkspaceDestinationId.create,
      '创作',
      '世界创作',
      Icons.auto_stories_outlined,
      Icons.auto_stories,
    ),
    _Destination(
      WorkspaceDestinationId.simulate,
      '推演',
      '推演与时间线',
      Icons.play_circle_outline,
      Icons.play_circle,
    ),
    _Destination(
      WorkspaceDestinationId.communication,
      '通讯',
      '场外通讯',
      Icons.forum_outlined,
      Icons.forum,
    ),
    _Destination(
      WorkspaceDestinationId.more,
      '更多',
      '规则与控制',
      Icons.tune_outlined,
      Icons.tune,
    ),
  ];

  static const _simpleDestinations = [
    _Destination(
      WorkspaceDestinationId.home,
      '开始',
      '从这里开始',
      Icons.explore_outlined,
      Icons.explore,
    ),
    _Destination(
      WorkspaceDestinationId.simpleLore,
      '设定',
      '世界设定',
      Icons.menu_book_outlined,
      Icons.menu_book,
    ),
    _Destination(
      WorkspaceDestinationId.simpleCast,
      '角色',
      '角色与政权',
      Icons.people_outline,
      Icons.people,
    ),
    _Destination(
      WorkspaceDestinationId.simplePlay,
      '文游',
      '开始文游',
      Icons.play_circle_outline,
      Icons.play_circle,
    ),
  ];

  List<WorkspaceTourStep> get _advancedTourSteps => [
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
      title: '从这里推进一个回合',
      body: '每回合先收集参演者行动，再由你审核、补充主持判词并统一结算。需要商讨的交易或谈判会先等待另一方回复。',
      hint: '第一次可让每名 AI 先提交一项行动，熟悉流程后再增加到三至五项。',
      pageIndex: 3,
      targetKey: _simulationPageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '时间线',
      title: '发生过的事按顺序记在这里',
      body: '已提交的行动、裁定和控制变化都会留下记录。你可以搜索历史，也可以从某个节点创建另一条分支。',
      hint: '草稿不算历史，提交后的事件才会改变世界。',
      pageIndex: 5,
      targetKey: _timelinePageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '控制',
      title: '在这里分配人类或 AI 控制',
      body: '这里能细调每个行动者使用的模型、目标和扮演方式，也能设置预算、主持权和备用模型。',
      hint: '以后忘了怎么操作，可以从“帮助与学习”重新打开本教程。',
      pageIndex: 6,
      targetKey: _controlPageTourKey,
    ),
  ];

  List<WorkspaceTourStep> get _simpleTourSteps => [
    WorkspaceTourStep(
      eyebrow: '简化模式',
      title: '先从三步清单开始',
      body: '这里会告诉你还缺什么：先写背景，再准备两名行动者，然后开始第一场文游。',
      hint: '简化模式只收起高级入口，不会删掉任何世界内容。',
      pageIndex: 0,
      targetKey: _simpleStartTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '世界设定',
      title: '写一点就能开始',
      body: '世界名称和创建时的一句话背景已经会交给 AI。你可以继续补充，也可以直接让 AI 生成待审核草稿。',
      hint: '第一次只要交代时代、地点和主要矛盾。',
      pageIndex: 1,
      targetKey: _worldPageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '角色与政权',
      title: '先准备两名行动者',
      body: '人物、国家和组织都在这里。你可以亲自创建，也可以让 AI 提出草稿，再决定哪些要加入世界。',
      hint: '关系图是可选的；不知道怎么填时可以先跳过。',
      pageIndex: 2,
      targetKey: _entitiesPageTourKey,
    ),
    WorkspaceTourStep(
      eyebrow: '开始文游',
      title: '开始第一个回合',
      body: '让参演者提交行动，逐项审核后请 AI 起草判词，再由你确认结算。中途离开时，行动和裁定草稿都会保留。',
      hint: '想管理阵营、时间线或模型席位时，随时切到完整模式。',
      pageIndex: 3,
      targetKey: _simulationPageTourKey,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final appearance = ref.watch(
      effectiveProjectAppearanceProvider(widget.projectId),
    );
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
    final workspaceMode = WorkspaceMode.fromSettings(settings);
    final destinations = immersive
        ? const [
            _Destination(
              WorkspaceDestinationId.immersiveIdentity,
              '沉浸身份',
              '沉浸身份',
              Icons.theater_comedy_outlined,
              Icons.theater_comedy,
            ),
            _Destination(
              WorkspaceDestinationId.communication,
              '通讯',
              '场外通讯',
              Icons.forum_outlined,
              Icons.forum,
            ),
          ]
        : workspaceMode == WorkspaceMode.simple
        ? _simpleDestinations
        : _advancedDestinations;
    final pages = immersive
        ? [
            ImmersivePage(
              projectId: widget.projectId,
              entityId: immersiveEntityId,
              onOpenCommunication: () => setState(() {
                _destinationId = WorkspaceDestinationId.communication;
              }),
            ),
            SocialPage(
              projectId: widget.projectId,
              viewerId: immersiveEntityId,
            ),
          ]
        : workspaceMode == WorkspaceMode.simple
        ? [
            KeyedSubtree(
              key: _simpleStartTourKey,
              child: WorldHomePage(
                projectId: widget.projectId,
                onNavigate: (destination) {
                  final simpleDestination = switch (destination) {
                    WorkspaceDestinationId.simulate =>
                      WorkspaceDestinationId.simplePlay,
                    WorkspaceDestinationId.create =>
                      WorkspaceDestinationId.simpleLore,
                    _ => destination,
                  };
                  final index = _simpleDestinations.indexWhere(
                    (item) => item.id == simpleDestination,
                  );
                  if (index >= 0) {
                    setState(() {
                      _destinationId = simpleDestination;
                    });
                  }
                },
                onOpenCreateTab: (tab) => setState(() {
                  _destinationId = tab == 1
                      ? WorkspaceDestinationId.simpleCast
                      : WorkspaceDestinationId.simpleLore;
                }),
                onUseAdvancedMode: () =>
                    _setWorkspaceMode(WorkspaceMode.advanced),
              ),
            ),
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
          ]
        : [
            WorldHomePage(
              projectId: widget.projectId,
              onNavigate: (destination) {
                setState(() {
                  _destinationId = destination;
                });
                unawaited(_saveWorkspaceLocation());
              },
              onOpenCreateTab: (tab) {
                setState(() {
                  _creationIndex = tab;
                  _destinationId = WorkspaceDestinationId.create;
                });
                unawaited(_saveWorkspaceLocation());
              },
              onUseAdvancedMode: () => setState(() {
                _destinationId = WorkspaceDestinationId.create;
              }),
            ),
            CreationHubPage(
              projectId: widget.projectId,
              selectedIndex: _creationIndex,
              onSelected: (value) {
                setState(() => _creationIndex = value);
                unawaited(_saveWorkspaceLocation());
              },
              worldPageKey: _worldPageTourKey,
              worldAiTargetKey: _worldAiTourKey,
              entitiesPageKey: _entitiesPageTourKey,
              relationTargetKey: _relationTourKey,
              factionsPageKey: _factionsPageTourKey,
            ),
            SimulationHubPage(
              projectId: widget.projectId,
              selectedIndex: _simulationIndex,
              onSelected: (value) {
                setState(() => _simulationIndex = value);
                unawaited(_saveWorkspaceLocation());
              },
              simulationPageKey: _simulationPageTourKey,
              timelinePageKey: _timelinePageTourKey,
            ),
            SocialPage(projectId: widget.projectId),
            KeyedSubtree(
              key: _controlPageTourKey,
              child: ControlPage(
                projectId: widget.projectId,
                onOpenTutorial: _showOnboarding,
              ),
            ),
          ];
    final stableIndex = destinations.indexWhere(
      (destination) => destination.id == _destinationId,
    );
    final selectedIndex = stableIndex >= 0 && stableIndex < pages.length
        ? stableIndex
        : 0;
    final activeOperations =
        ref.watch(activeModelOperationsProvider).value ?? const [];
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    void selectDestination(int value) {
      if (value == selectedIndex) return;
      setState(() {
        _destinationId = destinations[value].id;
      });
      unawaited(_saveWorkspaceLocation());
    }

    final workspace = Scaffold(
      body: WWThemedBackdrop(
        child: SafeArea(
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
                            message: appText(context, destination.label),
                            child: Icon(destination.icon),
                          ),
                          selectedIcon: Tooltip(
                            message: appText(context, destination.label),
                            child: Icon(destination.selectedIcon),
                          ),
                          label: AppText(destination.label),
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
                    const WWThemeEdge(),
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
                      workspaceMode: immersive ? null : workspaceMode,
                      onBack: () => context.go('/'),
                      onModeChanged: immersive ? null : _setWorkspaceMode,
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
                                SnackBar(
                                  content: AppText('已请求取消 $count 个模型操作。'),
                                ),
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
                    Divider(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    Expanded(
                      child: _DestinationReveal(
                        destination: destinations[selectedIndex].id,
                        profile: appearance,
                        child: IndexedStack(
                          index: selectedIndex,
                          children: pages,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
                      label: appText(context, destination.label),
                    ),
                ],
              ),
            ),
    );
    Widget themedChild = workspace;
    final steps = _activeTourSteps;
    if (_tourActive && !immersive && steps.isNotEmpty) {
      themedChild = Stack(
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
    final brightness = WorldWeaverThemeFactory.resolveBrightness(
      appearance,
      MediaQuery.platformBrightnessOf(context),
    );
    return WorldWeaverThemeScope(
      profile: appearance,
      child: AnimatedTheme(
        data: AppTheme.build(appearance, brightness),
        duration: _themeTransitionDuration(appearance),
        curve: AppMotion.easeOut,
        child: themedChild,
      ),
    );
  }

  Duration _themeTransitionDuration(AppearanceProfile appearance) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion || appearance.motionLevel == MotionLevel.off) {
      return Duration.zero;
    }
    return appearance.motionLevel == MotionLevel.showcase
        ? AppMotion.deliberate
        : AppMotion.standard;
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
        const SnackBar(content: AppText('界面导览需要创作者视角；请先返回创作者视角后再开始。')),
      );
      return;
    }
    final workspaceMode = WorkspaceMode.fromSettings(settings);
    final steps = workspaceMode == WorkspaceMode.simple
        ? _simpleTourSteps
        : _advancedTourSteps;
    setState(() {
      _tourStep = 0;
      _activeTourSteps = steps;
      _tourSimple = workspaceMode == WorkspaceMode.simple;
      _applyTourDestination(0);
      _tourActive = true;
    });
  }

  void _moveTourTo(int step) {
    setState(() {
      _tourStep = step;
      _applyTourDestination(step);
    });
  }

  void _applyTourDestination(int step) {
    if (_tourSimple) {
      final pageIndex = _activeTourSteps[step].pageIndex.clamp(
        0,
        _simpleDestinations.length - 1,
      );
      _destinationId = _simpleDestinations[pageIndex].id;
      return;
    }
    final destination = switch (step) {
      0 => WorkspaceDestinationId.home,
      1 || 2 || 3 || 4 || 5 => WorkspaceDestinationId.create,
      6 || 7 => WorkspaceDestinationId.simulate,
      _ => WorkspaceDestinationId.more,
    };
    _destinationId = destination;
    if (step == 1 || step == 2) _creationIndex = 0;
    if (step == 3 || step == 4) _creationIndex = 1;
    if (step == 5) _creationIndex = 2;
    if (step == 6) _simulationIndex = 0;
    if (step == 7) _simulationIndex = 1;
  }

  void _exitTour() {
    setState(() => _tourActive = false);
  }

  void _finishTour() {
    setState(() {
      _tourActive = false;
      _destinationId = WorkspaceDestinationId.home;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: AppText('界面导览完成。现在可以开始创建世界了。')));
  }

  Future<void> _setWorkspaceMode(WorkspaceMode mode) async {
    final project = await ref
        .read(databaseProvider)
        .findProject(widget.projectId);
    if (project == null) return;
    final settings = decodeJsonMap(project.settingsJson);
    if (WorkspaceMode.fromSettings(settings) == mode) return;
    final nextSettings = Map<String, Object?>.from(settings)
      ..['workspaceMode'] = mode.name;
    await ref
        .read(databaseProvider)
        .updateProjectSettings(
          projectId: widget.projectId,
          settings: nextSettings,
        );
    if (!mounted) return;
    setState(() {
      _destinationId = WorkspaceDestinationId.home;
      _tourActive = false;
      _activeTourSteps = const [];
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppText(
          mode == WorkspaceMode.simple
              ? '已切换到简化模式。世界数据没有改变。'
              : '已切换到完整模式。全部高级工具已经显示。',
        ),
      ),
    );
  }

  Future<void> _restoreWorkspaceLocation() async {
    final draft = await ref
        .read(databaseProvider)
        .loadWorkspaceDraft(
          projectId: widget.projectId,
          surface: 'workspace_location',
          contextKey: 'main',
        );
    if (!mounted || draft == null) return;
    final payload = decodeJsonMap(draft.payloadJson);
    setState(() {
      _destinationId = workspaceDestinationByName(payload['destination']);
      _creationIndex = ((payload['creationTab'] as num?)?.toInt() ?? 0).clamp(
        0,
        CreationHubPage.labels.length - 1,
      );
      _simulationIndex = ((payload['simulationTab'] as num?)?.toInt() ?? 0)
          .clamp(0, 2);
    });
  }

  Future<void> _saveWorkspaceLocation() {
    return ref
        .read(databaseProvider)
        .saveWorkspaceDraft(
          projectId: widget.projectId,
          surface: 'workspace_location',
          contextKey: 'main',
          status: 'navigation',
          payload: {
            'destination': _destinationId.name,
            'creationTab': _creationIndex,
            'simulationTab': _simulationIndex,
          },
        );
  }
}

class _DestinationReveal extends StatefulWidget {
  const _DestinationReveal({
    required this.destination,
    required this.profile,
    required this.child,
  });

  final WorkspaceDestinationId destination;
  final AppearanceProfile profile;
  final Widget child;

  @override
  State<_DestinationReveal> createState() => _DestinationRevealState();
}

class _DestinationRevealState extends State<_DestinationReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(covariant _DestinationReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.destination != widget.destination) {
      _play();
    }
  }

  void _play() {
    final disabled = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disabled || widget.profile.motionLevel == MotionLevel.off) {
      _controller.value = 1;
      return;
    }
    _controller.duration = switch (widget.profile.motionLevel) {
      MotionLevel.off => Duration.zero,
      MotionLevel.subtle => const Duration(milliseconds: 140),
      MotionLevel.standard => const Duration(milliseconds: 260),
      MotionLevel.showcase => const Duration(milliseconds: 360),
    };
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final value = CurvedAnimation(
            parent: _controller,
            curve: AppMotion.easeOut,
          ).value;
          final transformed = switch (widget.profile.themeId) {
            WorldWeaverThemeId.atlasParchment => Transform.translate(
              offset: Offset(0, (1 - value) * 9),
              child: child,
            ),
            WorldWeaverThemeId.midnightChronicle => Transform.scale(
              scale: 0.988 + value * 0.012,
              alignment: Alignment.center,
              child: child,
            ),
            WorldWeaverThemeId.kineticEditorial => Transform.translate(
              offset: Offset((1 - value) * 22, 0),
              child: child,
            ),
            WorldWeaverThemeId.illuminatedCodex => Transform.translate(
              offset: Offset(0, (1 - value) * 6),
              child: child,
            ),
          };
          return Opacity(opacity: 0.72 + value * 0.28, child: transformed);
        },
      ),
    );
  }
}

class _WorkspaceLocationBar extends StatelessWidget {
  const _WorkspaceLocationBar({
    required this.projectName,
    required this.sectionName,
    required this.compact,
    required this.showSearch,
    required this.activeOperationCount,
    required this.workspaceMode,
    required this.onBack,
    required this.onModeChanged,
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
  final WorkspaceMode? workspaceMode;
  final VoidCallback onBack;
  final ValueChanged<WorkspaceMode>? onModeChanged;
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
          AppText(
            projectName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 1),
          AppText(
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
            tooltip: appText(context, '返回项目列表'),
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(width: 4),
          title,
          if (workspaceMode != null && onModeChanged != null) ...[
            const SizedBox(width: 10),
            if (!compact)
              SegmentedButton<WorkspaceMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: WorkspaceMode.simple,
                    icon: Icon(Icons.auto_awesome_outlined, size: 18),
                    label: AppText('简化'),
                  ),
                  ButtonSegment(
                    value: WorkspaceMode.advanced,
                    icon: Icon(Icons.tune_outlined, size: 18),
                    label: AppText('完整'),
                  ),
                ],
                selected: {workspaceMode!},
                onSelectionChanged: (selection) {
                  onModeChanged!(selection.first);
                },
              )
            else
              PopupMenuButton<WorkspaceMode>(
                tooltip: appText(context, '切换工作模式'),
                icon: Icon(
                  workspaceMode == WorkspaceMode.simple
                      ? Icons.auto_awesome_outlined
                      : Icons.tune_outlined,
                ),
                onSelected: onModeChanged,
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: WorkspaceMode.simple,
                    child: AppText('简化模式'),
                  ),
                  PopupMenuItem(
                    value: WorkspaceMode.advanced,
                    child: AppText('完整模式'),
                  ),
                ],
              ),
          ],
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
                      const Expanded(child: AppText('搜索或运行命令…')),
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
                          child: AppText(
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
              tooltip: appText(context, '返回创作者视角'),
              onPressed: onLeaveImmersive,
              icon: const Icon(Icons.visibility_outlined),
            ),
          if (onExport != null)
            IconButton(
              tooltip: appText(context, '加密导出 .worldsim'),
              onPressed: onExport,
              icon: const Icon(Icons.ios_share_outlined),
            ),
          IconButton(
            tooltip: appText(
              context,
              activeOperationCount == 0
                  ? '当前没有模型请求'
                  : '取消全部模型请求（$activeOperationCount）',
            ),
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
      title: const AppText('快速前往'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: appText(context, '搜索世界、实体或命令…'),
              ),
            ),
            const SizedBox(height: 12),
            for (var index = 0; index < destinations.length; index++)
              ListTile(
                selected: index == selectedIndex,
                leading: Icon(destinations[index].icon),
                title: AppText(destinations[index].sectionLabel),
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
    this.id,
    this.label,
    this.sectionLabel,
    this.icon,
    this.selectedIcon,
  );

  final WorkspaceDestinationId id;
  final String label;
  final String sectionLabel;
  final IconData icon;
  final IconData selectedIcon;
}
