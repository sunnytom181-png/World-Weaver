import 'package:flutter/material.dart';

import '../../domain/appearance.dart';
import '../../localization/app_locale.dart';
import '../theme_composition.dart';
import '../world_weaver_theme.dart';

enum WorkspaceFeatureKind {
  map,
  graph,
  simulation,
  writing,
  communication,
  appearance,
}

/// A shared semantic stage for the non-home workspaces.
///
/// The feature owns its data and controls; the active theme owns the visual
/// hierarchy around it. This keeps operations stable while allowing the four
/// themes to use genuinely different compositions instead of a palette swap.
class WWWorkspaceFeatureScene extends StatelessWidget {
  const WWWorkspaceFeatureScene({
    super.key,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.child,
    this.actions = const [],
  });

  final WorkspaceFeatureKind kind;
  final String title;
  final String subtitle;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final profile = WorldWeaverThemeScope.profileOf(context);
    final tokens = WorldWeaverThemeScope.tokensOf(context);
    final spec = ThemeCompositionSpec.forTheme(profile.themeId);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final scene = switch (spec.workspaceFeature) {
          WorkspaceFeatureComposition.atlasDossierRail => _AtlasFeatureScene(
            kind: kind,
            title: title,
            subtitle: subtitle,
            actions: actions,
            compact: compact,
            tokens: tokens,
            child: child,
          ),
          WorkspaceFeatureComposition.midnightHud => _MidnightFeatureScene(
            kind: kind,
            title: title,
            subtitle: subtitle,
            actions: actions,
            compact: compact,
            tokens: tokens,
            child: child,
          ),
          WorkspaceFeatureComposition.kineticManifest => _KineticFeatureScene(
            kind: kind,
            title: title,
            subtitle: subtitle,
            actions: actions,
            compact: compact,
            tokens: tokens,
            child: child,
          ),
          WorkspaceFeatureComposition.codexLeaf => _CodexFeatureScene(
            kind: kind,
            title: title,
            subtitle: subtitle,
            actions: actions,
            compact: compact,
            tokens: tokens,
            child: child,
          ),
        };
        return _FeatureSceneEntrance(
          key: ValueKey('${profile.themeId.name}-${kind.name}'),
          themeId: profile.themeId,
          child: scene,
        );
      },
    );
  }
}

class WWThemeCompositionThumbnail extends StatelessWidget {
  const WWThemeCompositionThumbnail({
    super.key,
    required this.themeId,
    required this.tokens,
  });

  final WorldWeaverThemeId themeId;
  final WorldWeaverThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 54,
        child: switch (themeId) {
          WorldWeaverThemeId.atlasParchment => Row(
            children: [
              Expanded(
                flex: 5,
                child: _AssetPanel(
                  asset: 'assets/themes/atlas-world-map.png',
                  color: tokens.primary,
                  opacity: .76,
                ),
              ),
              Expanded(
                flex: 4,
                child: ColoredBox(
                  color: tokens.panel,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: _MiniLines(color: tokens.primary),
                  ),
                ),
              ),
            ],
          ),
          WorldWeaverThemeId.midnightChronicle => Stack(
            fit: StackFit.expand,
            children: [
              _AssetPanel(
                asset: 'assets/themes/atlas-world-map.png',
                color: tokens.canvas,
                opacity: .42,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: .5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, tokens.primary],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                bottom: 7,
                right: 34,
                child: _MiniLines(color: tokens.accent),
              ),
            ],
          ),
          WorldWeaverThemeId.kineticEditorial => Row(
            children: [
              Expanded(
                flex: 4,
                child: ColoredBox(
                  color: tokens.primary,
                  child: const SizedBox.expand(),
                ),
              ),
              Expanded(
                flex: 5,
                child: ColoredBox(
                  color: tokens.panel,
                  child: Stack(
                    children: [
                      Positioned(
                        right: 0,
                        top: 0,
                        width: 10,
                        height: 18,
                        child: ColoredBox(color: tokens.danger),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(7),
                        child: _MiniLines(color: tokens.ink),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          WorldWeaverThemeId.illuminatedCodex => Stack(
            fit: StackFit.expand,
            children: [
              const Image(
                image: AssetImage('assets/themes/illuminated-codex-spread.png'),
                fit: BoxFit.cover,
              ),
              Center(child: Container(width: 1, color: tokens.border)),
              Padding(
                padding: const EdgeInsets.all(8),
                child: _MiniLines(color: tokens.primary),
              ),
            ],
          ),
        },
      ),
    );
  }
}

class _AtlasFeatureScene extends StatelessWidget {
  const _AtlasFeatureScene({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.compact,
    required this.tokens,
    required this.child,
  });

  final WorkspaceFeatureKind kind;
  final String title;
  final String subtitle;
  final List<Widget> actions;
  final bool compact;
  final WorldWeaverThemeTokens tokens;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final header = _FeatureHeader(
      eyebrow: 'WORLD ATLAS · ${_kindCode(kind)}',
      title: title,
      subtitle: subtitle,
      actions: actions,
      ink: tokens.ink,
      accent: tokens.primary,
      vertical: !compact,
    );
    final body = Container(
      decoration: BoxDecoration(
        color: tokens.panel.withValues(alpha: .94),
        border: Border.all(color: tokens.accent.withValues(alpha: .72)),
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(type: MaterialType.transparency, child: child),
    );
    return Container(
      key: ValueKey('feature-scene-atlasParchment-${kind.name}'),
      color: tokens.canvas,
      padding: EdgeInsets.all(compact ? 8 : 14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: .08,
            child: Image.asset(
              'assets/themes/atlas-world-map.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerLeft,
            ),
          ),
          if (compact)
            Column(
              children: [
                SizedBox(height: 92, child: header),
                const SizedBox(height: 8),
                Expanded(child: body),
              ],
            )
          else
            Row(
              children: [
                SizedBox(width: 214, child: header),
                const SizedBox(width: 12),
                Expanded(child: body),
              ],
            ),
        ],
      ),
    );
  }
}

