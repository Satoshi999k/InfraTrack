import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infatrack/app_update_service.dart';

const Map<String, Object?> updateMetadata = {
  'version': '1.0.2',
  'buildNumber': 3,
  'apkUrl': 'https://downloads.example.test/InfraTrack-1.0.2.apk',
  'releaseNotes': 'Improved reporting.',
};

void main() {
  test(
    'returns a newer Android build from the public update endpoint',
    () async {
      Uri? requestedUri;
      final service = AppUpdateService(
        client: MockClient((request) async {
          requestedUri = request.url;
          return http.Response(jsonEncode(updateMetadata), 200);
        }),
        installedBuildNumberLoader: () async => 2,
      );

      final update = await service.checkForUpdate();

      expect(requestedUri?.path, endsWith('/mobile/app-update'));
      expect(update?.version, '1.0.2');
      expect(update?.buildNumber, 3);
      expect(
        update?.apkUrl,
        Uri.parse('https://downloads.example.test/InfraTrack-1.0.2.apk'),
      );
      expect(update?.releaseNotes, 'Improved reporting.');
    },
  );

  test('does not offer an update for an equal or older build number', () async {
    for (final buildNumber in [4, 3]) {
      final service = AppUpdateService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({...updateMetadata, 'buildNumber': buildNumber}),
            200,
          ),
        ),
        installedBuildNumberLoader: () async => 4,
      );

      expect(await service.checkForUpdate(), isNull);
    }
  });

  test('ignores malformed metadata and non-HTTPS download URLs', () async {
    for (final metadata in [
      {...updateMetadata, 'buildNumber': 0},
      {...updateMetadata, 'apkUrl': 'http://downloads.example.test/app.apk'},
    ]) {
      final service = AppUpdateService(
        client: MockClient(
          (_) async => http.Response(jsonEncode(metadata), 200),
        ),
        installedBuildNumberLoader: () async => 2,
      );

      expect(await service.checkForUpdate(), isNull);
    }
  });

  test(
    'continues without an update when the endpoint is unavailable',
    () async {
      final service = AppUpdateService(
        client: MockClient((_) async => http.Response('Unavailable', 503)),
        installedBuildNumberLoader: () async => 2,
      );

      expect(await service.checkForUpdate(), isNull);
    },
  );

  test('continues without an update when the request fails', () async {
    final service = AppUpdateService(
      client: MockClient((_) async {
        throw http.ClientException('Network unavailable');
      }),
      installedBuildNumberLoader: () async => 2,
    );

    expect(await service.checkForUpdate(), isNull);
  });

  test('opens the validated APK URL externally', () async {
    Uri? openedUri;
    final update = AppUpdateInfo.fromJson(updateMetadata);
    final service = AppUpdateService(
      client: MockClient((_) async => http.Response('', 500)),
      installedBuildNumberLoader: () async => 2,
      urlOpener: (uri) async {
        openedUri = uri;
        return true;
      },
    );

    await service.openUpdate(update);

    expect(
      openedUri,
      Uri.parse('https://downloads.example.test/InfraTrack-1.0.2.apk'),
    );
  });
}
