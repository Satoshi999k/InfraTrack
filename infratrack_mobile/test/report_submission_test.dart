import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infatrack/api_service.dart';
import 'package:infatrack/appearance_preferences.dart';
import 'package:infatrack/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'infra_localized_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final locationPlatform = _FakeGeolocatorPlatform();
  late GeolocatorPlatform originalLocationPlatform;
  late http.Client Function() originalClientFactory;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    locationPlatform.locationEnabled = true;
    locationPlatform.openLocationSettingsCalls = 0;
    originalLocationPlatform = GeolocatorPlatform.instance;
    originalClientFactory = ApiService.httpClientFactory;
    GeolocatorPlatform.instance = locationPlatform;
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/auth/login')) {
        return http.Response(
          jsonEncode({
            'token': 'report-submission-test-token',
            'user': {
              'id': 42,
              'name': 'Test Resident',
              'verification': 'Verified',
              'standing': 'Active',
            },
          }),
          200,
        );
      }
      return http.Response('Not found', 404);
    });
    await ApiService.login('resident@example.test', 'test-password');
  });

  tearDown(() async {
    GeolocatorPlatform.instance = originalLocationPlatform;
    ApiService.httpClientFactory = originalClientFactory;
    await ApiService.signOutForExpiredSession();
  });

  test('rejects report videos larger than 30 MB before upload', () async {
    final temporaryDirectory = await Directory.systemTemp.createTemp(
      'infratrack-video-limit-',
    );
    final videoFile = File(
      '${temporaryDirectory.path}${Platform.pathSeparator}oversized.mp4',
    );
    var uploadAttempted = false;
    ApiService.httpClientFactory = () => MockClient((request) async {
      uploadAttempted = true;
      return http.Response('Not found', 404);
    });

    try {
      await videoFile.writeAsBytes(
        List<int>.filled(30 * 1024 * 1024 + 1, 0),
        flush: true,
      );

      await expectLater(
        ApiService.uploadMedia(videoFile, isVideo: true),
        throwsA(
          predicate(
            (error) =>
                error.toString().contains('Videos must be 30 MB or smaller.'),
          ),
        ),
      );
      expect(uploadAttempted, isFalse);
    } finally {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test('uses uploaded video posters and derives Cloudinary first frames', () {
    expect(
      reportVideoThumbnailUrl(
        'https://example.test/central-report-poster.jpg',
        'https://example.test/central-report.mp4',
      ),
      'https://example.test/central-report-poster.jpg',
    );
    expect(
      reportVideoThumbnailUrl(
        null,
        'https://res.cloudinary.com/demo/video/upload/v1712345678/reports/central.mp4',
      ),
      'https://res.cloudinary.com/demo/video/upload/so_0/v1712345678/reports/central.jpg',
    );
    expect(
      reportVideoThumbnailUrl(null, 'https://example.test/central-report.mp4'),
      isNull,
    );
  });

  testWidgets('shows only the infrastructure categories in scope', (
    tester,
  ) async {
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/profile')) {
        return _verifiedProfileResponse();
      }
      return http.Response('Not found', 404);
    });

    await _openReportForm(tester);

    for (final category in const [
      'Roads',
      'Public Buildings',
      'Streetlights',
      'Electric Poles',
      'Drainage',
    ]) {
      expect(find.text(category), findsOneWidget);
    }
    expect(find.text('Water'), findsNothing);
  });

  testWidgets('category tiles fill their allocated height on compact screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/profile')) {
        return _verifiedProfileResponse();
      }
      return http.Response('Not found', 404);
    });

    await _openReportForm(tester);

    for (final category in const ['Roads', 'Electric Poles']) {
      final categoryButton = find
          .ancestor(
            of: find.text(category),
            matching: find.byType(Material),
          )
          .first;
      final categoryCell = find
          .ancestor(
            of: categoryButton,
            matching: find.byType(SizedBox),
          )
          .first;
      expect(
        tester.getSize(categoryButton).height,
        tester.getSize(categoryCell).height,
      );
    }
  });

  testWidgets('report surfaces and category tiles follow the dark theme', (
    tester,
  ) async {
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/profile')) {
        return _verifiedProfileResponse();
      }
      return http.Response('Not found', 404);
    });
    final darkTheme = buildInfraTheme(
      const InfraAppearance(theme: 'dark'),
      Brightness.dark,
    );

    await tester.pumpWidget(
      infraLocalizedTestApp(
        theme: darkTheme,
        home: const Scaffold(body: ReportPage()),
      ),
    );
    await tester.pumpAndSettle();

    final evidenceCard = tester.widget<Card>(
      find.ancestor(
        of: find.text('Use your camera to capture evidence'),
        matching: find.byType(Card),
      ),
    );
    expect(evidenceCard.color, darkTheme.colorScheme.surface);
    expect(
      tester
          .widget<Text>(find.text('Use your camera to capture evidence'))
          .style
          ?.color,
      darkTheme.inputDecorationTheme.hintStyle?.color,
    );

    final categoryButton = find
        .ancestor(
          of: find.text('Public Buildings'),
          matching: find.byType(Material),
        )
        .first;
    expect(
      tester.widget<Material>(categoryButton).color,
      darkTheme.colorScheme.surface,
    );

    final electricPolesButton = find
        .ancestor(
          of: find.text('Electric Poles'),
          matching: find.byType(Material),
        )
        .first;
    expect(
      tester.getCenter(electricPolesButton).dx,
      closeTo(
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
        1,
      ),
    );
  });

  testWidgets('report submission dialog uses the dark theme surface', (
    tester,
  ) async {
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/profile')) {
        return _verifiedProfileResponse();
      }
      if (request.url.path.endsWith('/mobile/reports/severity')) {
        return http.Response(
          jsonEncode({
            'severity': 'Medium',
            'analysis': 'No danger described.',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path.endsWith('/mobile/reports')) {
        return http.Response(
          jsonEncode({
            'report': {'id': 103},
          }),
          201,
        );
      }
      return http.Response('Not found', 404);
    });
    final darkTheme = buildInfraTheme(
      const InfraAppearance(theme: 'dark'),
      Brightness.dark,
    );

    await tester.pumpWidget(
      infraLocalizedTestApp(
        theme: darkTheme,
        home: const Scaffold(body: ReportPage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'A pothole is blocking one lane.',
    );
    await _scrollToSubmitButton(tester);
    await tester.tap(find.text('Submit report'));
    await tester.pump();

    final dialogContainer = tester.widget<Container>(
      find
          .descendant(of: find.byType(Dialog), matching: find.byType(Container))
          .first,
    );
    final decoration = dialogContainer.decoration! as BoxDecoration;
    expect(decoration.color, darkTheme.colorScheme.surface);
  });

  testWidgets('prompts to enable location when device location is off', (
    tester,
  ) async {
    locationPlatform.locationEnabled = false;
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/profile')) {
        return _verifiedProfileResponse();
      }
      return http.Response('Not found', 404);
    });

    await tester.pumpWidget(
      infraLocalizedTestApp(home: const Scaffold(body: ReportPage())),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Turn on location'), findsOneWidget);
    expect(
      find.text(
        'Turn on your device location so InfraTrack can place your report accurately.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Open settings'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(locationPlatform.openLocationSettingsCalls, 1);
  });

  testWidgets('submit report button stays clay orange with a rose accent', (
    tester,
  ) async {
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/profile')) {
        return _verifiedProfileResponse();
      }
      return http.Response('Not found', 404);
    });
    const appearance = InfraAppearance(accent: 'rose');

    await tester.pumpWidget(
      infraLocalizedTestApp(
        theme: buildInfraTheme(appearance, Brightness.light),
        home: const Scaffold(body: ReportPage()),
      ),
    );
    await tester.pumpAndSettle();

    final submitButton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Submit report'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(submitButton.style?.backgroundColor?.resolve({}), clay);
  });

  testWidgets('saves AI findings for admin review without assigning priority', (
    tester,
  ) async {
    var assessmentRequests = 0;
    String? assessmentAuthorization;
    String? reportAuthorization;
    final sessionExpiryCount = ApiService.sessionExpired.value;
    String? submittedSeverity;
    String? submittedAiSeverity;
    String? submittedAiAnalysis;
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/profile')) {
        return _verifiedProfileResponse();
      }
      if (request.url.path.endsWith('/mobile/reports/severity')) {
        assessmentRequests++;
        assessmentAuthorization = request.headers['Authorization'];
        return http.Response(
          jsonEncode({
            'severity': 'High',
            'analysis': 'The image shows a deep pothole affecting one lane.',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path.endsWith('/mobile/reports')) {
        reportAuthorization = request.headers['Authorization'];
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        submittedSeverity = body['severity'] as String?;
        submittedAiSeverity = body['aiSeverity'] as String?;
        submittedAiAnalysis = body['aiAnalysis'] as String?;
        return http.Response(
          jsonEncode({
            'report': {'id': 102},
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('Not found', 404);
    });

    await _openReportForm(tester);
    await tester.enterText(
      find.byType(TextField),
      'A large pothole is blocking one lane.',
    );
    await _scrollToSubmitButton(tester);
    await tester.tap(find.text('Submit report'));
    await tester.pumpAndSettle();

    expect(assessmentRequests, 1);
    expect(assessmentAuthorization, 'Bearer report-submission-test-token');
    expect(reportAuthorization, 'Bearer report-submission-test-token');
    expect(ApiService.sessionExpired.value, sessionExpiryCount);
    expect(submittedSeverity, 'Medium');
    expect(submittedAiSeverity, 'High');
    expect(
      submittedAiAnalysis,
      'The image shows a deep pothole affecting one lane.',
    );
    expect(find.text('Report submitted'), findsOneWidget);
    final successIcon = tester.widget<Image>(
      find.byKey(const ValueKey('report-submitted-success-icon')),
    );
    expect(
      successIcon.image,
      isA<AssetImage>().having(
        (image) => image.assetName,
        'assetName',
        'assets/icons/report_submitted_check.png',
      ),
    );
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'shows truthful no-evidence progress and blocks duplicate submissions',
    (tester) async {
      final reportResponse = Completer<http.Response>();
      var reportRequestCount = 0;
      ApiService.httpClientFactory = () => MockClient((request) async {
        if (request.url.path.endsWith('/mobile/profile')) {
          return _verifiedProfileResponse();
        }
        if (request.url.path.endsWith('/mobile/reports/severity')) {
          return http.Response(
            jsonEncode({
              'severity': 'Medium',
              'analysis': 'No immediate danger is described.',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/mobile/reports')) {
          reportRequestCount++;
          return reportResponse.future;
        }
        return http.Response('Not found', 404);
      });

      await _openReportForm(tester);
      await tester.enterText(
        find.byType(TextField),
        'A large pothole by the market.',
      );
      await _scrollToSubmitButton(tester);
      await tester.tap(find.text('Submit report'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Submitting your report'), findsOneWidget);
      expect(find.text('Upload evidence'), findsNothing);
      expect(find.text('Confirm location'), findsOneWidget);
      expect(find.text('Analyze report'), findsOneWidget);
      expect(find.text('Send report'), findsOneWidget);
      expect(reportRequestCount, 1);
      final submitButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Submitting report…'),
      );
      expect(submitButton.onPressed, isNull);
      expect(reportRequestCount, 1);

      reportResponse.complete(
        http.Response(
          jsonEncode({
            'report': {'id': 101},
          }),
          201,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Report submitted'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    },
  );

  testWidgets('keeps the report draft when the server rejects submission', (
    tester,
  ) async {
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/profile')) {
        return _verifiedProfileResponse();
      }
      if (request.url.path.endsWith('/mobile/reports/severity')) {
        return http.Response(
          jsonEncode({
            'severity': 'Medium',
            'analysis': 'The description needs more detail.',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path.endsWith('/mobile/reports')) {
        return http.Response(
          jsonEncode({'error': 'Report service temporarily unavailable.'}),
          503,
        );
      }
      return http.Response('Not found', 404);
    });

    await _openReportForm(tester);
    const draft = 'Water is pooling beside the school entrance.';
    await tester.enterText(find.byType(TextField), draft);
    await _scrollToSubmitButton(tester);
    await tester.tap(find.text('Submit report'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();

    expect(find.text('Submitting your report'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      draft,
    );
    expect(find.text('Submit report'), findsOneWidget);
  });
}

Future<void> _openReportForm(WidgetTester tester) async {
  await tester.pumpWidget(
    infraLocalizedTestApp(home: const Scaffold(body: ReportPage())),
  );
  await tester.pumpAndSettle();
  expect(find.text('Submit report'), findsOneWidget);
}

Future<void> _scrollToSubmitButton(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Submit report'));
  await tester.pumpAndSettle();
}

http.Response _verifiedProfileResponse() => http.Response(
  jsonEncode({
    'user': {
      'id': 42,
      'name': 'Test Resident',
      'verification': 'Verified',
      'standing': 'Active',
    },
  }),
  200,
);

class _FakeGeolocatorPlatform extends GeolocatorPlatform {
  bool locationEnabled = true;
  int openLocationSettingsCalls = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => locationEnabled;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<bool> openLocationSettings() async {
    openLocationSettingsCalls += 1;
    locationEnabled = true;
    return true;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async => Position(
    longitude: 126.1986,
    latitude: 6.9541,
    timestamp: DateTime(2025),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}
