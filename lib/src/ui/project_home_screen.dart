import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../localization/app_locale.dart';
import '../domain/models.dart';
import '../state/providers.dart';
import 'model_provider_settings_dialog.dart';
import 'project_transfer.dart';
import 'workspace/workspace_mode.dart';

class ProjectHomeScreen extends ConsumerWidget {
  const ProjectHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _Hero(
                onCreate: () => _create(context, ref),
                onImport: () => _import(context, ref),
                onTutorial: () => _startTutorial(context, ref),
                onSettings: () => showDialog<void>(
                  context: context,
                  builder: (context) => ModelProviderSettingsDialog(
                    onStartTutorial: () => _startTutorial(context, ref),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 48),
              sliver: projects.when(
                data: (items) {
                  if (items.isEmpty) {
                    return SliverToBoxAdapter(
                      child: _EmptyState(
                        onCreate: () => _create(context, ref),
                        onTutorial: () => _startTutorial(context, ref),
                      ),
                    );
                  }
                  return SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 420,
                      mainAxisExtent: 220 + ((textScale - 1).clamp(0, 2) * 72),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final project = items[index];
                      return _ProjectCard(
                        name: project.name,
                        description: project.description,
                        updatedAt: project.updatedAt,
                        onOpen: () => context.go('/world/${project.id}'),
                        onDelete: () => _deleteProject(
                          context,
                          ref,
                          projectId: project.id,
                          projectName: project.name,
                        ),
                      );
                    },
                  );
                },
                loading: () => SliverToBoxAdapter(
                  child: Semantics(
                    liveRegion: true,
                    label: '正在读取本地世界',
                    child: const Center(
                      child: Padding(
                        padding: EdgeInsets.all(48),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),
                ),
                error: (error, stackTrace) => SliverToBoxAdapter(
                  child: _ErrorCard(
                    onRetry: () => ref.invalidate(projectsProvider),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startTutorial(BuildContext context, WidgetRef ref) async {
    final cachedProjects = ref.read(projectsProvider).value;
    final projects =
        cachedProjects ??
        await ref.read(databaseProvider).watchProjects().first;
    if (!context.mounted) return;
    if (projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('界面导览会在真实工作台中进行；请先创建一个世界。')),
      );
      await _create(context, ref);
      return;
    }
    context.go('/world/${projects.first.id}?tutorial=1');
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var workspaceMode = WorkspaceMode.simple;
    var gameType = GameType.strategy;
    var narrativeDensity = NarrativeDensity.concise;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const AppText('创建空白世界'),
          scrollable: true,
          content: Form(
            key: formKey,
            child: SizedBox(
              width: 520,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: nameController,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: appText(context, '世界名称'),
                      hintText: appText(context, '例如：群星坠落之后'),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? appText(context, '请输入世界名称')
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: descriptionController,
                    minLines: 3,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: appText(context, '一句话构想（可留空）'),
                      hintText: appText(context, '先写最重要的一点，细节可以以后再补。'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const AppText(
                    '选择文游类型',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<GameType>(
                    segments: const [
                      ButtonSegment(
                        value: GameType.strategy,
                        icon: Icon(Icons.account_balance_outlined),
                        label: AppText('国策本'),
                      ),
                      ButtonSegment(
                        value: GameType.character,
                        icon: Icon(Icons.person_outline),
                        label: AppText('个人本'),
                      ),
                    ],
                    selected: {gameType},
                    onSelectionChanged: (selection) {
                      setDialogState(() => gameType = selection.first);
                    },
                  ),
                  const SizedBox(height: 8),
                  AppText(
                    gameType == GameType.strategy
                        ? '以国家、政权和大型组织为主要参演者，人物通常作为领袖或 NPC。'
                        : '以人物角色为主要参演者，国家和大型势力通常作为世界背景力量。',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const AppText(
                    'AI 文本长度',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<NarrativeDensity>(
                    segments: const [
                      ButtonSegment(
                        value: NarrativeDensity.concise,
                        icon: Icon(Icons.short_text),
                        label: AppText('精简'),
                      ),
                      ButtonSegment(
                        value: NarrativeDensity.immersive,
                        icon: Icon(Icons.auto_stories_outlined),
                        label: AppText('沉浸'),
                      ),
                    ],
                    selected: {narrativeDensity},
                    onSelectionChanged: (selection) {
                      setDialogState(() => narrativeDensity = selection.first);
                    },
                  ),
                  const SizedBox(height: 8),
                  AppText(
                    narrativeDensity == NarrativeDensity.immersive
                        ? '行动约 1000–1400 字，判词约 1200–1800 字；重点资料约 5000–8000 字，等待更久且更耗 Token。'
                        : '行动和判词保持短小，适合快速推演和节省 Token。',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const AppText(
                    '选择工作方式',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<WorkspaceMode>(
                    segments: const [
                      ButtonSegment(
                        value: WorkspaceMode.simple,
                        icon: Icon(Icons.auto_awesome_outlined),
                        label: AppText('简化模式'),
                      ),
                      ButtonSegment(
                        value: WorkspaceMode.advanced,
                        icon: Icon(Icons.tune_outlined),
                        label: AppText('完整模式'),
                      ),
                    ],
                    selected: {workspaceMode},
                    onSelectionChanged: (selection) {
                      setDialogState(() => workspaceMode = selection.first);
                    },
                  ),
                  const SizedBox(height: 8),
                  AppText(
                    workspaceMode == WorkspaceMode.simple
                        ? '适合第一次接触文游：只保留设定、角色和开始文游的主流程。'
                        : '显示阵营、时间线、模型席位、主持权和全部高级工具。',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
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
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const AppText('创建世界'),
            ),
          ],
        ),
      ),
    );
    final name = nameController.text.trim();
    final description = descriptionController.text.trim();
    nameController.dispose();
    descriptionController.dispose();
    if (result != true || !context.mounted) return;
    final projectId = await ref
        .read(databaseProvider)
        .createProject(
          name: name,
          description: description,
          workspaceMode: workspaceMode.name,
          contentLanguage: AppLocaleScope.of(context).language.code,
          gameType: gameType,
          narrativeDensity: narrativeDensity,
        );
    if (context.mounted) context.go('/world/$projectId?tutorial=1');
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final projectId = await ProjectTransfer.importProject(context, ref);
    if (projectId != null && context.mounted) {
      context.go('/world/$projectId');
    }
  }

  Future<void> _deleteProject(
    BuildContext context,
    WidgetRef ref, {
    required String projectId,
    required String projectName,
  }) async {
    final firstConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        icon: Icon(
          Icons.delete_forever_outlined,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: AppText('删除“$projectName”？'),
        content: const AppText(
          '这个世界的设定、人物、阵营、关系、时间线、分支、推演记录和附件'
          '都会从本机永久删除。\n\n'
          '模型服务和 API 密钥是全局设置，不会被删除。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const AppText('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const AppText('继续删除'),
          ),
        ],
      ),
    );
    if (firstConfirmed != true || !context.mounted) return;

    var matches = false;
    final secondConfirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          title: const AppText('最后确认'),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText('请输入世界名称“$projectName”以确认删除。'),
                const SizedBox(height: 14),
                TextField(
                  autofocus: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (value) {
                    setDialogState(() => matches = value.trim() == projectName);
                  },
                  decoration: InputDecoration(
                    labelText: appText(context, '世界名称'),
                    helperText: appText(context, '名称必须完全一致。'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AppText('返回'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: matches
                  ? () => Navigator.pop(dialogContext, true)
                  : null,
              child: const AppText('永久删除'),
            ),
          ],
        ),
      ),
    );
    if (secondConfirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      final deleted = await ref.read(databaseProvider).deleteProject(projectId);
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: AppText(deleted ? '“$projectName”已从本机删除。' : '这个世界已经不存在。'),
        ),
      );
    } on Object catch (error) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: AppText('删除失败：$error'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.onCreate,
    required this.onImport,
    required this.onTutorial,
    required this.onSettings,
  });

  final VoidCallback onCreate;
  final VoidCallback onImport;
  final VoidCallback onTutorial;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(Icons.hub_outlined, color: colors.onPrimary),
                  ),
                  const SizedBox(width: 12),
                  AppText(
                    '世界织机',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(3),
                    child: FilledButton.tonalIcon(
                      onPressed: onSettings,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.settings_outlined),
                      label: const AppText('设置'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 46),
              AppText(
                '写下世界设定，\n看看其中的人会怎么做。',
                style: Theme.of(context).textTheme.displaySmall,
                semanticsLabel: appText(context, '写下世界设定，看看其中的人会怎么做。'),
              ),
              const SizedBox(height: 18),
              AppText(
                '人物、组织和国家可以由不同模型扮演。'
                '你负责确认设定，需要时也能亲自接管。',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 26),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(1),
                    child: FilledButton.icon(
                      onPressed: onCreate,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.add),
                      label: const AppText('新建空白世界'),
                    ),
                  ),
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(2),
                    child: OutlinedButton.icon(
                      onPressed: onImport,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.file_open_outlined),
                      label: const AppText('导入 .worldsim'),
                    ),
                  ),
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(4),
                    child: TextButton.icon(
                      onPressed: onTutorial,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.school_outlined),
                      label: const AppText('新手教程'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.name,
    required this.description,
    required this.updatedAt,
    required this.onOpen,
    required this.onDelete,
  });

  final String name;
  final String description;
  final DateTime updatedAt;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final descriptionLabel = description.isEmpty ? '还没有填写简介。' : description;
    final english =
        AppLocaleScope.maybeOf(context)?.language == AppLanguage.english;
    final updatedLabel = english
        ? 'Updated ${DateFormat('MMM d, HH:mm', 'en').format(updatedAt.toLocal())}'
        : '更新于 ${DateFormat('MM月dd日 HH:mm').format(updatedAt.toLocal())}';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.public, color: colors.primary),
                  const Spacer(),
                  PopupMenuButton<String>(
                    tooltip: appText(context, '更多世界操作'),
                    onSelected: (value) {
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, color: colors.error),
                            const SizedBox(width: 10),
                            AppText(
                              '删除世界',
                              style: TextStyle(color: colors.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              AppText(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              AppText(
                descriptionLabel,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              AppText(
                updatedLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate, required this.onTutorial});

  final VoidCallback onCreate;
  final VoidCallback onTutorial;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stacked =
                constraints.maxWidth < 760 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.35;
            const steps = [
              _GuideStep(
                number: 1,
                title: '写下一句话',
                body: '先创建空白世界；题材、时代和尺度都不受限制。',
              ),
              _GuideStep(
                number: 2,
                title: '补充设定与实体',
                body: '建立人物、组织、国家和规则，再决定哪些交给 AI。',
              ),
              _GuideStep(
                number: 3,
                title: '开始推演',
                body: '运行场景或回合；需要时可随时暂停、裁定或亲自接管。',
              ),
            ];
            final guide = stacked
                ? Column(
                    children: [
                      for (final step in steps) ...[step, SizedBox(height: 16)],
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var index = 0; index < steps.length; index++) ...[
                        Expanded(child: steps[index]),
                        if (index < steps.length - 1) SizedBox(width: 20),
                      ],
                    ],
                  );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: AppText(
                    '三步开始',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 6),
                AppText(
                  '可以先不配置模型。把基本设定写好后，再决定哪些角色交给 AI。',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                guide,
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: onCreate,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.add),
                      label: const AppText('创建第一个世界'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onTutorial,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.school_outlined),
                      label: const AppText('先看完整教程'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.number,
    required this.title,
    required this.body,
  });

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: '第 $number 步，$title。$body',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              child: AppText('$number'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    body,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Icon(Icons.error_outline),
              const AppText('暂时无法读取本地项目。数据没有被删除，请重试。'),
              FilledButton.tonalIcon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const AppText('重新读取'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
