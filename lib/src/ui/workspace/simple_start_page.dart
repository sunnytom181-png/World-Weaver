import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../localization/app_locale.dart';
import '../../state/providers.dart';
import '../motion.dart';

class SimpleStartPage extends ConsumerWidget {
  const SimpleStartPage({
    super.key,
    required this.projectId,
    required this.onOpenLore,
    required this.onOpenCast,
    required this.onOpenPlay,
    required this.onUseAdvancedMode,
  });

  final String projectId;
  final VoidCallback onOpenLore;
  final VoidCallback onOpenCast;
  final VoidCallback onOpenPlay;
  final VoidCallback onUseAdvancedMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId)).value;
    final documents =
        ref.watch(canonDocumentsProvider(projectId)).value ?? const [];
    final entities = ref.watch(entitiesProvider(projectId)).value ?? const [];
    final relations = ref.watch(relationsProvider(projectId)).value ?? const [];
    final backgroundReady =
        (project?.description.trim().isNotEmpty ?? false) ||
        documents.any((document) => document.body.trim().length > 40);
    final castReady = entities.length >= 2;
    final completed = [
      backgroundReady,
      castReady,
      castReady,
    ].where((value) => value).length;
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          '从这里开始',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 6),
                        AppText(
                          '三步建好第一个可玩的世界。每一步都可以先写一点，以后再慢慢补。',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Chip(
                    avatar: const Icon(Icons.auto_awesome_outlined, size: 18),
                    label: const AppText('简化模式'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Semantics(
                label: appText(context, '入门进度：已完成 $completed / 3 步'),
                child: LinearProgressIndicator(
                  value: completed / 3,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stacked = constraints.maxWidth < 820;
                  final cards = [
                    _StepCard(
                      number: 1,
                      icon: Icons.menu_book_outlined,
                      title: '写下世界背景',
                      body: backgroundReady
                          ? '已经有了可以继续使用的背景。你仍可以让 AI 补充，或亲自修改。'
                          : '写一段时代、地点和主要矛盾；一句话也能开始。',
                      detail: '${documents.length} 份设定文档',
                      complete: backgroundReady,
                      actionLabel: '补充世界设定',
                      onPressed: onOpenLore,
                    ),
                    _StepCard(
                      number: 2,
                      icon: Icons.people_alt_outlined,
                      title: '准备主要角色',
                      body: castReady
                          ? '角色数量足够开始第一场文游，也可以继续补充关系。'
                          : '先建两名人物或政权，之后再补阵营与复杂关系。',
                      detail:
                          '${entities.length} 个角色或政权 · ${relations.length} 条关系',
                      complete: castReady,
                      actionLabel: '创建人物或政权',
                      onPressed: onOpenCast,
                    ),
                    _StepCard(
                      number: 3,
                      icon: Icons.play_circle_outline,
                      title: '开始第一场文游',
                      body: castReady
                          ? '基础已经齐了。创建一个人物场景，看看各方会怎么行动。'
                          : '至少准备两名行动者后，就可以开始人物场景。',
                      detail: castReady
                          ? '可以开始'
                          : '还差 ${2 - entities.length} 名行动者',
                      complete: castReady,
                      actionLabel: '开始文游',
                      onPressed: castReady ? onOpenPlay : onOpenCast,
                    ),
                  ];
                  if (stacked) {
                    return Column(
                      children: [
                        for (var index = 0; index < cards.length; index++) ...[
                          cards[index],
                          if (index != cards.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var index = 0; index < cards.length; index++) ...[
                        Expanded(child: cards[index]),
                        if (index != cards.length - 1)
                          const SizedBox(width: 12),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(Icons.tune_outlined, color: colors.primary),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              '需要阵营、时间线或模型席位？',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            SizedBox(height: 3),
                            AppText('切到完整模式即可继续细调；现有内容不会改变。'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: onUseAdvancedMode,
                        child: const AppText('切换完整模式'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
    required this.detail,
    required this.complete,
    required this.actionLabel,
    required this.onPressed,
  });

  final int number;
  final IconData icon;
  final String title;
  final String body;
  final String detail;
  final bool complete;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PressableScale(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: complete
                          ? colors.primaryContainer
                          : colors.surfaceContainerHighest,
                      foregroundColor: complete
                          ? colors.onPrimaryContainer
                          : colors.onSurfaceVariant,
                      child: Icon(complete ? Icons.check : icon, size: 20),
                    ),
                    const Spacer(),
                    AppText(
                      '第 $number 步',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AppText(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                AppText(body, style: TextStyle(color: colors.onSurfaceVariant)),
                const SizedBox(height: 18),
                AppText(
                  detail,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: AppText(
                        actionLabel,
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward, size: 18, color: colors.primary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
