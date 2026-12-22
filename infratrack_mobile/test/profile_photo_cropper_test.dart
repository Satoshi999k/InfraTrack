import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:infatrack/profile_photo_cropper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const cropperChannel = MethodChannel('plugins.hunghd.vn/image_cropper');

  test('crops to a movable square and returns a JPEG upload file', () async {
    final directory = await Directory.systemTemp.createTemp(
      'infratrack-profile-crop-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}\\source.png');
    final cropped = File('${directory.path}\\cropped.jpg');
    await source.writeAsBytes([1]);
    await cropped.writeAsBytes([2]);

    Map<String, dynamic>? cropArguments;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(cropperChannel, (call) async {
          cropArguments = Map<String, dynamic>.from(
            call.arguments as Map<dynamic, dynamic>,
          );
          return cropped.path;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(cropperChannel, null),
    );

    final result = await cropProfilePhoto(XFile(source.path));

    expect(cropArguments?['source_path'], source.path);
    expect(cropArguments?['ratio_x'], 1);
    expect(cropArguments?['ratio_y'], 1);
    expect(cropArguments?['compress_format'], 'jpg');
    expect(cropArguments?['android.lock_aspect_ratio'], true);
    expect(cropArguments?['android.aspect_ratio_presets'], [
      {
        'name': 'square',
        'data': {'ratio_x': 1, 'ratio_y': 1},
      },
    ]);
    expect(cropArguments?['ios.aspect_ratio_lock_enabled'], true);
    expect(cropArguments?['ios.aspect_ratio_picker_button_hidden'], true);
    expect(result?.path, cropped.path);
    expect(result?.mimeType, 'image/jpeg');
    expect(result?.name, 'cropped.jpg');
  });

  test('does not return an upload file when the crop is cancelled', () async {
    final directory = await Directory.systemTemp.createTemp(
      'infratrack-profile-cancel-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}\\source.png');
    await source.writeAsBytes([1]);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(cropperChannel, (call) async => null);
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(cropperChannel, null),
    );

    expect(await cropProfilePhoto(XFile(source.path)), isNull);
  });
}