class _MidnightFeatureScene extends StatelessWidget {
  const _MidnightFeatureScene({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.compact,
    required this.tokens,
    required this.child,
  });

  final WorkspaceFeatureKind kind;
  final String title;
  final String subtitle;
  final List<Widget> actions;
  final bool compact;
  final WorldWeaverThemeTokens tokens;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final headerHeight = compact ? 100.0 : 86.0;
    return Container(
      key: ValueKey('feature-scene-midnightChronicle-${kind.name}'),
      color: tokens.canvas,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: .18,
            child: Image.asset(
              'assets/themes/atlas-world-map.png',
              fit: BoxFit.cover,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tokens.canvas.withValues(alpha: .72),
                  tokens.canvas.withValues(alpha: .96),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 8 : 16,
              headerHeight + 8,
              compact ? 8 : 16,
              compact ? 8 : 14,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: tokens.panel.withValues(alpha: .78),
                border: Border.all(color: tokens.border.withValues(alpha: .8)),
                borderRadius: BorderRadius.circular(3),
              ),
              clipBehavior: Clip.antiAlias,
              child: Material(type: MaterialType.transparency, child: child),
            ),
          ),
          Positioned(
            left: compact ? 14 : 24,
            right: compact ? 14 : 24,
            top: 10,
            height: headerHeight - 12,
            child: _FeatureHeader(
              eyebrow: 'LIVE CHRONICLE / ${_kindCode(kind)}',
              title: title,
              subtitle: subtitle,
              actions: actions,
              ink: tokens.ink,
              accent: tokens.accent,
              vertical: false,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: headerHeight,
            height: 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    tokens.accent,
                    tokens.primary,
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KineticFeatureScene extends StatelessWidget {
  const _KineticFeatureScene({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.compact,
    required this.tokens,
    required this.child,
  });

  final WorkspaceFeatureKind kind;
  final String title;
  final String subtitle;
  final List<Widget> actions;
  final bool compact;
  final WorldWeaverThemeTokens tokens;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final header = Container(
      color: tokens.primary,
      padding: EdgeInsets.all(compact ? 14 : 20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: 0,
            top: 0,
            width: compact ? 14 : 22,
            height: compact ? 28 : 42,
            child: ColoredBox(color: tokens.danger),
          ),
          _FeatureHeader(
            eyebrow: 'WW // ${_kindCode(kind)}',
            title: title,
            subtitle: subtitle,
            actions: actions,
            ink: _contrast(tokens.primary),
            accent: tokens.danger,
            vertical: !compact,
          ),
        ],
      ),
    );
    final body = Container(
      decoration: BoxDecoration(
        color: tokens.canvas,
        border: Border.all(color: tokens.ink, width: 2),
      ),
      clipBehavior: Clip.hardEdge,
      child: Material(type: MaterialType.transparency, child: child),
    );
    return Container(
      key: ValueKey('feature-scene-kineticEditorial-${kind.name}'),
      color: tokens.canvas,
      padding: EdgeInsets.all(compact ? 7 : 12),
      child: compact
          ? Column(
              children: [
                SizedBox(height: 108, child: header),
                const SizedBox(height: 7),
                Expanded(child: body),
              ],
            )
          : Row(
              children: [
                SizedBox(width: 228, child: header),
                const SizedBox(width: 10),
                Expanded(child: body),
              ],
            ),
    );
  }
}

class _CodexFeatureScene extends StatelessWidget {
  const _CodexFeatureScene({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.compact,
    required this.tokens,
    required this.child,
  });

