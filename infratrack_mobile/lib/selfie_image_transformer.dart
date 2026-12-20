import 'dart:typed_data';
import 'dart:ui' as ui;

Future<Uint8List> mirrorImageHorizontally(Uint8List sourceBytes) async {
  final ui.Codec codec;
  try {
    codec = await ui.instantiateImageCodec(sourceBytes);
  } on Exception catch (error) {
    throw FormatException('Could not decode selfie image: $error');
  }

  try {
    final frame = await codec.getNextFrame();
    final source = frame.image;
    try {
      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder)
        ..translate(source.width.toDouble(), 0)
        ..scale(-1, 1)
        ..drawImage(source, ui.Offset.zero, ui.Paint());
      final picture = recorder.endRecording();
      try {
        final mirrored = await picture.toImage(source.width, source.height);
        try {
          final data = await mirrored.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (data == null) {
            throw FormatException('Could not encode mirrored selfie image.');
          }
          return Uint8List.fromList(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          );
        } finally {
          mirrored.dispose();
        }
      } finally {
        picture.dispose();
      }
    } finally {
      source.dispose();
    }
  } finally {
    codec.dispose();
  }
}
