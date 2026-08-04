import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/appearance.dart';
import '../../localization/app_locale.dart';
import '../motion.dart';
import '../theme_composition.dart';
import '../visual_asset_dialog.dart';
import '../world_weaver_theme.dart';
import 'world_home_projection.dart';

class WorldHomeSceneActions {
  const WorldHomeSceneActions({
    required this.onPrimary,
    required this.onOpenMap,
    required this.onOpenRelations,
    required this.onOpenCommunication,
    required this.onOpenEntity,
    required this.onUploadVisual,
  });

  final VoidCallback onPrimary;
  final VoidCallback onOpenMap;
  final VoidCallback onOpenRelations;
  final VoidCallback onOpenCommunication;
  final VoidCallback onOpenEntity;
  final VoidCallback onUploadVisual;
}

class WorldHomeScene extends StatelessWidget {
  const WorldHomeScene({
    super.key,
    required this.projection,
    required this.actions,
  });

  final WorldHomeProjection projection;
  final WorldHomeSceneActions actions;

  @override
  Widget build(BuildContext context) {
    final profile = WorldWeaverThemeScope.profileOf(context);
    final spec = ThemeCompositionSpec.forTheme(profile.themeId);
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = spec.usesDesktopComposition(constraints.maxWidth);
        final scene = switch (spec.worldHome) {
          WorldHomeComposition.atlasSplit => _AtlasHomeScene(
            projection: projection,
            actions: actions,
            desktop: desktop,
          ),
          WorldHomeComposition.midnightCinematic => _MidnightHomeScene(
            projection: projection,
            actions: actions,
            desktop: desktop,
          ),
          WorldHomeComposition.kineticCollage => _KineticHomeScene(
            projection: projection,
            actions: actions,
            desktop: desktop,
          ),
          WorldHomeComposition.codexSpread => _CodexHomeScene(
            projection: projection,
            actions: actions,
            desktop: desktop,
          ),
        };
        return Material(
          color: Colors.transparent,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(desktop ? spec.contentInset : 12),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(
                  0,
                  constraints.maxHeight - (desktop ? 40 : 24),
                ),
              ),
              child: _SceneEntrance(
                themeId: profile.themeId,
                stageDelay: spec.stageDelay,
                child: scene,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AtlasHomeScene extends StatelessWidget {
  const _AtlasHomeScene({
    required this.projection,
    required this.actions,
    required this.desktop,
  });

  final WorldHomeProjection projection;
  final WorldHomeSceneActions actions;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final tokens = WorldWeaverThemeScope.tokensOf(context);
    final map = _MapArtwork(
      projection: projection,
      foreground: const Color(0xFFF5EBD5),
      overlay: const Color(0x4A193324),
      onOpen: actions.onOpenMap,
      showAtlasMarker: true,
    );
    final dossier = _AtlasDossier(projection: projection, actions: actions);
    if (!desktop) {
      return Column(
        children: [
          SizedBox(height: 300, child: map),
          const SizedBox(height: 12),
          SizedBox(height: 1010, child: dossier),
        ],
      );
    }
    return Container(
      key: const ValueKey('atlas-world-home-scene'),
      height: 760,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: tokens.panel,
        border: Border.all(color: tokens.border),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D2418).withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(flex: 46, child: map),
          Expanded(flex: 54, child: dossier),
        ],
      ),
    );
  }
}

class _AtlasDossier extends StatelessWidget {
  const _AtlasDossier({required this.projection, required this.actions});

  final WorldHomeProjection projection;
  final WorldHomeSceneActions actions;

