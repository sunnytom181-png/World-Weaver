import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../state/providers.dart';
import 'model_provider_settings_dialog.dart';
import 'project_transfer.dart';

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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('界面导览会在真实工作台中进行；请先创建一个世界。')));
      await _create(context, ref);
      return;
    }
    context.go('/world/${projects.first.id}?tutorial=1');
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('创建空白世界'),
        scrollable: true,
        content: Form(
          key: formKey,
          child: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: '世界名称',
                    hintText: '例如：群星坠落之后',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? '请输入世界名称' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: '一句话构想（可留空）',
                    hintText: '这里只是起点，之后可让 AI 辅助展开。',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('创建世界'),
          ),
        ],
      ),
    );
    final name = nameController.text.trim();
    final description = descriptionController.text.trim();
    nameController.dispose();
    descriptionController.dispose();
    if (result != true || !context.mounted) return;
    final projectId = await ref
        .read(databaseProvider)
        .createProject(name: name, description: description);
    if (context.mounted) context.go('/world/$projectId?tutorial=1');
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final projectId = await ProjectTransfer.importProject(context, ref);
    if (projectId != null && context.mounted) {
      context.go('/world/$projectId');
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
                  Text('世界织机', style: Theme.of(context).textTheme.titleLarge),
                  const Spacer(),
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(3),
                    child: FilledButton.tonalIcon(
                      onPressed: onSettings,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.settings_outlined),
                      label: const Text('设置'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 46),
              Text(
                '创造一个世界，\n让其中的意志开始行动。',
                style: Theme.of(context).textTheme.displaySmall,
                semanticsLabel: '创造一个世界，让其中的意志开始行动。',
              ),
              const SizedBox(height: 18),
              Text(
                '从空白设定开始，把人物、组织或国家交给不同 AI。'
                '你可以观察、裁定，也可以随时亲自接管。',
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
                      label: const Text('新建空白世界'),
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
                      label: const Text('导入 .worldsim'),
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
                      label: const Text('新手教程'),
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
  });

  final String name;
  final String description;
  final DateTime updatedAt;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final descriptionLabel = description.isEmpty ? '一个尚待书写的世界。' : description;
    final updatedLabel =
        '更新于 ${DateFormat('MM月dd日 HH:mm').format(updatedAt.toLocal())}';
    return Semantics(
      button: true,
      label: '打开世界：$name。$descriptionLabel。$updatedLabel',
      hint: '按回车键打开世界工作台',
      child: ExcludeSemantics(
        child: Card(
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
                      Icon(Icons.arrow_outward, color: colors.onSurfaceVariant),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    descriptionLabel,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    updatedLabel,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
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
                  child: Text(
                    '三步开始',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '不用先配置模型。先把世界骨架搭起来，之后再逐个启用 AI 席位。',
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
                      label: const Text('创建第一个世界'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onTutorial,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.school_outlined),
                      label: const Text('先看完整教程'),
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
              child: Text('$number'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(body, style: TextStyle(color: colors.onSurfaceVariant)),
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
              const Text('暂时无法读取本地项目。数据没有被删除，请重试。'),
              FilledButton.tonalIcon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('重新读取'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
