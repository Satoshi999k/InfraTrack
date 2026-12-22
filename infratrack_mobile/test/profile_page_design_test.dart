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

  testWidgets('verified identity checklist follows dark theme contrast', (
    tester,
  ) async {
    const appearance = InfraAppearance(theme: 'dark');
    final darkTheme = buildInfraTheme(appearance, Brightness.dark);
    SharedPreferences.setMockInitialValues({});
    final originalClientFactory = ApiService.httpClientFactory;
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/auth/login')) {
        return http.Response(
          jsonEncode({
            'token': 'identity-dark-mode-test-token',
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
              'name': 'Test Resident',
              'verification': 'Verified',
            },
          }),
          200,
        );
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
          home: const IdentityVerificationPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<AppBar>(find.byType(AppBar)).foregroundColor,
        darkTheme.colorScheme.onSurface,
      );
      expect(
        find.ancestor(
          of: find.text('Government ID'),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration! as BoxDecoration).color == infraDarkSurface,
          ),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.text('Government ID')).style?.color,
        darkTheme.colorScheme.onSurface,
      );
      expect(
        tester.widget<Text>(find.text('Live selfie')).style?.color,
        darkTheme.colorScheme.onSurface,
      );
      expect(
        tester
            .widget<Text>(find.text('Document verified securely'))
            .style
            ?.color,
        darkTheme.colorScheme.onSurfaceVariant,
      );
      expect(
        tester
            .widget<Text>(find.text('Face check completed securely'))
            .style
            ?.color,
        darkTheme.colorScheme.onSurfaceVariant,
      );
      expect(
        tester
            .widget<Text>(
              find.text(
                'Your ID and selfie are used only for verification. They are never shown publicly on your profile or reports.',
              ),
            )
            .style
            ?.color,
        darkTheme.colorScheme.onSurfaceVariant,
      );
      expect(tester.takeException(), isNull);
    } finally {
      ApiService.httpClientFactory = originalClientFactory;
      await ApiService.signOutForExpiredSession();
    }
  });

  testWidgets(
    'profile stays readable in dark mode and opens verification on narrow screens',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 2000);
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
                'avatar_url':
                    'https://example.test/unavailable-profile-photo.jpg',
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

        final profileAvatar = find.byKey(
          const ValueKey('profile-photo-avatar'),
        );
        expect(profileAvatar, findsOneWidget);
        expect(find.text('AR'), findsOneWidget);
        await tester.tap(profileAvatar);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('profile-photo-preview')),
          findsOneWidget,
        );
        expect(
          tester
              .widget<CircleAvatar>(
                find.byKey(const ValueKey('profile-photo-preview-image')),
              )
              .radius,
          132,
        );
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('profile-photo-preview')),
          findsNothing,
        );

        await tester.tap(profileAvatar);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('profile-photo-preview-image')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('profile-photo-preview')),
          findsNothing,
        );

        await tester.tap(find.text('Edit profile'));
        await tester.pumpAndSettle();
        expect(find.text('AR'), findsNWidgets(2));
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        final logoutAction = find.text('Log out');
        await tester.tap(logoutAction);
        await tester.pumpAndSettle();

        final logoutTitle = tester.widget<Text>(find.text('Leave InfraTrack?'));
        expect(logoutTitle.style?.color, darkTheme.colorScheme.onSurface);
        final logoutDescription = tester.widget<Text>(
          find.text(
            'You can sign back in anytime to continue tracking your reports and community updates.',
          ),
        );
        expect(
          logoutDescription.style?.color,
          darkTheme.colorScheme.onSurfaceVariant,
        );
        final dialog = find.byType(AlertDialog);
        final cancelButton = tester.widget<TextButton>(
          find.ancestor(
            of: find.descendant(of: dialog, matching: find.text('Cancel')),
            matching: find.byType(TextButton),
          ),
        );
        expect(
          cancelButton.style?.foregroundColor?.resolve({}),
          const Color(0xFF75D5CF),
        );
        final confirmButton = tester.widget<FilledButton>(
          find.ancestor(
            of: find.descendant(of: dialog, matching: find.text('Log out')),
            matching: find.byType(FilledButton),
          ),
        );
        expect(confirmButton.style?.foregroundColor?.resolve({}), Colors.white);
        await tester.tap(
          find.descendant(of: dialog, matching: find.text('Cancel')),
        );
        await tester.pumpAndSettle();

        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        await tester.pump();
        final verificationAction = find.text('Check status');
        await tester.ensureVisible(verificationAction);
        await tester.tap(verificationAction);
        await tester.pumpAndSettle();

        expect(find.text('Identity verification'), findsOneWidget);
        expect(find.text('PENDING REVIEW'), findsOneWidget);
        expect(
          tester.widget<AppBar>(find.byType(AppBar)).foregroundColor,
          darkTheme.colorScheme.onSurface,
        );
        expect(
          find.ancestor(
            of: find.text('Government ID'),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Container &&
                  widget.decoration is BoxDecoration &&
                  (widget.decoration! as BoxDecoration).color ==
                      infraDarkSurface,
            ),
          ),
          findsOneWidget,
        );
        expect(
          tester.widget<Text>(find.text('Government ID')).style?.color,
          darkTheme.colorScheme.onSurface,
        );
        expect(
          tester
              .widget<Text>(find.text('Waiting for admin review').first)
              .style
              ?.color,
          darkTheme.colorScheme.onSurfaceVariant,
        );
        expect(
          tester
              .widget<Text>(
                find.text(
                  'Your ID and selfie are used only for verification. They are never shown publicly on your profile or reports.',
                ),
              )
              .style
              ?.color,
          darkTheme.colorScheme.onSurfaceVariant,
        );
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

  testWidgets('change password dialog uses dark theme colors', (tester) async {
    tester.view.physicalSize = const Size(390, 1800);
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
            'token': 'password-dark-mode-test-token',
            'user': {'id': 42, 'name': 'Test Resident'},
          }),
          200,
        );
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
          home: const PrivacySecurityPage(),
        ),
      );
      await tester.pumpAndSettle();
      final changePassword = find.text('Change password');
      await tester.ensureVisible(changePassword);
      await tester.tap(changePassword);
      await tester.pumpAndSettle();

      final dialog = find.byType(Dialog);
      expect(dialog, findsOneWidget);
      final title = tester.widget<Text>(
        find.descendant(of: dialog, matching: find.text('Change password')),
      );
      expect(title.style?.color, darkTheme.colorScheme.onSurface);

      final fields = find.descendant(
        of: dialog,
        matching: find.byType(TextField),
      );
      expect(fields, findsNWidgets(3));
      for (final field in tester.widgetList<TextField>(fields)) {
        expect(field.decoration?.fillColor, infraDarkControl);
      }
      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: dialog,
                matching: find.text(
                  'Use 8+ characters with an uppercase letter and a number.',
                ),
              ),
            )
            .style
            ?.color,
        infraDarkText,
      );
      final cancelButton = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.descendant(of: dialog, matching: find.text('Cancel')),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(
        cancelButton.style?.foregroundColor?.resolve({}),
        darkTheme.colorScheme.onSurface,
      );
    } finally {
      ApiService.httpClientFactory = originalClientFactory;
      await ApiService.signOutForExpiredSession();
    }
  });
}
