import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/portrait_matting_service.dart';
import '../localization/app_locale.dart';
import '../state/providers.dart';

Future<Uint8List?> showManualMatteEditor(
  BuildContext context, {
  required Uint8List transparentPng,
}) async {
  final codec = await ui.instantiateImageCodec(transparentPng);
  final frame = await codec.getNextFrame();
  final imageSize = Size(
    frame.image.width.toDouble(),
    frame.image.height.toDouble(),
  );
  frame.image.dispose();
  codec.dispose();
  if (!context.mounted) return null;
  return showDialog<Uint8List>(
    context: context,
    builder: (context) => _ManualMatteEditor(
      transparentPng: transparentPng,
      imageSize: imageSize,
    ),
  );
}

class _ManualMatteEditor extends ConsumerStatefulWidget {
  const _ManualMatteEditor({
    required this.transparentPng,
    required this.imageSize,
  });

  final Uint8List transparentPng;
  final Size imageSize;

  @override
  ConsumerState<_ManualMatteEditor> createState() => _ManualMatteEditorState();
}

class _ManualMatteEditorState extends ConsumerState<_ManualMatteEditor> {
  final _strokes = <AlphaBrushStroke>[];
  var _restore = false;
  var _radius = 0.035;
  var _saving = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(20),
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
                          '手工修正透明边缘',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const AppText('直接在人物边缘涂抹；绿色恢复，红色擦除。原图不会被覆盖。'),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.auto_fix_off_outlined),
                        label: AppText('擦除'),
                      ),
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.restore),
                        label: AppText('恢复'),
                      ),
                    ],
                    selected: {_restore},
                    onSelectionChanged: _saving
                        ? null
                        : (value) => setState(() => _restore = value.single),
                  ),
                  const AppText('画笔'),
                  SizedBox(
                    width: 180,
                    child: Slider(
                      value: _radius,
                      min: 0.008,
                      max: 0.12,
                      onChanged: _saving
                          ? null
                          : (value) => setState(() => _radius = value),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _saving || _strokes.isEmpty
                        ? null
                        : () => setState(() => _strokes.removeLast()),
                    icon: const Icon(Icons.undo),
                    label: const AppText('撤销一笔'),
                  ),
                  TextButton(
                    onPressed: _saving || _strokes.isEmpty
                        ? null
                        : () => setState(_strokes.clear),
                    child: const AppText('清空笔迹'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
                    final fitted = applyBoxFit(
                      BoxFit.contain,
                      widget.imageSize,
                      size,
                    );
                    final imageRect = Alignment.center.inscribe(
                      fitted.destination,
                      Offset.zero & size,
                    );
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ColoredBox(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onPanStart: _saving
                              ? null
                              : (details) =>
                                    _paint(details.localPosition, imageRect),
                          onPanUpdate: _saving
                              ? null
                              : (details) =>
                                    _paint(details.localPosition, imageRect),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CustomPaint(painter: const _CheckerPainter()),
                              Image.memory(
                                widget.transparentPng,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.medium,
                              ),
                              IgnorePointer(
                                child: CustomPaint(
                                  painter: _BrushPreviewPainter(
                                    _strokes,
                                    imageRect,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const AppText('取消'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _saving || _strokes.isEmpty ? null : _save,
                    icon: _saving
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: const AppText('应用修边'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _paint(Offset point, Rect imageRect) {
    if (imageRect.isEmpty || !imageRect.contains(point)) return;
    setState(() {
      _strokes.add(
        AlphaBrushStroke(
          x: ((point.dx - imageRect.left) / imageRect.width).clamp(0, 1),
          y: ((point.dy - imageRect.top) / imageRect.height).clamp(0, 1),
          radius: _radius,
          restore: _restore,
        ),
      );
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final refined = await ref
          .read(portraitMattingServiceProvider)
          .refineAlpha(widget.transparentPng, List.of(_strokes));
      if (mounted) Navigator.pop(context, refined);
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: AppText(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _CheckerPainter extends CustomPainter {
  const _CheckerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 18.0;
    final light = Paint()..color = const Color(0xFFE1E1E1);
    final dark = Paint()..color = const Color(0xFFC9C9C9);
    for (var y = 0.0, row = 0; y < size.height; y += cell, row++) {
      for (var x = 0.0, column = 0; x < size.width; x += cell, column++) {
        canvas.drawRect(
          Rect.fromLTWH(x, y, cell, cell),
          (row + column).isEven ? light : dark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CheckerPainter oldDelegate) => false;
}

class _BrushPreviewPainter extends CustomPainter {
  const _BrushPreviewPainter(this.strokes, this.imageRect);

  final List<AlphaBrushStroke> strokes;
  final Rect imageRect;

  @override
  void paint(Canvas canvas, Size size) {
    final shortest = imageRect.shortestSide;
    for (final stroke in strokes) {
      canvas.drawCircle(
        Offset(
          imageRect.left + stroke.x * imageRect.width,
          imageRect.top + stroke.y * imageRect.height,
        ),
        stroke.radius * shortest,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = (stroke.restore ? Colors.greenAccent : Colors.redAccent)
              .withValues(alpha: 0.72),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BrushPreviewPainter oldDelegate) => true;
}
