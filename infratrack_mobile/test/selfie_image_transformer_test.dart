import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:infatrack/selfie_image_transformer.dart';

void main() {
  test('mirrors image pixels horizontally', () async {
    final source = await _twoColorPng();
    final original = Uint8List.fromList(source);

    final mirrored = await mirrorImageHorizontally(source);
    final pixels = await _decodePixels(mirrored);

    expect(pixels, [0, 0, 255, 255, 255, 0, 0, 255]);
    expect(source, original);
  });

  test('rejects invalid image bytes', () async {
    await expectLater(
      mirrorImageHorizontally(Uint8List.fromList([1, 2, 3])),
      throwsA(isA<FormatException>()),
    );
  });
}

Future<Uint8List> _twoColorPng() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawRect(
    const ui.Rect.fromLTWH(0, 0, 1, 1),
    ui.Paint()
      ..color = const ui.Color(0xFFFF0000)
      ..isAntiAlias = false,
  );
  canvas.drawRect(
    const ui.Rect.fromLTWH(1, 0, 1, 1),
    ui.Paint()
      ..color = const ui.Color(0xFF0000FF)
      ..isAntiAlias = false,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(2, 1);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } finally {
    image.dispose();
    picture.dispose();
  }
}

Future<List<int>> _decodePixels(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  try {
    final data = await frame.image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    return data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } finally {
    frame.image.dispose();
    codec.dispose();
  }
}
