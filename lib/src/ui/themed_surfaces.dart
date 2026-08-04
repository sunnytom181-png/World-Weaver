import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/appearance.dart';
import 'world_weaver_theme.dart';

/// A lightweight, non-interactive layer that gives each equal-level theme its
/// own workspace silhouette without changing navigation or page geometry.
class WWThemedBackdrop extends StatelessWidget {
  const WWThemedBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = WorldWeaverThemeScope.tokensOf(context);
    return ColoredBox(
      color: tokens.canvas,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _WorkspaceBackdropPainter(tokens),
          child: child,
        ),
      ),
    );
  }
}

class WWThemeEdge extends StatelessWidget {
  const WWThemeEdge({super.key, this.height = 5});

  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = WorldWeaverThemeScope.tokensOf(context);
    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: _ThemeEdgePainter(tokens),
        size: Size.infinite,
      ),
    );
  }
}

class _WorkspaceBackdropPainter extends CustomPainter {
  const _WorkspaceBackdropPainter(this.tokens);

  final WorldWeaverThemeTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final strength = tokens.decorationStrength.clamp(0.0, 1.0);
    switch (tokens.themeId) {
      case WorldWeaverThemeId.atlasParchment:
        _paintAtlas(canvas, size, strength);
      case WorldWeaverThemeId.midnightChronicle:
        _paintMidnight(canvas, size, strength);
      case WorldWeaverThemeId.kineticEditorial:
        _paintKinetic(canvas, size, strength);
      case WorldWeaverThemeId.illuminatedCodex:
        _paintCodex(canvas, size, strength);
    }
  }

  void _paintAtlas(Canvas canvas, Size size, double strength) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = tokens.primary.withValues(alpha: 0.045 * strength);
    final center = Offset(size.width * 0.78, size.height * 0.28);
    for (var index = 0; index < 7; index++) {
      final radius = 90.0 + index * 42;
      canvas.drawOval(
        Rect.fromCenter(center: center, width: radius * 1.7, height: radius),
        line,
      );
    }
    final route = Path()
      ..moveTo(size.width * 0.08, size.height * 0.82)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.64,
        size.width * 0.5,
        size.height * 0.9,
        size.width * 0.9,
        size.height * 0.72,
      );
    canvas.drawPath(
      route,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = tokens.accent.withValues(alpha: 0.08 * strength),
    );
  }

  void _paintMidnight(Canvas canvas, Size size, double strength) {
    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              tokens.primary.withValues(alpha: 0.12 * strength),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.72, size.height * 0.26),
              radius: math.min(size.width, size.height) * 0.55,
            ),
          );
    canvas.drawRect(Offset.zero & size, glow);
    final constellation = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = tokens.glow.withValues(alpha: 0.06 * strength);
    final arcCenter = Offset(size.width * 0.88, size.height * 0.5);
    for (var index = 0; index < 5; index++) {
      final radius = 120.0 + index * 70;
      canvas.drawArc(
        Rect.fromCircle(center: arcCenter, radius: radius),
        math.pi * 0.76,
        math.pi * 0.82,
        false,
        constellation,
      );
    }
  }

  void _paintKinetic(Canvas canvas, Size size, double strength) {
    final blue = Paint()
      ..color = tokens.primary.withValues(alpha: 0.045 * strength);
    final slice = Path()
      ..moveTo(size.width * 0.68, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.42)
      ..lineTo(size.width * 0.9, size.height * 0.38)
      ..lineTo(size.width * 0.84, size.height * 0.55)
      ..lineTo(size.width * 0.72, size.height * 0.48)
      ..close();
    canvas.drawPath(slice, blue);
    canvas.drawRect(
      Rect.fromLTWH(
        0,
        size.height * 0.72,
        size.width * 0.006,
        size.height * 0.2,
      ),
      Paint()..color = tokens.danger.withValues(alpha: 0.7 * strength),
    );
    final grid = Paint()
      ..strokeWidth = 1
      ..color = tokens.ink.withValues(alpha: 0.025 * strength);
    const gap = 48.0;
    for (var x = 0.0; x < size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  void _paintCodex(Canvas canvas, Size size, double strength) {
    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = tokens.accent.withValues(alpha: 0.12 * strength);
    canvas.drawRect(
      Rect.fromLTWH(10, 10, size.width - 20, size.height - 20),
      frame,
    );
    canvas.drawRect(
      Rect.fromLTWH(15, 15, size.width - 30, size.height - 30),
      frame..color = tokens.primary.withValues(alpha: 0.07 * strength),
    );
    final crease = Paint()
      ..shader =
          LinearGradient(
            colors: [
              Colors.transparent,
              tokens.ink.withValues(alpha: 0.035 * strength),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromLTWH(size.width * 0.48, 0, size.width * 0.04, size.height),
          );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.48, 0, size.width * 0.04, size.height),
      crease,
    );
  }

  @override
  bool shouldRepaint(covariant _WorkspaceBackdropPainter oldDelegate) =>
      oldDelegate.tokens.themeId != tokens.themeId ||
      oldDelegate.tokens.canvas != tokens.canvas ||
      oldDelegate.tokens.primary != tokens.primary ||
      oldDelegate.tokens.accent != tokens.accent ||
      oldDelegate.tokens.danger != tokens.danger ||
      oldDelegate.tokens.decorationStrength != tokens.decorationStrength;
}

class _ThemeEdgePainter extends CustomPainter {
  const _ThemeEdgePainter(this.tokens);

  final WorldWeaverThemeTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    switch (tokens.themeId) {
      case WorldWeaverThemeId.atlasParchment:
        canvas.drawRect(
          Offset.zero & size,
          Paint()
            ..shader = LinearGradient(
              colors: [tokens.primary, tokens.accent, tokens.primary],
            ).createShader(Offset.zero & size),
        );
      case WorldWeaverThemeId.midnightChronicle:
        canvas.drawRect(
          Offset.zero & size,
          Paint()
            ..shader = LinearGradient(
              colors: [
                Colors.transparent,
                tokens.glow,
                tokens.accent,
                Colors.transparent,
              ],
            ).createShader(Offset.zero & size),
        );
      case WorldWeaverThemeId.kineticEditorial:
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width * 0.78, size.height),
          Paint()..color = tokens.primary,
        );
        canvas.drawRect(
          Rect.fromLTWH(size.width * 0.78, 0, size.width * 0.22, size.height),
          Paint()..color = tokens.danger,
        );
      case WorldWeaverThemeId.illuminatedCodex:
        canvas.drawRect(Offset.zero & size, Paint()..color = tokens.accent);
        canvas.drawRect(
          Rect.fromLTWH(0, size.height * 0.35, size.width, size.height * 0.3),
          Paint()..color = tokens.primary,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _ThemeEdgePainter oldDelegate) =>
      oldDelegate.tokens.themeId != tokens.themeId ||
      oldDelegate.tokens.primary != tokens.primary ||
      oldDelegate.tokens.accent != tokens.accent ||
      oldDelegate.tokens.danger != tokens.danger;
}
