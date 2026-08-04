import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:world_weaver/src/data/portrait_matting_service.dart';

void main() {
  test('MODNet preprocessing creates normalized RGB NCHW input', () {
    final source = image.Image(width: 64, height: 32, numChannels: 4);
    image.fill(source, color: image.ColorRgba8(255, 0, 127, 255));

    final prepared = prepareModnetInput(
      Uint8List.fromList(image.encodePng(source)),
    );

    expect(prepared.tensor, hasLength(3 * 512 * 512));
    expect(prepared.tensor.first, closeTo(1, 0.001));
    expect(prepared.tensor[512 * 512], closeTo(-1, 0.001));
    expect(prepared.tensor[2 * 512 * 512], closeTo(127 / 127.5 - 1, 0.01));
    final normalizedSource = image.decodePng(prepared.sourcePng)!;
    expect(normalizedSource.width, 64);
    expect(normalizedSource.height, 32);
  });

  test('matte composition keeps RGB and writes transparent PNG alpha', () {
    final source = image.Image(width: 16, height: 8, numChannels: 4);
    image.fill(source, color: image.ColorRgba8(24, 80, 160, 255));
    final matte = Float32List(512 * 512);
    for (var y = 0; y < 512; y++) {
      for (var x = 256; x < 512; x++) {
        matte[y * 512 + x] = 1;
      }
    }

    final result = composePortraitAlphaPng(
      Uint8List.fromList(image.encodePng(source)),
      matte,
      alphaThreshold: 0.08,
      edgeFeather: 0.08,
    );
    final decoded = image.decodePng(result)!;

    expect(decoded.numChannels, 4);
    expect(decoded.getPixel(1, 4).a, 0);
    expect(decoded.getPixel(14, 4).a, 255);
    expect(decoded.getPixel(14, 4).b, 160);
  });

  test('manual brush strokes erase and restore alpha locally', () {
    final source = image.Image(width: 100, height: 100, numChannels: 4);
    image.fill(source, color: image.ColorRgba8(40, 90, 150, 255));
    final png = Uint8List.fromList(image.encodePng(source));

    final erased = applyAlphaBrushStrokes(png, const [
      AlphaBrushStroke(x: 0.5, y: 0.5, radius: 0.2, restore: false),
    ]);
    final erasedImage = image.decodePng(erased)!;
    expect(erasedImage.getPixel(50, 50).a, 0);
    expect(erasedImage.getPixel(2, 2).a, 255);

    final restored = applyAlphaBrushStrokes(erased, const [
      AlphaBrushStroke(x: 0.5, y: 0.5, radius: 0.1, restore: true),
    ]);
    expect(image.decodePng(restored)!.getPixel(50, 50).a, 255);
  });
}