  final WorkspaceFeatureKind kind;
  final String title;
  final String subtitle;
  final List<Widget> actions;
  final bool compact;
  final WorldWeaverThemeTokens tokens;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final header = _FeatureHeader(
      eyebrow: 'ILLUMINATED LEAF · ${_kindCode(kind)}',
      title: title,
      subtitle: subtitle,
      actions: actions,
      ink: tokens.ink,
      accent: tokens.primary,
      vertical: !compact,
    );
    return Container(
      key: ValueKey('feature-scene-illuminatedCodex-${kind.name}'),
      color: const Color(0xff16130e),
      padding: EdgeInsets.all(compact ? 5 : 12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/themes/illuminated-codex-spread.png',
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 12 : 30,
              compact ? 12 : 28,
              compact ? 12 : 30,
              compact ? 12 : 26,
            ),
            child: compact
                ? Column(
                    children: [
                      Container(
                        height: 96,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: tokens.panel.withValues(alpha: .9),
                          border: Border.all(
                            color: tokens.accent.withValues(alpha: .55),
                          ),
                        ),
                        child: header,
                      ),
                      const SizedBox(height: 7),
                      Expanded(
                        child: _CodexBody(tokens: tokens, child: child),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      SizedBox(width: 222, child: header),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _CodexBody(tokens: tokens, child: child),
                      ),
                    ],
                  ),
          ),
          if (!compact)
            Positioned(
              left: 248,
              top: 22,
              bottom: 22,
              width: 2,
              child: ColoredBox(color: tokens.border.withValues(alpha: .65)),
            ),
        ],
      ),
    );
  }
}

class _CodexBody extends StatelessWidget {
  const _CodexBody({required this.tokens, required this.child});

  final WorldWeaverThemeTokens tokens;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: tokens.panel.withValues(alpha: .9),
        border: Border.all(color: tokens.accent.withValues(alpha: .7)),
        borderRadius: BorderRadius.circular(2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

class _FeatureHeader extends StatelessWidget {
  const _FeatureHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.ink,
    required this.accent,
    required this.vertical,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final List<Widget> actions;
  final Color ink;
  final Color accent;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final text = Column(
      mainAxisAlignment: vertical
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          eyebrow,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: accent,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 5),
        AppText(
          title,
          maxLines: vertical ? 3 : 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: ink,
            fontSize: vertical ? 25 : 21,
            height: 1.05,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        AppText(
          subtitle,
          maxLines: vertical ? 5 : 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: ink.withValues(alpha: .68),
            fontSize: 11,
          ),
        ),
      ],
    );
    if (vertical) {
      return Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: text),
            if (actions.isNotEmpty)
              Wrap(spacing: 6, runSpacing: 6, children: actions),
          ],
        ),
      );
    }
    return Row(
      children: [
        Expanded(child: text),
        if (actions.isNotEmpty) ...[
          const SizedBox(width: 10),
          Wrap(spacing: 6, runSpacing: 6, children: actions),
        ],
      ],
    );
  }
}

class _FeatureSceneEntrance extends StatefulWidget {
  const _FeatureSceneEntrance({
    super.key,
    required this.themeId,
    required this.child,
  });

  final WorldWeaverThemeId themeId;
  final Widget child;

  @override
  State<_FeatureSceneEntrance> createState() => _FeatureSceneEntranceState();
}

class _FeatureSceneEntranceState extends State<_FeatureSceneEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final profile = WorldWeaverThemeScope.profileOf(context);
    final disabled = MediaQuery.disableAnimationsOf(context);
    final duration = switch (profile.motionLevel) {
      MotionLevel.off => Duration.zero,
      MotionLevel.subtle => const Duration(milliseconds: 160),
      MotionLevel.standard => const Duration(milliseconds: 360),
      MotionLevel.showcase => const Duration(milliseconds: 500),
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
        final value = Curves.easeOutCubic.transform(_controller.value);
        final offset = switch (widget.themeId) {
          WorldWeaverThemeId.atlasParchment => Offset(0, (1 - value) * 10),
          WorldWeaverThemeId.midnightChronicle => Offset((1 - value) * 7, 0),
          WorldWeaverThemeId.kineticEditorial => Offset((1 - value) * 22, 0),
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

class _AssetPanel extends StatelessWidget {
  const _AssetPanel({
    required this.asset,
    required this.color,
    required this.opacity,
  });

  final String asset;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: ColorFilter.mode(
        color.withValues(alpha: 1 - opacity),
        BlendMode.srcATop,
      ),
      child: Image.asset(asset, fit: BoxFit.cover),
    );
  }
}

class _MiniLines extends StatelessWidget {
  const _MiniLines({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 46, height: 5, color: color),
        const SizedBox(height: 5),
        Container(width: 62, height: 2, color: color.withValues(alpha: .5)),
        const SizedBox(height: 4),
        Container(width: 34, height: 2, color: color.withValues(alpha: .35)),
      ],
    );
  }
}

String _kindCode(WorkspaceFeatureKind kind) => switch (kind) {
  WorkspaceFeatureKind.map => 'MAP',
  WorkspaceFeatureKind.graph => 'GRAPH',
  WorkspaceFeatureKind.simulation => 'RUN',
  WorkspaceFeatureKind.writing => 'MANUSCRIPT',
  WorkspaceFeatureKind.communication => 'COMMS',
  WorkspaceFeatureKind.appearance => 'THEME LAB',
};

Color _contrast(Color color) =>
    ThemeData.estimateBrightnessForColor(color) == Brightness.dark
    ? Colors.white
    : Colors.black;
