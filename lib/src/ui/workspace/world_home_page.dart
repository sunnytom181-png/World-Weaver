import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../domain/appearance.dart';
import '../../domain/models.dart';
import '../../localization/app_locale.dart';
import '../../state/providers.dart';
import '../motion.dart';
import '../visual_asset_dialog.dart';
import '../world_weaver_theme.dart';
import 'workspace_destination.dart';
import 'world_content.dart';

class WorldHomePage extends ConsumerWidget {
  const WorldHomePage({
    super.key,
    required this.projectId,
    required this.onNavigate,
    required this.onOpenCreateTab,
    required this.onUseAdvancedMode,
  });

  final String projectId;
  final ValueChanged<WorkspaceDestinationId> onNavigate;
  final ValueChanged<int> onOpenCreateTab;
  final VoidCallback onUseAdvancedMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId)).value;
    final documents =
        ref.watch(canonDocumentsProvider(projectId)).value ?? const [];
    final entities = ref.watch(entitiesProvider(projectId)).value ?? const [];
    final relations = ref.watch(relationsProvider(projectId)).value ?? const [];
    final rules = ref.watch(rulesProvider(projectId)).value ?? const [];
    final attachments =
        ref.watch(attachmentsProvider(projectId)).value ?? const [];
    final visualBindings =
        ref
            .watch(
              visualAssetBindingsProvider((
                projectId: projectId,
                ownerId: null,
              )),
            )
            .value ??
        const [];
    final maps = ref.watch(worldMapsProvider(projectId)).value ?? const [];
    final manuscripts =
        ref.watch(manuscriptsProvider(projectId)).value ?? const [];
    final runs = ref.watch(simulationRunsProvider(projectId)).value ?? const [];
    final branches = ref.watch(branchesProvider(projectId)).value ?? const [];
    final branchId = project?.currentBranchId ?? '';
    final events = branchId.isEmpty
        ? const <WorldEventRecord>[]
        : ref.watch(branchEventsProvider(branchId)).value ?? const [];
    final interactions = branchId.isEmpty
        ? const <InteractionRecord>[]
        : ref
                  .watch(
                    interactionsProvider((
                      projectId: projectId,
                      branchId: branchId,
                    )),
                  )
                  .value ??
              const [];
    final currentBranch = branches
        .where((item) => item.id == branchId)
        .firstOrNull;
    final activeRuns = runs
        .where(
          (run) =>
              run.branchId == branchId &&
              !{
                SimulationRunStatus.completed.name,
                SimulationRunStatus.cancelled.name,
              }.contains(run.status),
        )
        .toList(growable: false);
    final waitingInteractions = interactions
        .where((item) => item.status == InteractionStatus.awaitingResponse.name)
        .length;
    final worldReady =
        entities.length >= 2 || events.length > 2 || maps.isNotEmpty;
    final contents = buildWorldContentItems(
      documents: documents,
      entities: entities,
      relations: relations,
      rules: rules,
      events: events,
      attachments: attachments,
      maps: maps,
      manuscripts: manuscripts,
      currentBranchId: branchId,
    );
    final worldVisualBinding =
        visualBindings
            .where(
              (binding) =>
                  binding.ownerKind == AttachmentOwnerKind.project.name &&
                  binding.ownerId == null &&
                  {
                    VisualAssetSlot.worldBackground.name,
                    VisualAssetSlot.cover.name,
                    VisualAssetSlot.loadingArtwork.name,
                  }.contains(binding.slot),
            )
            .toList(growable: false)
          ..sort((a, b) {
            const priority = {
              'worldBackground': 0,
              'cover': 1,
              'loadingArtwork': 2,
            };
            return (priority[a.slot] ?? 9).compareTo(priority[b.slot] ?? 9);
          });
    final worldVisual = worldVisualBinding.firstOrNull;
    final worldVisualAttachment = worldVisual == null
        ? null
        : attachments
              .where(
                (attachment) =>
                    attachment.id ==
                    (worldVisual.derivedAttachmentId ??
                        worldVisual.sourceAttachmentId),
              )
              .firstOrNull;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return ColoredBox(
      color: Colors.transparent,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          MediaQuery.sizeOf(context).width < 600 ? 16 : 28,
          24,
          MediaQuery.sizeOf(context).width < 600 ? 16 : 28,
          48,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _WorldHero(
                    name: project?.name ?? '正在打开世界…',
                    description: project?.description ?? '',
                    branchName: currentBranch?.name ?? '主时间线',
                    latestEvent: events.lastOrNull,
                    worldReady: worldReady,
                    visualBinding: worldVisual,
                    visualAttachment: worldVisualAttachment,
                    onPrimary: () => onNavigate(
                      worldReady
                          ? WorkspaceDestinationId.simulate
                          : WorkspaceDestinationId.create,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionHeading(
                    eyebrow: 'WORLD PULSE',
                    title: '世界脉搏',
                    description: '一眼看清这个世界此刻正在发生什么。',
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final columns = width >= 900 && textScale <= 1.3
                          ? 4
                          : width >= 520
                          ? 2
                          : 1;
                      return _PulseGrid(
                        columns: columns,
                        items: [
                          _PulseData(
                            icon: Icons.bolt_outlined,
                            value: '${events.length}',
                            title: '正式事件',
                            detail: events.isEmpty
                                ? '尚未开始演化'
                                : '最近：${events.last.eventType}',
                            onTap: () =>
                                onNavigate(WorkspaceDestinationId.simulate),
                          ),
                          _PulseData(
                            icon: Icons.play_circle_outline,
                            value: '${activeRuns.length}',
                            title: '进行中推演',
                            detail: activeRuns.firstOrNull?.title ?? '当前没有运行任务',
                            onTap: () =>
                                onNavigate(WorkspaceDestinationId.simulate),
                          ),
                          _PulseData(
                            icon: Icons.handshake_outlined,
                            value: '$waitingInteractions',
                            title: '等待回应',
                            detail: waitingInteractions == 0
                                ? '通讯往来已处理'
                                : '需要另一方明确回复',
                            onTap: () => onNavigate(
                              WorkspaceDestinationId.communication,
                            ),
                          ),
                          _PulseData(
                            icon: Icons.call_split_outlined,
                            value: '${branches.length}',
                            title: '时间分支',
                            detail: currentBranch?.name ?? '主时间线',
                            onTap: () =>
                                onNavigate(WorkspaceDestinationId.simulate),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                  _SectionHeading(
                    eyebrow: 'CREATE',
                    title: worldReady ? '继续创造' : '从这里开始',
                    description: worldReady
                        ? '把灵感放进正确的位置，之后的推演会自然使用它。'
                        : '三步建好第一个可玩的世界，每一步都可以先写一点。',
                  ),
                  const SizedBox(height: 12),
                  _QuickCreateGrid(
                    entities: entities.length,
                    documents: documents.length,
                    maps: maps.length,
                    manuscripts: manuscripts.length,
                    onOpen: onOpenCreateTab,
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      const Expanded(
                        child: _SectionHeading(
                          eyebrow: 'RECENT',
                          title: '最近内容',
                          description: '设定、人物、事件与作品在这里汇合。',
                        ),
                      ),
                      TextButton.icon(
                        onPressed: onUseAdvancedMode,
                        icon: const Icon(Icons.tune_outlined, size: 18),
                        label: const AppText('完整工作台'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (contents.isEmpty)
                    const _EmptyRecent()
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 920
                            ? 3
                            : constraints.maxWidth >= 560
                            ? 2
                            : 1;
                        final visible = contents
                            .take(9)
                            .toList(growable: false);
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: visible.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: 178,
                              ),
                          itemBuilder: (context, index) => _ContentCard(
                            item: visible[index],
                            onTap: () =>
                                onNavigate(visible[index].targetDestination),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorldHero extends StatelessWidget {
  const _WorldHero({
    required this.name,
    required this.description,
    required this.branchName,
    required this.latestEvent,
    required this.worldReady,
    required this.visualBinding,
    required this.visualAttachment,
    required this.onPrimary,
  });

  final String name;
  final String description;
  final String branchName;
  final WorldEventRecord? latestEvent;
  final bool worldReady;
  final VisualAssetBindingRecord? visualBinding;
  final AttachmentRecord? visualAttachment;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = WorldWeaverThemeScope.tokensOf(context);
    final radius = BorderRadius.circular(tokens.panelRadius);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tokens.panel,
        border: Border.all(
          color: tokens.hardEdges ? tokens.ink : tokens.border,
          width: tokens.hardEdges ? 2 : 1,
        ),
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: tokens.glow.withValues(
              alpha: tokens.themeId == WorldWeaverThemeId.midnightChronicle
                  ? 0.12
                  : 0.05,
            ),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _HeroThemePainter(tokens)),
            ),
            if (visualBinding != null && visualAttachment != null)
              Positioned(
                top: 0,
                right: 0,
                bottom: 0,
                width: MediaQuery.sizeOf(context).width < 720
                    ? double.infinity
                    : 500,
                child: Opacity(
                  opacity: MediaQuery.sizeOf(context).width < 720 ? 0.18 : 0.58,
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (bounds) => LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: const [Colors.transparent, Colors.black],
                      stops: const [0, 0.38],
                    ).createShader(bounds),
                    child: VisualAssetPreview(
                      attachment: visualAttachment!,
                      presentation: visualAssetPresentationFromBinding(
                        visualBinding,
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 720;
                  final copy = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _MetaPill(icon: Icons.call_split, label: branchName),
                          _MetaPill(
                            icon: Icons.history,
                            label: latestEvent == null
                                ? '等待第一个事件'
                                : '事件 #${latestEvent!.sequence}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      AppText(
                        name,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 8),
                      AppText(
                        description.trim().isEmpty
                            ? '这个世界正在等待第一段历史。先写下背景与行动者，再让它开始演化。'
                            : description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  );
                  final action = FilledButton.icon(
                    style: tokens.themeId == WorldWeaverThemeId.kineticEditorial
                        ? FilledButton.styleFrom(
                            backgroundColor: tokens.ink,
                            foregroundColor: tokens.canvas,
                          )
                        : null,
                    onPressed: onPrimary,
                    icon: Icon(
                      worldReady
                          ? Icons.play_arrow
                          : Icons.auto_stories_outlined,
                    ),
                    label: AppText(worldReady ? '继续上次推演' : '继续完善世界'),
                  );
                  if (compact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [copy, const SizedBox(height: 20), action],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: copy),
                      const SizedBox(width: 24),
                      action,
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroThemePainter extends CustomPainter {
  const _HeroThemePainter(this.tokens);

  final WorldWeaverThemeTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    switch (tokens.themeId) {
      case WorldWeaverThemeId.atlasParchment:
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = tokens.primary.withValues(alpha: 0.11);
        final center = Offset(size.width * 0.84, size.height * 0.35);
        for (var index = 0; index < 5; index++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: center,
              width: 110 + index * 44,
              height: 64 + index * 30,
            ),
            paint,
          );
        }
      case WorldWeaverThemeId.midnightChronicle:
        canvas.drawRect(
          Offset.zero & size,
          Paint()
            ..shader = LinearGradient(
              colors: [
                tokens.panel,
                tokens.primary.withValues(alpha: 0.1),
                tokens.panelStrong,
              ],
            ).createShader(Offset.zero & size),
        );
        canvas.drawLine(
          Offset(size.width * 0.58, size.height - 2),
          Offset(size.width, size.height - 2),
          Paint()
            ..strokeWidth = 2
            ..color = tokens.accent.withValues(alpha: 0.8),
        );
      case WorldWeaverThemeId.kineticEditorial:
        final path = Path()
          ..moveTo(size.width * 0.68, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(size.width * 0.74, size.height)
          ..lineTo(size.width * 0.7, size.height * 0.7)
          ..lineTo(size.width * 0.76, size.height * 0.42)
          ..close();
        canvas.drawPath(path, Paint()..color = tokens.primary);
        canvas.drawRect(
          Rect.fromLTWH(size.width - 12, 0, 12, size.height * 0.36),
          Paint()..color = tokens.danger,
        );
      case WorldWeaverThemeId.illuminatedCodex:
        final frame = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = tokens.accent.withValues(alpha: 0.7);
        canvas.drawRect(
          Rect.fromLTWH(8, 8, size.width - 16, size.height - 16),
          frame,
        );
        canvas.drawLine(
          Offset(size.width * 0.52, 0),
          Offset(size.width * 0.52, size.height),
          Paint()
            ..strokeWidth = 18
            ..shader =
                LinearGradient(
                  colors: [
                    Colors.transparent,
                    tokens.ink.withValues(alpha: 0.035),
                    Colors.transparent,
                  ],
                ).createShader(
                  Rect.fromLTWH(
                    size.width * 0.49,
                    0,
                    size.width * 0.06,
                    size.height,
                  ),
                ),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _HeroThemePainter oldDelegate) =>
      oldDelegate.tokens.themeId != tokens.themeId ||
      oldDelegate.tokens.panel != tokens.panel ||
      oldDelegate.tokens.primary != tokens.primary ||
      oldDelegate.tokens.accent != tokens.accent ||
      oldDelegate.tokens.danger != tokens.danger;
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final String eyebrow;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.primary,
            letterSpacing: 1.7,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        AppText(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 3),
        AppText(
          description,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _PulseGrid extends StatelessWidget {
  const _PulseGrid({required this.columns, required this.items});
  final int columns;
  final List<_PulseData> items;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 144,
      ),
      itemBuilder: (context, index) => _PulseCard(data: items[index]),
    );
  }
}

class _PulseData {
  const _PulseData({
    required this.icon,
    required this.value,
    required this.title,
    required this.detail,
    required this.onTap,
  });
  final IconData icon;
  final String value;
  final String title;
  final String detail;
  final VoidCallback onTap;
}

class _PulseCard extends StatelessWidget {
  const _PulseCard({required this.data});
  final _PulseData data;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PressableScale(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: data.onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(data.icon, color: colors.primary, size: 20),
                    const Spacer(),
                    AppText(
                      data.value,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const Spacer(),
                AppText(
                  data.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                AppText(
                  data.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickCreateGrid extends StatelessWidget {
  const _QuickCreateGrid({
    required this.entities,
    required this.documents,
    required this.maps,
    required this.manuscripts,
    required this.onOpen,
  });
  final int entities;
  final int documents;
  final int maps;
  final int manuscripts;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final entries = [
      (Icons.menu_book_outlined, '世界设定', '$documents 份文档', 0),
      (Icons.people_alt_outlined, '人物与政权', '$entities 个行动者', 1),
      (Icons.groups_outlined, '阵营与派系', '组织世界中的力量', 2),
      (Icons.map_outlined, '互动地图', '$maps 张地图', 3),
      (Icons.edit_note_outlined, '写作空间', '$manuscripts 部作品', 4),
      (Icons.hub_outlined, '活世界图谱', '关系、认知与因果', 5),
      (Icons.dashboard_customize_outlined, '世界画布', '自由编排构思与引用', 6),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 3
            : constraints.maxWidth >= 520
            ? 2
            : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entries.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 106,
          ),
          itemBuilder: (context, index) {
            final entry = entries[index];
            return _QuickCreateCard(
              icon: entry.$1,
              title: entry.$2,
              detail: entry.$3,
              onTap: () => onOpen(entry.$4),
            );
          },
        );
      },
    );
  }
}

class _QuickCreateCard extends StatelessWidget {
  const _QuickCreateCard({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PressableScale(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Icon(icon, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  const _ContentCard({required this.item, required this.onTap});
  final WorldContentItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PressableScale(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(item.icon, size: 18, color: colors.primary),
                    const SizedBox(width: 8),
                    AppText(
                      item.kindLabel,
                      style: Theme.of(
                        context,
                      ).textTheme.labelMedium?.copyWith(color: colors.primary),
                    ),
                    const Spacer(),
                    _VisibilityDot(visibility: item.visibility),
                  ],
                ),
                const SizedBox(height: 14),
                AppText(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: AppText(
                    item.summary,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.call_split_outlined,
                      size: 14,
                      color: colors.outline,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: AppText(
                        item.branchState,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_forward, size: 15),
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

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colors.primary),
          const SizedBox(width: 6),
          AppText(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _VisibilityDot extends StatelessWidget {
  const _VisibilityDot({required this.visibility});
  final String visibility;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final secret = {'secret', 'creatorOnly', 'private'}.contains(visibility);
    return Tooltip(
      message: secret ? '仅创作者可见' : '可用于公开阅读',
      child: Icon(
        secret ? Icons.lock_outline : Icons.public,
        size: 15,
        color: secret ? colors.tertiary : colors.secondary,
      ),
    );
  }
}

class _EmptyRecent extends StatelessWidget {
  const _EmptyRecent();
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Icon(
              Icons.auto_stories_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 14),
            const Expanded(child: AppText('创建第一份设定后，它会出现在这里。')),
          ],
        ),
      ),
    );
  }
}
