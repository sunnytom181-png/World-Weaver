import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:image/image.dart' as image;

class PortraitMattingException implements Exception {
  const PortraitMattingException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PortraitMattingService {
  PortraitMattingService({OnnxRuntime? runtime})
    : _runtime = runtime ?? OnnxRuntime();

  static const modelAsset =
      'assets/models/modnet_photographic_portrait_matting.onnx';
  static const modelVersion = 'MODNet-ONNX-512-07c308cf0fc7e6e8';

  final OnnxRuntime _runtime;
  OrtSession? _session;
  Future<Uint8List>? _activeJob;

  bool get isReady => _session != null;

  Future<Uint8List> removeBackground(
    Uint8List sourceBytes, {
    double alphaThreshold = 0.08,
    double edgeFeather = 0.08,
  }) {
    if (_activeJob != null) {
      throw const PortraitMattingException('已有一张图片正在本地抠图，请稍候');
    }
    final job = _removeBackground(
      sourceBytes,
      alphaThreshold: alphaThreshold.clamp(0, 0.95),
      edgeFeather: edgeFeather.clamp(0, 1),
    );
    _activeJob = job;
    return job.whenComplete(() => _activeJob = null);
  }

  Future<Uint8List> _removeBackground(
    Uint8List sourceBytes, {
    required double alphaThreshold,
    required double edgeFeather,
  }) async {
    final prepared = await Isolate.run(() => prepareModnetInput(sourceBytes));
    final session = await _loadSession();
    OrtValue? input;
    Map<String, OrtValue>? outputs;
    try {
      input = await OrtValue.fromList(prepared.tensor, const [1, 3, 512, 512]);
      outputs = await session.run({'input': input});
      final output = outputs['output'];
      if (output == null) {
        throw const PortraitMattingException('抠图模型没有返回透明蒙版');
      }
      final flattened = await output.asFlattenedList();
      if (flattened.length != 512 * 512) {
        throw PortraitMattingException('抠图蒙版尺寸异常：${flattened.length}');
      }
      final matte = Float32List.fromList(
        flattened.map((value) => (value as num).toDouble()).toList(),
      );
      return Isolate.run(
        () => composePortraitAlphaPng(
          prepared.sourcePng,
          matte,
          alphaThreshold: alphaThreshold,
          edgeFeather: edgeFeather,
        ),
      );
    } on PortraitMattingException {
      rethrow;
    } on Object catch (error) {
      throw PortraitMattingException('本地抠图失败：$error');
    } finally {
      if (outputs != null) {
        for (final output in outputs.values) {
          await output.dispose();
        }
      }
      await input?.dispose();
    }
  }

  Future<OrtSession> _loadSession() async {
    final existing = _session;
    if (existing != null) return existing;
    try {
      return _session = await _runtime.createSessionFromAsset(
        modelAsset,
        options: OrtSessionOptions(
          intraOpNumThreads: 2,
          interOpNumThreads: 1,
          useArena: true,
        ),
      );
    } on Object catch (error) {
      throw PortraitMattingException('无法加载本地 MODNet 模型：$error');
    }
  }

  Future<void> dispose() async {
    await _session?.close();
    _session = null;
  }

  Future<Uint8List> refineAlpha(
    Uint8List transparentPng,
    List<AlphaBrushStroke> strokes,
  ) {
    if (strokes.isEmpty) return Future.value(transparentPng);
    return Isolate.run(() => applyAlphaBrushStrokes(transparentPng, strokes));
  }
}

class AlphaBrushStroke {
  const AlphaBrushStroke({
    required this.x,
    required this.y,
    required this.radius,
    required this.restore,
  });

  final double x;
  final double y;
  final double radius;
  final bool restore;
}

class ModnetPreparedInput {
  const ModnetPreparedInput({required this.tensor, required this.sourcePng});

