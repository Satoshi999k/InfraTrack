import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infatrack/api_service.dart';
import 'package:infatrack/appearance_preferences.dart';
import 'package:infatrack/infratrack_localizations.dart';
import 'package:infatrack/language_preferences.dart';
import 'package:infatrack/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'profile stays readable in dark mode and opens verification on narrow screens',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const appearance = InfraAppearance(theme: 'dark');
      final darkTheme = buildInfraTheme(appearance, Brightness.dark);
      SharedPreferences.setMockInitialValues({});
      final originalClientFactory = ApiService.httpClientFactory;
      ApiService.httpClientFactory = () => MockClient((request) async {
        if (request.url.path.endsWith('/mobile/auth/login')) {
          return http.Response(
            jsonEncode({
              'token': 'profile-design-test-token',
              'user': {'id': 42, 'name': 'Test Resident'},
            }),
            200,
          );
        }

        if (request.url.path.endsWith('/mobile/profile')) {
          return http.Response(
            jsonEncode({
              'user': {
                'id': 42,
                'name': 'Alexandria Resident With A Long Name',
                'email': 'resident@example.test',
                'barangay': 'Barangay Central',
                'standing': 'Active',
                'verification': 'Pending ID match',
                'created_at': '2025-01-15T10:00:00.000Z',
              },
            }),
            200,
          );
        }

        if (request.url.path.endsWith('/mobile/reports')) {
          return http.Response(
            jsonEncode({
              'reports': [
                {'id': 101, 'status': 'Resolved'},
              ],
            }),
            200,
          );
        }

        if (request.url.path.endsWith('/mobile/notifications')) {
          return http.Response(jsonEncode({'notifications': []}), 200);
        }

        return http.Response('Not found', 404);
      });

      try {
        await ApiService.login('resident@example.test', 'test-password');
        await tester.pumpWidget(
          MaterialApp(
            theme: darkTheme,
            darkTheme: darkTheme,
            themeMode: ThemeMode.dark,
            localizationsDelegates: infraLocalizationsDelegates,
            supportedLocales: infraSupportedLocales,
            home: const Scaffold(body: ProfilePage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('YOUR ACCOUNT'), findsOneWidget);
        expect(find.text('Edit profile'), findsOneWidget);
        expect(find.text('Language'), findsOneWidget);
        expect(find.text('Active account'), findsOneWidget);
        expect(find.text('Verification in review'), findsOneWidget);
        final statusMaterials = tester.widgetList<Material>(
          find.ancestor(
            of: find.text('Verification in review'),
            matching: find.byType(Material),
          ),
        );
        expect(
          statusMaterials.any(
            (material) => material.color == darkTheme.colorScheme.surface,
          ),
          isTrue,
        );
        expect(
          tester.widget<Text>(find.text('Verification in review')).style?.color,
          darkTheme.colorScheme.onSurface,
        );
        expect(
          tester
              .widget<Text>(
                find.text(
                  'Your documents are being reviewed. We’ll update you when there’s a decision.',
                ),
              )
              .style
              ?.color,
          darkTheme.colorScheme.onSurfaceVariant,
        );
        expect(find.byIcon(Icons.smart_toy_outlined), findsOneWidget);
        expect(find.text('IN REVIEW'), findsOneWidget);
        expect(find.text('YOUR ACTIVITY'), findsOneWidget);
        expect(find.text('YOUR COMMUNITY IMPACT'), findsOneWidget);
        expect(find.text('1 report resolved'), findsOneWidget);
        expect(tester.takeException(), isNull);

        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        await tester.pump();
        final verificationAction = find.text('Check status');
        await tester.ensureVisible(verificationAction);
        await tester.tap(verificationAction);
        await tester.pumpAndSettle();

        expect(find.text('Identity verification'), findsOneWidget);
        expect(find.text('PENDING REVIEW'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pageBack();
        await tester.pumpAndSettle();
        final languageSetting = find.text('Language');
        await tester.ensureVisible(languageSetting);
        await tester.tap(languageSetting);
        await tester.pumpAndSettle();

        expect(find.text('English (US)'), findsOneWidget);
        expect(find.text('Tagalog'), findsOneWidget);
        expect(find.text('Cebuano (Bisaya)'), findsOneWidget);

        await tester.tap(find.text('Tagalog'));
        await tester.pumpAndSettle();
        expect(infraLocale.value, const Locale('fil', 'PH'));
        final preferences = await SharedPreferences.getInstance();
        expect(preferences.getString(languagePreferenceKey), 'fil_PH');
      } finally {
        ApiService.httpClientFactory = originalClientFactory;
        await ApiService.signOutForExpiredSession();
      }
    },
  );
}
