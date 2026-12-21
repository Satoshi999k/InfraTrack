import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infatrack/app_update_service.dart';
import 'package:infatrack/language_preferences.dart';
import 'package:infatrack/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _updateMetadata = {
  'version': '1.0.2',
  'buildNumber': 3,
  'apkUrl': 'https://downloads.example.test/InfraTrack-1.0.2.apk',
  'releaseNotes': "## What's new\n\n- Improved reporting.",
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('update prompt uses the supplied artwork and readable copy', (
    WidgetTester tester,
  ) async {
    final originalPlatform = debugDefaultTargetPlatformOverride;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final openedUrls = <Uri>[];
    final service = AppUpdateService(
      client: MockClient(
        (_) async => http.Response(jsonEncode(_updateMetadata), 200),
      ),
      installedBuildNumberLoader: () async => 2,
      urlOpener: (uri) async {
        openedUrls.add(uri);
        return true;
      },
    );

    try {
      await _pumpAppToDestination(tester, service, locale: 'fil_PH');

      expect(find.byType(AlertDialog), findsNothing);
      expect(
        tester.getSize(find.byType(AppUpdatePrompt)),
        tester.getSize(find.byType(MaterialApp)),
      );
      expect(find.text('May available na update'), findsOneWidget);
      expect(find.text('I-update ngayon'), findsOneWidget);
      expect(find.text('Mamaya'), findsOneWidget);
      expect(find.text('Ano ang bago'), findsOneWidget);
      expect(find.textContaining("What's new"), findsNothing);
      final releaseNotes = tester
          .widgetList<Text>(find.byType(Text))
          .singleWhere(
            (text) => text.data?.contains('Improved reporting.') ?? false,
          );
      expect(releaseNotes.data, '- Improved reporting.');
      final updateButtonFinder = find.descendant(
        of: find.byType(AppUpdatePrompt),
        matching: find.byType(FilledButton),
      );
      final updateButton = tester.widget<FilledButton>(updateButtonFinder);
      expect(updateButton.style?.foregroundColor?.resolve({}), Colors.white);
      final illustration = tester.widget<Image>(
        find.byKey(const ValueKey('app-update-illustration')),
      );
      expect(illustration.image, isA<AssetImage>());
      expect(
        (illustration.image as AssetImage).assetName,
        'assets/icons/app_update_illustration.png',
      );

      await tester.tap(find.text('I-update ngayon'));
      await tester.pumpAndSettle();

      expect(openedUrls, [
        Uri.parse('https://downloads.example.test/InfraTrack-1.0.2.apk'),
      ]);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      debugDefaultTargetPlatformOverride = originalPlatform;
      infraLocale.value = const Locale('en', 'US');
    }
  });

  testWidgets('Later dismisses the update prompt for the app session', (
    WidgetTester tester,
  ) async {
    final originalPlatform = debugDefaultTargetPlatformOverride;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final service = AppUpdateService(
      client: MockClient(
        (_) async => http.Response(jsonEncode(_updateMetadata), 200),
      ),
      installedBuildNumberLoader: () async => 2,
    );

    try {
      await _pumpAppToDestination(tester, service);
      expect(find.text('Update available'), findsOneWidget);

      await tester.tap(find.text('Later'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));

      expect(find.text('Update available'), findsNothing);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      debugDefaultTargetPlatformOverride = originalPlatform;
      infraLocale.value = const Locale('en', 'US');
    }
  });

  testWidgets('startup continues while the update check is still pending', (
    WidgetTester tester,
  ) async {
    final originalPlatform = debugDefaultTargetPlatformOverride;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final response = Completer<http.Response>();
    var requestCount = 0;
    var installedBuildNumberReadCount = 0;
    final service = AppUpdateService(
      client: MockClient((_) {
        requestCount++;
        return response.future;
      }),
      installedBuildNumberLoader: () async {
        installedBuildNumberReadCount++;
        return 2;
      },
    );

    try {
      SharedPreferences.setMockInitialValues({});
      await AppGuidePreferences.markGuideCompleted();
      await tester.pumpWidget(InfraTrackApp(updateService: service));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.text('Update available'), findsNothing);
      expect(requestCount, 1);

      response.complete(http.Response(jsonEncode(_updateMetadata), 200));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(installedBuildNumberReadCount, 1);
      expect(find.text('Update available'), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      debugDefaultTargetPlatformOverride = originalPlatform;
      infraLocale.value = const Locale('en', 'US');
    }
  });
}

Future<void> _pumpAppToDestination(
  WidgetTester tester,
  AppUpdateService service, {
  String locale = 'en_US',
}) async {
  SharedPreferences.setMockInitialValues({languagePreferenceKey: locale});
  await AppGuidePreferences.markGuideCompleted();
  await tester.pumpWidget(InfraTrackApp(updateService: service));
  await tester.pump();
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}
