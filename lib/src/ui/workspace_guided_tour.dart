import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import 'package:flutter/services.dart';

import 'motion.dart';

class WorkspaceTourStep {
  const WorkspaceTourStep({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.hint,
    required this.pageIndex,
    required this.targetKey,
  });

  final String eyebrow;
  final String title;
  final String body;
  final String hint;
  final int pageIndex;
  final GlobalKey targetKey;
}

class WorkspaceGuidedTour extends StatelessWidget {
  const WorkspaceGuidedTour({
    super.key,
    required this.step,
    required this.stepIndex,
    required this.stepCount,
    required this.onPrevious,
    required this.onNext,
    required this.onExit,
  });

  final WorkspaceTourStep step;
  final int stepIndex;
  final int stepCount;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): onExit,
        const SingleActivator(LogicalKeyboardKey.arrowRight): onNext,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): ?onPrevious,
      },
      child: Focus(
        autofocus: true,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: '界面导览，第 ${stepIndex + 1} 步，共 $stepCount 步：${step.title}',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              final target = _targetRect(context, size);
              return Stack(
                children: [
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {},
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
                        duration: reduceMotion
                            ? Duration.zero
                            : AppMotion.standard,
                        curve: AppMotion.easeOut,
                        builder: (context, value, child) => CustomPaint(
                          painter: _SpotlightPainter(
                            target: target,
                            scrimOpacity: 0.74 * value,
                            borderOpacity: value,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _CoachCardPosition(
                    target: target,
                    child: SoftSwap(
                      child: _CoachCard(
                        key: ValueKey(stepIndex),
                        step: step,
                        stepIndex: stepIndex,
                        stepCount: stepCount,
                        onPrevious: onPrevious,
                        onNext: onNext,
                        onExit: onExit,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Rect _targetRect(BuildContext overlayContext, Size overlaySize) {
    final renderObject = step.targetKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize) {
      return Rect.fromLTRB(
        16,
        84,
        math.max(17, overlaySize.width - 16),
        math.max(85, overlaySize.height - 96),
      );
    }
    final overlayRender = overlayContext.findRenderObject();
    final overlayOrigin =
        overlayRender is RenderBox &&
            overlayRender.attached &&
            overlayRender.hasSize
        ? overlayRender.localToGlobal(Offset.zero)
        : Offset.zero;
    final origin = renderObject.localToGlobal(Offset.zero) - overlayOrigin;
    final raw = (origin & renderObject.size).inflate(7);
    return Rect.fromLTRB(
      raw.left.clamp(7.0, math.max(7.0, overlaySize.width - 8)),
      raw.top.clamp(7.0, math.max(7.0, overlaySize.height - 8)),
      raw.right.clamp(8.0, math.max(8.0, overlaySize.width - 7)),
      raw.bottom.clamp(8.0, math.max(8.0, overlaySize.height - 7)),
    );
  }
}

class _CoachCardPosition extends StatelessWidget {
  const _CoachCardPosition({required this.target, required this.child});

  final Rect target;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final compact = size.width < 720 || textScale > 1.3;
    final maxHeight = math.max(220.0, math.min(390.0, size.height - 32));

    if (compact) {
      final targetIsLow = target.center.dy > size.height * 0.58;
      return Positioned(
        left: 16,
        right: 16,
        top: targetIsLow ? 16 : null,
        bottom: targetIsLow ? null : 16,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: child,
        ),
      );
    }

    final targetIsNarrowLeft = target.right < 240 && target.width < 190;
    if (targetIsNarrowLeft) {
      return Positioned(
        left: target.right + 18,
        top: (target.center.dy - 160).clamp(24.0, size.height - maxHeight - 24),
        width: math.min(390, size.width - target.right - 42),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: child,
        ),
      );
    }
    return Positioned(
      right: 24,
      bottom: 24,
      width: math.min(390, size.width - 48),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: child,
      ),
    );
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({
    super.key,
    required this.step,
    required this.stepIndex,
    required this.stepCount,
    required this.onPrevious,
    required this.onNext,
    required this.onExit,
  });

  final WorkspaceTourStep step;
  final int stepIndex;
  final int stepCount;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLast = stepIndex == stepCount - 1;
    return Material(
      elevation: 18,
      shadowColor: colors.shadow.withValues(alpha: 0.34),
      color: colors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 14, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              step.eyebrow,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: colors.primary,
                                    letterSpacing: 0.4,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            AppText(
                              step.title,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: appText(context, '退出教程'),
                        onPressed: onExit,
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppText(
                    step.body,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.touch_app_outlined,
                          size: 20,
                          color: colors.onSecondaryContainer,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: AppText(
                            step.hint,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: colors.onSecondaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 14, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: (stepIndex + 1) / stepCount,
                  minHeight: 3,
                  borderRadius: BorderRadius.circular(99),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AppText(
                      '${stepIndex + 1} / $stepCount',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (onPrevious != null)
                      TextButton(
                        onPressed: onPrevious,
                        child: const AppText('上一步'),
                      ),
                    PressableScale(
                      child: FilledButton.icon(
                        onPressed: onNext,
                        icon: Icon(
                          isLast ? Icons.check : Icons.arrow_forward,
                          size: 18,
                        ),
                        label: AppText(isLast ? '完成教程' : '下一步'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter({
    required this.target,
    required this.scrimOpacity,
    required this.borderOpacity,
    required this.color,
  });

  final Rect target;
  final double scrimOpacity;
  final double borderOpacity;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final spotlight = RRect.fromRectAndRadius(
      target,
      const Radius.circular(16),
    );
    final scrim = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(spotlight);
    canvas.drawPath(
      scrim,
      Paint()..color = Colors.black.withValues(alpha: scrimOpacity),
    );
    canvas.drawRRect(
      spotlight,
      Paint()
        ..color = color.withValues(alpha: borderOpacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) {
    return target != oldDelegate.target ||
        scrimOpacity != oldDelegate.scrimOpacity ||
        borderOpacity != oldDelegate.borderOpacity ||
        color != oldDelegate.color;
  }
}