  final Float32List tensor;
  final Uint8List sourcePng;
}

ModnetPreparedInput prepareModnetInput(Uint8List sourceBytes) {
  var source = image.decodeImage(sourceBytes);
  if (source == null) {
    throw const PortraitMattingException('无法解码人物图片');
  }
  source = image.bakeOrientation(source);
  if (source.width > 4096 || source.height > 4096) {
    final scale =
        4096 / (source.width > source.height ? source.width : source.height);
    source = image.copyResize(
      source,
      width: (source.width * scale).round(),
      height: (source.height * scale).round(),
      interpolation: image.Interpolation.linear,
    );
  }
  final resized = image.copyResize(
    source,
    width: 512,
    height: 512,
    interpolation: image.Interpolation.linear,
  );
  final tensor = Float32List(3 * 512 * 512);
  const plane = 512 * 512;
  for (var y = 0; y < 512; y++) {
    for (var x = 0; x < 512; x++) {
      final pixel = resized.getPixel(x, y);
      final offset = y * 512 + x;
      tensor[offset] = pixel.r / 127.5 - 1;
      tensor[plane + offset] = pixel.g / 127.5 - 1;
      tensor[plane * 2 + offset] = pixel.b / 127.5 - 1;
    }
  }
  return ModnetPreparedInput(
    tensor: tensor,
    sourcePng: Uint8List.fromList(image.encodePng(source, level: 2)),
  );
}

Uint8List composePortraitAlphaPng(
  Uint8List sourcePng,
  Float32List matte, {
  required double alphaThreshold,
  required double edgeFeather,
}) {
  if (matte.length != 512 * 512) {
    throw const PortraitMattingException('透明蒙版尺寸不正确');
  }
  final source = image.decodePng(sourcePng);
  if (source == null) {
    throw const PortraitMattingException('无法读取抠图源图');
  }
  final matteImage = image.Image(width: 512, height: 512, numChannels: 1);
  for (var y = 0; y < 512; y++) {
    for (var x = 0; x < 512; x++) {
      final value = (matte[y * 512 + x].clamp(0, 1) * 255).round();
      matteImage.setPixelR(x, y, value);
    }
  }
  final resizedMatte = image.copyResize(
    matteImage,
    width: source.width,
    height: source.height,
    interpolation: image.Interpolation.linear,
  );
  final output = image.Image(
    width: source.width,
    height: source.height,
    numChannels: 4,
  );
  final featherWidth = edgeFeather.clamp(0.002, 1.0);
  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      final sourcePixel = source.getPixel(x, y);
      final rawAlpha = resizedMatte.getPixel(x, y).r / 255;
      final normalized = ((rawAlpha - alphaThreshold) / featherWidth).clamp(
        0.0,
        1.0,
      );
      final smoothed = normalized * normalized * (3 - 2 * normalized);
      final alpha = (sourcePixel.a * smoothed).round();
      output.setPixelRgba(
        x,
        y,
        sourcePixel.r,
        sourcePixel.g,
        sourcePixel.b,
        alpha,
      );
    }
  }
  return Uint8List.fromList(image.encodePng(output, level: 3));
}

Uint8List applyAlphaBrushStrokes(
  Uint8List transparentPng,
  List<AlphaBrushStroke> strokes,
) {
  final source = image.decodePng(transparentPng);
  if (source == null) {
    throw const PortraitMattingException('无法读取待修边的透明图片');
  }
  for (final stroke in strokes) {
    final centerX = stroke.x.clamp(0, 1) * source.width;
    final centerY = stroke.y.clamp(0, 1) * source.height;
    final radius =
        stroke.radius.clamp(0.002, 0.25) *
        (source.width < source.height ? source.width : source.height);
    final left = (centerX - radius).floor().clamp(0, source.width - 1);
    final right = (centerX + radius).ceil().clamp(0, source.width - 1);
    final top = (centerY - radius).floor().clamp(0, source.height - 1);
    final bottom = (centerY + radius).ceil().clamp(0, source.height - 1);
    for (var y = top; y <= bottom; y++) {
      for (var x = left; x <= right; x++) {
        final dx = x - centerX;
        final dy = y - centerY;
        final distance = math.sqrt(dx * dx + dy * dy);
        if (distance > radius) continue;
        final strength = (1 - distance / radius).clamp(0.0, 1.0);
        final pixel = source.getPixel(x, y);
        final current = pixel.a.toDouble();
        final alpha = stroke.restore
            ? current + (255 - current) * strength
            : current * (1 - strength);
        source.setPixelRgba(x, y, pixel.r, pixel.g, pixel.b, alpha.round());
      }
    }
  }
  return Uint8List.fromList(image.encodePng(source, level: 3));
}