  @override
  Widget build(BuildContext context) {
    final tokens = WorldWeaverThemeScope.tokensOf(context);
    final compact = MediaQuery.sizeOf(context).width < 600;
    final emblem = _Emblem(
      projection: projection,
      size: compact ? 76 : 92,
      fallbackColor: const Color(0xFF244F35),
      onTap: actions.onUploadVisual,
    );
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Eyebrow('${projection.branchName} · 世界档案'),
        const SizedBox(height: 6),
        AppText(
          projection.name,
          maxLines: compact ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: compact ? 30 : 44,
            height: 1.05,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF171B16),
          ),
        ),
        const SizedBox(height: 8),
        AppText(
          projection.description,
          maxLines: compact ? 2 : 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(height: 1.5, color: Color(0xFF62665B)),
        ),
      ],
    );
    final leadCard = _DossierCard(
      title: '当前代表',
      icon: Icons.person_outline,
      child: Row(
        children: [
          _Portrait(
            projection: projection,
            width: 68,
            height: 82,
            onTap: actions.onUploadVisual,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  projection.leadName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                AppText(
                  projection.leadSummary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF6B6B5D), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final branchCard = _DossierCard(
      title: '当前分支',
      icon: Icons.call_split,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            projection.branchName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          AppText(
            '${projection.branchCount} 条时间分支 · 事件 #${projection.latestSequence}',
            style: const TextStyle(color: Color(0xFF6B6B5D)),
          ),
        ],
      ),
    );
    return Container(
      key: const ValueKey('atlas-dossier'),
      color: const Color(0xFFF7F1E5),
      padding: compact
          ? const EdgeInsets.fromLTRB(18, 22, 18, 20)
          : const EdgeInsets.fromLTRB(34, 30, 30, 24),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Color(0xFF1A211A)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (compact)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  emblem,
                  const SizedBox(width: 14),
                  Expanded(child: title),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  emblem,
                  const SizedBox(width: 22),
                  Expanded(child: title),
                  _StatusSeal(label: projection.statusLabel),
                ],
              ),
            if (compact) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: _StatusSeal(label: projection.statusLabel),
              ),
            ],
            const SizedBox(height: 22),
            if (compact) ...[
              leadCard,
              const SizedBox(height: 12),
              branchCard,
            ] else
              Row(
                children: [
                  Expanded(child: leadCard),
                  const SizedBox(width: 14),
                  Expanded(child: branchCard),
                ],
              ),
            const SizedBox(height: 14),
            _DossierCard(
              title: '世界态势',
              icon: Icons.account_balance_outlined,
              child: _MetricStrip(
                metrics: projection.metrics,
                foreground: const Color(0xFF1A211A),
                accent: tokens.primary,
                divider: const Color(0xFFD7CDB8),
                wrap: compact,
              ),
            ),
            const SizedBox(height: 14),
            _DossierCard(
              title: '已知情报',
              icon: Icons.policy_outlined,
              child: _IntelligenceList(
                items: projection.intelligence,
                empty: '还没有公开情报。开始一次推演后，变化会汇入这里。',
                color: const Color(0xFF343B33),
              ),
            ),
            const SizedBox(height: 14),
            _DossierCard(
              title: '近期因果事件',
              icon: Icons.route_outlined,
              child: _LatestEventLine(projection: projection),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _PrimarySceneAction(
                    key: const ValueKey('world-home-primary-action'),
                    label: projection.worldReady ? '继续上次推演' : '继续完善世界',
                    icon: projection.worldReady
                        ? Icons.play_arrow
                        : Icons.auto_stories_outlined,
                    background: const Color(0xFF285638),
                    foreground: Colors.white,
                    onPressed: actions.onPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: _OutlinedSceneAction(
                    key: const ValueKey('world-home-relations-action'),
                    label: '查看因果链',
                    icon: Icons.hub_outlined,
                    onPressed: actions.onOpenRelations,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MidnightHomeScene extends StatelessWidget {
  const _MidnightHomeScene({
    required this.projection,
    required this.actions,
    required this.desktop,
  });

  final WorldHomeProjection projection;
  final WorldHomeSceneActions actions;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    if (!desktop) {
      return _MidnightMobile(projection: projection, actions: actions);
    }
    return Container(
      key: const ValueKey('midnight-world-home-scene'),
      height: 770,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF06131B),
        border: Border.all(color: const Color(0xFF294550)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColorFiltered(
            colorFilter: const ColorFilter.matrix(<double>[
              0.12,
              0.08,
              0.08,
              0,
              0,
              0.04,
              0.22,
              0.18,
              0,
              0,
              0.05,
              0.14,
              0.24,
              0,
              0,
              0,
              0,
              0,
              0.78,
              0,
            ]),
            child: _MapImage(projection: projection),
          ),
          const ColoredBox(color: Color(0x8A031019)),
          Positioned(
            left: 22,
            top: 20,
            child: _DarkMicroPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Eyebrow('世界概览', color: Color(0xFF5AD4CF)),
                  const SizedBox(height: 8),
                  AppText(
                    projection.branchName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    '事件 #${projection.latestSequence}',
                    style: const TextStyle(color: Color(0xFF8EA7AD)),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 16,
            top: 22,
            bottom: 150,
            width: 390,
            child: _MidnightPortraitStage(
              projection: projection,
              onTap: actions.onUploadVisual,
            ),
          ),
          Positioned(
            left: 38,
            top: 155,
            width: 580,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.workspace_premium_outlined,
                      color: Color(0xFFD89A3D),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    AppText(
                      '${projection.name} · 当前代表',
                      style: const TextStyle(
                        color: Color(0xFFBDD0D4),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppText(
                  projection.leadName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFF2F5F4),
                    fontFamily: 'serif',
                    fontWeight: FontWeight.w800,
                    fontSize: 50,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 12),
                AppText(
                  projection.leadSummary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF9DB0B5),
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 26),
                const _Eyebrow('当前目标', color: Color(0xFFD89A3D)),
                const SizedBox(height: 9),
                AppText(
                  projection.causalEvents.lastOrNull ?? '建立一个能够继续演化的世界秩序',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFF0B34F),
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 520,
                  child: _MetricStrip(
                    metrics: projection.metrics,
                    foreground: const Color(0xFFE8EEF0),
                    accent: const Color(0xFF56CBC6),
                    divider: const Color(0xFF29434C),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 38,
            right: 38,
            bottom: 94,
            height: 112,
            child: _MidnightRelationArc(
              relations: projection.relations,
              emptyName: projection.leadName,
            ),
          ),
          Positioned(
            left: 38,
            right: 38,
            bottom: 22,
            height: 58,
            child: Row(
              children: [
                Expanded(
                  child: _CausalRail(
                    events: projection.causalEvents,
                    foreground: const Color(0xFFD8E4E6),
                    accent: const Color(0xFFD89A3D),
                    panel: const Color(0xB8112730),
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 250,
                  child: _PrimarySceneAction(
                    key: const ValueKey('world-home-primary-action'),
                    label: projection.worldReady ? '进入角色视角' : '继续完善世界',
                    icon: Icons.arrow_forward,
                    background: const Color(0xFFB67A28),
                    foreground: Colors.white,
                    onPressed: actions.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MidnightMobile extends StatelessWidget {
  const _MidnightMobile({required this.projection, required this.actions});

  final WorldHomeProjection projection;
  final WorldHomeSceneActions actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('midnight-world-home-mobile-scene'),
      color: const Color(0xFF06131B),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 390,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Color(0x8A06131B),
                    BlendMode.srcATop,
                  ),
                  child: _MapImage(projection: projection),
                ),
                Positioned(
                  right: 0,
                  top: 20,
                  bottom: 0,
                  width: 230,
                  child: _MidnightPortraitStage(
                    projection: projection,
                    onTap: actions.onUploadVisual,
                  ),
                ),
                Positioned(
                  left: 20,
                  top: 24,
                  right: 130,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Eyebrow('暗夜编年 · 当前代表', color: Color(0xFF56CBC6)),
                      const SizedBox(height: 10),
                      AppText(
                        projection.leadName,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'serif',
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MetricStrip(
                  metrics: projection.metrics,
                  foreground: const Color(0xFFE8EEF0),
                  accent: const Color(0xFF56CBC6),
                  divider: const Color(0xFF29434C),
                  wrap: true,
                ),
                const SizedBox(height: 20),
                _CausalRail(
                  events: projection.causalEvents,
                  foreground: const Color(0xFFD8E4E6),
                  accent: const Color(0xFFD89A3D),
                  panel: const Color(0xFF10242D),
                ),
                const SizedBox(height: 16),
                _PrimarySceneAction(
                  key: const ValueKey('world-home-primary-action'),
                  label: projection.worldReady ? '进入角色视角' : '继续完善世界',
                  icon: Icons.arrow_forward,
                  background: const Color(0xFFB67A28),
                  foreground: Colors.white,
                  onPressed: actions.onPrimary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KineticHomeScene extends StatelessWidget {
  const _KineticHomeScene({
    required this.projection,
    required this.actions,
    required this.desktop,
  });

  final WorldHomeProjection projection;
  final WorldHomeSceneActions actions;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    if (!desktop) {
      return _KineticMobile(projection: projection, actions: actions);
    }
    return Container(
      key: const ValueKey('kinetic-world-home-scene'),
      height: 780,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F2EA),
        border: Border.all(color: const Color(0xFF101210), width: 2),
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 250,
                  child: _KineticMapColumn(
                    projection: projection,
                    onOpenMap: actions.onOpenMap,
                  ),
                ),
                Expanded(
                  child: _KineticHero(
                    projection: projection,
                    onUploadVisual: actions.onUploadVisual,
                  ),
                ),
                SizedBox(
                  width: 285,
                  child: _KineticIntelColumn(
                    projection: projection,
                    onOpenRelations: actions.onOpenRelations,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 150,
            child: _KineticEventStrip(projection: projection),
          ),
          SizedBox(
            height: 82,
            child: Row(
              children: [
                Expanded(
                  flex: 7,
                  child: _PrimarySceneAction(
                    key: const ValueKey('world-home-primary-action'),
                    label: projection.waitingInteractionCount > 0
                        ? '处理外交危机'
                        : projection.worldReady
                        ? '继续世界推演'
                        : '继续完善世界',
                    icon: Icons.bolt,
                    background: const Color(0xFF143CFF),
                    foreground: Colors.white,
                    onPressed: actions.onPrimary,
                    large: true,
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: _KineticSecondaryAction(
                    key: const ValueKey('world-home-relations-action'),
                    label: '查看因果与认知网络',
                    onPressed: actions.onOpenRelations,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KineticMapColumn extends StatelessWidget {
  const _KineticMapColumn({required this.projection, required this.onOpenMap});

  final WorldHomeProjection projection;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.35,
            0.35,
            0.35,
            0,
            0,
            0.35,
            0.35,
            0.35,
            0,
            0,
            0.35,
            0.35,
            0.35,
            0,
            0,
            0,
            0,
            0,
            1,
            0,
          ]),
          child: _MapImage(projection: projection),
        ),
        const ColoredBox(color: Color(0x2A000000)),
        Positioned(
          left: 20,
          top: 20,
          right: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Eyebrow('世界态势', color: Colors.white),
              const SizedBox(height: 5),
              AppText(
                projection.branchName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 18,
          child: _BlackPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Eyebrow('全球紧张度', color: Color(0xFFFF3B1F)),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${math.min(99, 42 + projection.waitingInteractionCount * 9 + projection.activeRunCount * 7)}',
                      style: const TextStyle(
                        color: Color(0xFFFF3B1F),
                        fontSize: 46,
                        height: 0.95,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Text(
                        '/100',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextButton.icon(
                  key: const ValueKey('world-home-map-action'),
                  onPressed: onOpenMap,
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const AppText('打开互动地图'),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KineticHero extends StatelessWidget {
  const _KineticHero({required this.projection, required this.onUploadVisual});

  final WorldHomeProjection projection;
  final VoidCallback onUploadVisual;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFF143CFF)),
        Positioned(
          left: 28,
          top: 24,
          width: 280,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Eyebrow('主权世界 / CURRENT SLICE', color: Colors.white),
              const SizedBox(height: 16),
              AppText(
                _stackedTitle(projection.name),
                maxLines: 4,
                overflow: TextOverflow.fade,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 58,
                  height: 0.92,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                color: const Color(0xFF101210),
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                child: AppText(
                  '当前分支：${projection.branchName}',
                  style: const TextStyle(
                    color: Color(0xFFCAF018),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          width: 360,
          child: _KineticPortrait(
            projection: projection,
            onTap: onUploadVisual,
          ),
        ),
        Positioned(
          left: 28,
          bottom: 30,
          width: 310,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Eyebrow('当前代表', color: Color(0xFFCAF018)),
              const SizedBox(height: 6),
              AppText(
                projection.leadName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              AppText(
                projection.leadSummary,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFDCE2FF), height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _stackedTitle(String value) {
    final clean = value.trim();
    if (clean.length <= 4) return clean.split('').join('\n');
    final midpoint = (clean.length / 2).ceil();
    return '${clean.substring(0, midpoint)}\n${clean.substring(midpoint)}';
  }
}

class _KineticIntelColumn extends StatelessWidget {
  const _KineticIntelColumn({
    required this.projection,
    required this.onOpenRelations,
  });

  final WorldHomeProjection projection;
  final VoidCallback onOpenRelations;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F6EF),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Color(0xFF101210)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Eyebrow('公开情报 / PUBLIC'),
            const SizedBox(height: 12),
            for (final metric in projection.metrics.take(3))
              _KineticDataRow(label: metric.label, value: metric.value),
            const SizedBox(height: 18),
            const Divider(color: Color(0xFFFF3B1F), height: 1),
            const SizedBox(height: 14),
            const _Eyebrow('秘密情报 / SECRET', color: Color(0xFFFF3B1F)),
            const SizedBox(height: 12),
            _IntelligenceList(
              items: projection.intelligence,
              empty: '秘密仍未被发现。',
              color: const Color(0xFF33342F),
            ),
            const Spacer(),
            _BlackPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Eyebrow('盟友与关系', color: Colors.white),
                  const SizedBox(height: 10),
                  for (final relation in projection.relations.take(3))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppText(
                              relation.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          Text(
                            relation.sentiment,
                            style: TextStyle(
                              color: relation.sentiment == '紧张'
                                  ? const Color(0xFFFF3B1F)
                                  : const Color(0xFF52C7B8),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  TextButton(
                    onPressed: onOpenRelations,
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: const AppText('查看全部关系 →'),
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

class _KineticMobile extends StatelessWidget {
  const _KineticMobile({required this.projection, required this.actions});

  final WorldHomeProjection projection;
  final WorldHomeSceneActions actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('kinetic-world-home-mobile-scene'),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F2EA),
        border: Border.all(color: const Color(0xFF101210), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 460,
            child: _KineticHero(
              projection: projection,
              onUploadVisual: actions.onUploadVisual,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Eyebrow('公开情报 / PUBLIC'),
                const SizedBox(height: 10),
                _MetricStrip(
                  metrics: projection.metrics,
                  foreground: const Color(0xFF101210),
                  accent: const Color(0xFF143CFF),
                  divider: const Color(0xFFC4C0B2),
                  wrap: true,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 168,
                  child: _KineticEventStrip(projection: projection),
                ),
              ],
            ),
          ),
          _PrimarySceneAction(
            key: const ValueKey('world-home-primary-action'),
            label: projection.worldReady ? '继续世界推演' : '继续完善世界',
            icon: Icons.bolt,
            background: const Color(0xFF143CFF),
            foreground: Colors.white,
            onPressed: actions.onPrimary,
            large: true,
          ),
        ],
      ),
    );
  }
}

class _CodexHomeScene extends StatelessWidget {
  const _CodexHomeScene({
    required this.projection,
    required this.actions,
    required this.desktop,
  });

  final WorldHomeProjection projection;
  final WorldHomeSceneActions actions;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    if (!desktop) {
      return _CodexMobile(projection: projection, actions: actions);
    }
    return Container(
      key: const ValueKey('codex-world-home-scene'),
      height: 780,
      decoration: const BoxDecoration(
        color: Color(0xFF15100B),
        image: DecorationImage(
          image: AssetImage('assets/themes/illuminated-codex-spread.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(100, 70, 95, 58),
        child: Row(
          children: [
            Expanded(
              child: _CodexLeftPage(
                projection: projection,
                onOpenRelations: actions.onOpenRelations,
              ),
            ),
            const SizedBox(width: 42),
            Expanded(
              child: _CodexRightPage(projection: projection, actions: actions),
            ),
          ],
        ),
      ),
    );
  }
}

class _CodexLeftPage extends StatelessWidget {
  const _CodexLeftPage({
    required this.projection,
    required this.onOpenRelations,
  });

  final WorldHomeProjection projection;
  final VoidCallback onOpenRelations;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: const TextStyle(color: Color(0xFF3A2A18), fontFamily: 'serif'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            '${projection.name}关系谱',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 31,
              fontWeight: FontWeight.w800,
              color: Color(0xFF312111),
            ),
          ),
          const SizedBox(height: 4),
          AppText(
            '事件 #${projection.latestSequence} · 见证与秘密之书',
            style: const TextStyle(color: Color(0xFF725638)),
          ),
          const SizedBox(height: 28),
          Expanded(
            child: _CodexRelationTree(
              rootName: projection.leadName,
              relations: projection.relations,
            ),
          ),
          _CodexNote(
            icon: Icons.visibility_outlined,
            title: '公开所知',
            body: projection.intelligence.firstOrNull ?? '这个世界尚未留下公开的见证。',
            color: const Color(0xFF1A4C83),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            key: const ValueKey('world-home-relations-action'),
            onPressed: onOpenRelations,
            icon: const Icon(Icons.account_tree_outlined),
            label: const AppText('展开完整关系谱'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF153D78),
            ),
          ),
        ],
      ),
    );
  }
}

class _CodexRightPage extends StatelessWidget {
  const _CodexRightPage({required this.projection, required this.actions});

  final WorldHomeProjection projection;
  final WorldHomeSceneActions actions;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: const TextStyle(color: Color(0xFF3A2A18), fontFamily: 'serif'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Portrait(
                projection: projection,
                width: 150,
                height: 188,
                onTap: actions.onUploadVisual,
                codex: true,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Eyebrow('当前人物', color: Color(0xFF725638)),
                    const SizedBox(height: 6),
                    AppText(
                      projection.leadName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 30,
                        height: 1.08,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2F2012),
                      ),
                    ),
                    const SizedBox(height: 9),
                    AppText(
                      projection.leadSummary,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(height: 1.45),
                    ),
                  ],
                ),
              ),
              _Emblem(
                projection: projection,
                size: 74,
                fallbackColor: const Color(0xFF153D78),
                onTap: actions.onUploadVisual,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _CodexClaim(
            text:
                projection.causalEvents.lastOrNull ?? '世界的未来由行动、裁决与留下的见证共同编织。',
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CodexPeopleGroup(
                  title: '盟友与支持',
                  color: const Color(0xFF315E36),
                  relations: projection.relations
                      .where((item) => item.sentiment != '紧张')
                      .toList(growable: false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CodexPeopleGroup(
                  title: '怀疑与反对',
                  color: const Color(0xFF8D251E),
                  relations: projection.relations
                      .where((item) => item.sentiment == '紧张')
                      .toList(growable: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _CodexNote(
            icon: Icons.history_edu_outlined,
            title: '最近事件',
            body: projection.causalEvents.lastOrNull ?? '尚未发生能够写入编年史的事件。',
            color: const Color(0xFF315E36),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: _CodexButton(
                  key: const ValueKey('world-home-primary-action'),
                  label: projection.worldReady ? '以此人物继续推演' : '继续完善世界',
                  color: const Color(0xFF153D78),
                  icon: Icons.workspace_premium_outlined,
                  onPressed: actions.onPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CodexButton(
                  label: '翻阅世界关系',
                  color: const Color(0xFF285638),
                  icon: Icons.menu_book_outlined,
                  onPressed: actions.onOpenRelations,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CodexMobile extends StatelessWidget {
  const _CodexMobile({required this.projection, required this.actions});

  final WorldHomeProjection projection;
  final WorldHomeSceneActions actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('codex-world-home-mobile-scene'),
      decoration: const BoxDecoration(
        color: Color(0xFFE9D3A7),
        image: DecorationImage(
          image: AssetImage('assets/themes/illuminated-codex-spread.png'),
          fit: BoxFit.cover,
          opacity: 0.38,
        ),
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 744,
            child: _CodexRightPage(projection: projection, actions: actions),
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 508,
            child: _CodexLeftPage(
              projection: projection,
              onOpenRelations: actions.onOpenRelations,
            ),
          ),
        ],
      ),
    );
  }
}

class _SceneEntrance extends StatefulWidget {
  const _SceneEntrance({
    required this.themeId,
    required this.stageDelay,
    required this.child,
  });

  final WorldWeaverThemeId themeId;
  final Duration stageDelay;
  final Widget child;

  @override
  State<_SceneEntrance> createState() => _SceneEntranceState();
}

class _SceneEntranceState extends State<_SceneEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final profile = WorldWeaverThemeScope.profileOf(context);
    final disabled = MediaQuery.disableAnimationsOf(context);
    final duration = switch (profile.motionLevel) {
      MotionLevel.off => Duration.zero,
      MotionLevel.subtle => const Duration(milliseconds: 180),
      MotionLevel.standard => const Duration(milliseconds: 420),
      MotionLevel.showcase => const Duration(milliseconds: 520),
    };
    if (disabled || duration == Duration.zero) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.duration = duration;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final value = AppMotion.easeOut.transform(_controller.value);
        final offset = switch (widget.themeId) {
          WorldWeaverThemeId.atlasParchment => Offset(0, (1 - value) * 12),
          WorldWeaverThemeId.midnightChronicle => Offset((1 - value) * 8, 0),
          WorldWeaverThemeId.kineticEditorial => Offset((1 - value) * 24, 0),
          WorldWeaverThemeId.illuminatedCodex => Offset(0, (1 - value) * 8),
        };
        return Opacity(
          opacity: value,
          child: Transform.translate(offset: offset, child: child),
        );
      },
    );
  }
}

class _MapArtwork extends StatelessWidget {
  const _MapArtwork({
    required this.projection,
    required this.foreground,
    required this.overlay,
    required this.onOpen,
    this.showAtlasMarker = false,
  });

  final WorldHomeProjection projection;
  final Color foreground;
  final Color overlay;
  final VoidCallback onOpen;
  final bool showAtlasMarker;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _MapImage(projection: projection),
        ColoredBox(color: overlay),
        Positioned(
          left: 22,
          top: 22,
          right: 22,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Eyebrow('互动世界地图', color: foreground),
                    const SizedBox(height: 4),
                    AppText(
                      projection.map?.name ?? '世界全域图',
                      style: TextStyle(
                        color: foreground,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                key: const ValueKey('world-home-map-action'),
                tooltip: '打开互动地图',
                onPressed: onOpen,
                icon: const Icon(Icons.open_in_full),
              ),
            ],
          ),
        ),
        if (showAtlasMarker)
          Align(
            alignment: const Alignment(-0.18, 0.1),
            child: _MapMarker(label: projection.name),
          ),
        Positioned(
          left: 22,
          right: 22,
          bottom: 22,
          child: Row(
            children: [
              const Icon(Icons.explore_outlined, color: Color(0xFFE8BE83)),
              const SizedBox(width: 9),
              Expanded(
                child: AppText(
                  projection.map == null
                      ? '使用内置制图底稿 · 导入地图后会自动替换'
                      : '地图已连接当前分支状态',
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w700,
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

class _MapImage extends StatelessWidget {
  const _MapImage({required this.projection});

  final WorldHomeProjection projection;

  @override
  Widget build(BuildContext context) {
    final mapAttachment = projection.mapAttachment;
    if (mapAttachment != null) {
      return Image.memory(
        mapAttachment.content,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      );
    }
    final worldVisual = projection.worldVisualAttachment;
    final binding = projection.worldVisualBinding;
    if (worldVisual != null && binding != null) {
      return VisualAssetPreview(
        attachment: worldVisual,
        presentation: visualAssetPresentationFromBinding(binding),
      );
    }
    return Image.asset(
      'assets/themes/atlas-world-map.png',
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({
    required this.projection,
    required this.width,
    required this.height,
    required this.onTap,
    this.codex = false,
  });

  final WorldHomeProjection projection;
  final double width;
  final double height;
  final VoidCallback onTap;
  final bool codex;

  @override
  Widget build(BuildContext context) {
    final attachment = projection.leadPortraitAttachment;
    final binding = projection.leadPortraitBinding;
    return Semantics(
      button: attachment == null,
      label: attachment == null ? '上传人物肖像' : projection.leadName,
      child: InkWell(
        onTap: attachment == null ? onTap : null,
        child: Container(
          width: width,
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: codex ? const Color(0xFFE6D0A3) : const Color(0xFF24332E),
            border: Border.all(
              color: codex ? const Color(0xFFB47A18) : Colors.white24,
              width: codex ? 3 : 1,
            ),
            borderRadius: BorderRadius.circular(codex ? 2 : 8),
          ),
          child: attachment != null && binding != null
              ? VisualAssetPreview(
                  attachment: attachment,
                  presentation: visualAssetPresentationFromBinding(binding),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      color: codex ? const Color(0xFF725638) : Colors.white70,
                    ),
                    const SizedBox(height: 6),
                    AppText(
                      '上传肖像',
                      style: TextStyle(
                        color: codex ? const Color(0xFF725638) : Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Emblem extends StatelessWidget {
  const _Emblem({
    required this.projection,
    required this.size,
    required this.fallbackColor,
    required this.onTap,
  });

  final WorldHomeProjection projection;
  final double size;
  final Color fallbackColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final attachment = projection.leadEmblemAttachment;
    final binding = projection.leadEmblemBinding;
    return InkWell(
      onTap: attachment == null ? onTap : null,
      child: Container(
        width: size,
        height: size * 1.08,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: fallbackColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFC89A52), width: 2),
        ),
        child: attachment != null && binding != null
            ? VisualAssetPreview(
                attachment: attachment,
                presentation: visualAssetPresentationFromBinding(binding),
              )
            : const Icon(
                Icons.shield_outlined,
                color: Color(0xFFE6C17D),
                size: 42,
              ),
      ),
    );
  }
}

class _MidnightPortraitStage extends StatelessWidget {
  const _MidnightPortraitStage({required this.projection, required this.onTap});

  final WorldHomeProjection projection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final attachment = projection.leadPortraitAttachment;
    final binding = projection.leadPortraitBinding;
    if (attachment == null || binding == null) {
      return Align(
        alignment: Alignment.centerRight,
        child: FilledButton.tonalIcon(
          onPressed: onTap,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const AppText('上传代表肖像'),
        ),
      );
    }
    return VisualAssetPreview(
      attachment: attachment,
      presentation: visualAssetPresentationFromBinding(binding),
    );
  }
}

class _KineticPortrait extends StatelessWidget {
  const _KineticPortrait({required this.projection, required this.onTap});

  final WorldHomeProjection projection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final attachment = projection.leadPortraitAttachment;
    final binding = projection.leadPortraitBinding;
    if (attachment == null || binding == null) {
      return Container(
        color: const Color(0xFF111311),
        alignment: Alignment.center,
        child: FilledButton.tonalIcon(
          onPressed: onTap,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const AppText('上传人物主视觉'),
        ),
      );
    }
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.78,
        0.12,
        0.10,
        0,
        5,
        0.10,
        0.72,
        0.18,
        0,
        5,
        0.12,
        0.14,
        0.74,
        0,
        5,
        0,
        0,
        0,
        1,
        0,
      ]),
      child: VisualAssetPreview(
        attachment: attachment,
        presentation: visualAssetPresentationFromBinding(binding),
      ),
    );
  }
}

class _MetricStrip extends StatelessWidget {
  const _MetricStrip({
    required this.metrics,
    required this.foreground,
    required this.accent,
    required this.divider,
    this.wrap = false,
  });

  final List<WorldHomeMetric> metrics;
  final Color foreground;
  final Color accent;
  final Color divider;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final children = [
      for (var index = 0; index < metrics.length; index++) ...[
        if (index > 0 && !wrap) Container(width: 1, height: 42, color: divider),
        SizedBox(
          width: wrap ? 145 : null,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: wrap ? 0 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  metrics[index].label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground.withValues(alpha: 0.68),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  metrics[index].value,
                  style: TextStyle(
                    color: accent,
                    fontSize: 22,
                    height: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ];
    if (wrap) {
      return Wrap(spacing: 14, runSpacing: 16, children: children);
    }
    return Row(
      children: [for (final child in children) Expanded(child: child)],
    );
  }
}

class _CausalRail extends StatelessWidget {
  const _CausalRail({
    required this.events,
    required this.foreground,
    required this.accent,
    required this.panel,
  });

  final List<String> events;
  final Color foreground;
  final Color accent;
  final Color panel;

  @override
  Widget build(BuildContext context) {
    final shown = events.isEmpty
        ? const ['等待第一件正式事件']
        : events.take(5).toList();
    return Container(
      color: panel,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          for (var index = 0; index < shown.length; index++) ...[
            if (index > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.arrow_forward, size: 15, color: accent),
              ),
            Expanded(
              child: AppText(
                shown[index],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: foreground, fontSize: 11, height: 1.25),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MidnightRelationArc extends StatelessWidget {
  const _MidnightRelationArc({
    required this.relations,
    required this.emptyName,
  });

  final List<WorldHomeRelationSummary> relations;
  final String emptyName;

  @override
  Widget build(BuildContext context) {
    final shown = relations.isEmpty
        ? [
            WorldHomeRelationSummary(
              name: emptyName,
              type: '尚未建立关系',
              sentiment: '观察',
            ),
          ]
        : relations.take(5).toList(growable: false);
    return CustomPaint(
      painter: const _RelationArcPainter(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final item in shown)
            SizedBox(
              width: 150,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF19313A),
                    child: const Icon(
                      Icons.person_outline,
                      color: Color(0xFFD89A3D),
                    ),
                  ),
                  const SizedBox(height: 6),
                  AppText(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  Text(
                    item.sentiment,
                    style: TextStyle(
                      color: item.sentiment == '紧张'
                          ? const Color(0xFFE2573E)
                          : const Color(0xFF56CBC6),
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RelationArcPainter extends CustomPainter {
  const _RelationArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.05, size.height * 0.48)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.05,
        size.width * 0.72,
        size.height * 0.05,
        size.width * 0.95,
        size.height * 0.48,
      );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF56CBC6).withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _KineticEventStrip extends StatelessWidget {
  const _KineticEventStrip({required this.projection});

  final WorldHomeProjection projection;

  @override
  Widget build(BuildContext context) {
    final events = projection.causalEvents.isEmpty
        ? const ['等待事件', '建立行动者', '发起推演']
        : projection.causalEvents.take(5).toList(growable: false);
    return Container(
      color: const Color(0xFF101210),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('近期事件链：因果脉络', color: Colors.white),
          const SizedBox(height: 9),
          Expanded(
            child: Row(
              children: [
                for (var index = 0; index < events.length; index++) ...[
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: index == events.length - 1
                              ? const Color(0xFFFF3B1F)
                              : const Color(0xFF444741),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${index + 1}'.padLeft(2, '0'),
                            style: const TextStyle(
                              color: Color(0xFFFF3B1F),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 5),
                          AppText(
                            events[index],
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (index < events.length - 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5),
                      child: Icon(
                        Icons.arrow_forward,
                        color: Color(0xFFCAF018),
                        size: 15,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CodexRelationTree extends StatelessWidget {
  const _CodexRelationTree({required this.rootName, required this.relations});

  final String rootName;
  final List<WorldHomeRelationSummary> relations;

  @override
  Widget build(BuildContext context) {
    final nodes = relations.isEmpty
        ? const [
            WorldHomeRelationSummary(
              name: '等待关系',
              type: '未记录',
              sentiment: '观察',
            ),
            WorldHomeRelationSummary(
              name: '未知盟友',
              type: '未记录',
              sentiment: '观察',
            ),
            WorldHomeRelationSummary(
              name: '隐藏继承人',
              type: '未记录',
              sentiment: '观察',
            ),
          ]
        : relations.take(5).toList(growable: false);
    return CustomPaint(
      painter: _CodexTreePainter(nodeCount: nodes.length),
      child: Column(
        children: [
          _CodexNode(name: rootName, highlighted: true),
          const Spacer(),
          Wrap(
            spacing: 18,
            runSpacing: 18,
            alignment: WrapAlignment.center,
            children: [for (final item in nodes) _CodexNode(name: item.name)],
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _CodexTreePainter extends CustomPainter {
  const _CodexTreePainter({required this.nodeCount});
  final int nodeCount;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFF725638).withValues(alpha: 0.75);
    final root = Offset(size.width / 2, 62);
    final y = size.height * 0.62;
    for (var index = 0; index < nodeCount; index++) {
      final x = size.width * ((index + 1) / (nodeCount + 1));
      final path = Path()
        ..moveTo(root.dx, root.dy)
        ..lineTo(root.dx, y * 0.55)
        ..lineTo(x, y * 0.55)
        ..lineTo(x, y);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CodexTreePainter oldDelegate) =>
      oldDelegate.nodeCount != nodeCount;
}

class _CodexNode extends StatelessWidget {
  const _CodexNode({required this.name, this.highlighted = false});

  final String name;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: highlighted ? 126 : 98,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFE3C880) : const Color(0x66F4E5C4),
        border: Border.all(
          color: highlighted
              ? const Color(0xFFB47A18)
              : const Color(0xFF8D7350),
          width: highlighted ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: highlighted ? 24 : 19,
            backgroundColor: const Color(0xFF153D78),
            child: Icon(
              Icons.person_outline,
              color: const Color(0xFFF0DCB2),
              size: highlighted ? 28 : 22,
            ),
          ),
          const SizedBox(height: 6),
          AppText(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF3A2A18),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CodexClaim extends StatelessWidget {
  const _CodexClaim({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0x52F6E8C8),
        border: Border.all(color: const Color(0xFFB99A68)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            '你的主张（Claim）',
            style: TextStyle(
              color: Color(0xFF153D78),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          AppText(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _CodexPeopleGroup extends StatelessWidget {
  const _CodexPeopleGroup({
    required this.title,
    required this.color,
    required this.relations,
  });

  final String title;
  final Color color;
  final List<WorldHomeRelationSummary> relations;

  @override
  Widget build(BuildContext context) {
    final items = relations.isEmpty
        ? const ['尚未记录']
        : relations.take(3).map((item) => item.name);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0x42F6E8C8),
        border: Border.all(color: color.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(Icons.account_circle_outlined, size: 16, color: color),
                  const SizedBox(width: 5),
                  Expanded(
                    child: AppText(
                      item,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CodexNote extends StatelessWidget {
  const _CodexNote({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0x46F6E8C8),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  title,
                  style: TextStyle(color: color, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                AppText(
                  body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CodexButton extends StatelessWidget {
  const _CodexButton({
    super.key,
    required this.label,
    required this.color,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: AppText(label),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          backgroundColor: color,
          foregroundColor: const Color(0xFFF6E7C4),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(2)),
            side: BorderSide(color: Color(0xFFB47A18), width: 2),
          ),
        ),
      ),
    );
  }
}

class _DossierCard extends StatelessWidget {
  const _DossierCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xA8FFFDF6),
        border: Border.all(color: const Color(0xFFD7CDB8)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF285638)),
              const SizedBox(width: 7),
              AppText(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 9),
          child,
        ],
      ),
    );
  }
}

class _IntelligenceList extends StatelessWidget {
  const _IntelligenceList({
    required this.items,
    required this.empty,
    required this.color,
  });

  final List<String> items;
  final String empty;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final values = items.isEmpty ? [empty] : items.take(3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final value in values)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppText(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: color, fontSize: 12, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _LatestEventLine extends StatelessWidget {
  const _LatestEventLine({required this.projection});
  final WorldHomeProjection projection;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 17,
          backgroundColor: Color(0xFFE4EAD8),
          child: Icon(Icons.route_outlined, size: 18, color: Color(0xFF285638)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AppText(
            projection.causalEvents.lastOrNull ?? '尚未发生能够改变世界状态的事件。',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        AppText(
          '事件 #${projection.latestSequence}',
          style: const TextStyle(color: Color(0xFF777465), fontSize: 11),
        ),
      ],
    );
  }
}

class _StatusSeal extends StatelessWidget {
  const _StatusSeal({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE5EBDD),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF9FAF98)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, size: 8, color: Color(0xFF285638)),
          const SizedBox(width: 6),
          AppText(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF285638),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapMarker extends StatelessWidget {
  const _MapMarker({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE6B873), width: 2),
            color: const Color(0x55285638),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.location_on,
            color: Color(0xFFF6D79D),
            size: 34,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          color: const Color(0xB5223828),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: AppText(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFF7EFD9),
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _DarkMicroPanel extends StatelessWidget {
  const _DarkMicroPanel({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xC90A1A22),
        border: Border.all(color: const Color(0xFF27434C)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }
}

class _BlackPanel extends StatelessWidget {
  const _BlackPanel({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      color: const Color(0xE9101210),
      child: child,
    );
  }
}

class _KineticDataRow extends StatelessWidget {
  const _KineticDataRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: AppText(label, style: const TextStyle(fontSize: 12))),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF143CFF),
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimarySceneAction extends StatelessWidget {
  const _PrimarySceneAction({
    super.key,
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.large = false,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: AppText(label),
        style: FilledButton.styleFrom(
          minimumSize: Size.fromHeight(large ? 76 : 52),
          backgroundColor: background,
          foregroundColor: foreground,
          shape: const RoundedRectangleBorder(),
          textStyle: TextStyle(
            fontSize: large ? 19 : 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _OutlinedSceneAction extends StatelessWidget {
  const _OutlinedSceneAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: AppText(label),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: const RoundedRectangleBorder(),
        ),
      ),
    );
  }
}

class _KineticSecondaryAction extends StatelessWidget {
  const _KineticSecondaryAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.hub_outlined),
      label: AppText(label),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(82),
        backgroundColor: const Color(0xFFF4F2EA),
        foregroundColor: const Color(0xFF101210),
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: Color(0xFF101210), width: 2),
        ),
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text, {this.color = const Color(0xFF285638)});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppText(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.2,
      ),
    );
  }
}
