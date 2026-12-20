import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:infatrack/api_service.dart';
import 'package:infatrack/appearance_preferences.dart';
import 'package:infatrack/biometric_sign_in.dart';
import 'package:infatrack/main.dart';

void main() {
  final originalHttpClientFactory = ApiService.httpClientFactory;

  tearDown(() {
    ApiService.httpClientFactory = originalHttpClientFactory;
  });

  testWidgets('forgot password opens the reset flow from login', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(biometricService: _DisabledBiometricService()),
      ),
    );
    await tester.pump();
    await tester.ensureVisible(find.text('Forgot your password?'));
    await tester.tap(find.text('Forgot your password?'));
    await tester.pumpAndSettle();

    expect(find.text('Forgot your password?'), findsOneWidget);
    expect(find.text('Send reset code'), findsOneWidget);
  });

  testWidgets('password recovery uses the supplied icon and dark surfaces', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildInfraTheme(const InfraAppearance(), Brightness.light),
        darkTheme: buildInfraTheme(
          const InfraAppearance(theme: 'dark'),
          Brightness.dark,
        ),
        themeMode: ThemeMode.dark,
        home: const PasswordResetPage(),
      ),
    );

    final resetArtwork = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/icons/password_reset.png',
    );
    final page = tester.widget<Scaffold>(find.byType(Scaffold));
    final form = tester.widget<Container>(
      find
          .ancestor(of: find.byType(Form), matching: find.byType(Container))
          .first,
    );

    expect(resetArtwork, findsOneWidget);
    expect(page.backgroundColor, infraDarkBackground);
    expect((form.decoration as BoxDecoration).color, infraDarkSurface);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('requests a code and submits a new password', (tester) async {
    final requests = <http.Request>[];
    ApiService.httpClientFactory = () => MockClient((request) async {
      requests.add(request);
      final response = request.url.path.endsWith('/request')
          ? {
              'message':
                  'If an account matches that email, a code will be sent.',
            }
          : {'ok': true};
      return http.Response(
        jsonEncode(response),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: PasswordResetPage(initialEmail: 'resident@example.com'),
      ),
    );
    await tester.tap(find.text('Send reset code'));
    await _pumpApiResponse(tester);

    expect(
      find.textContaining('a 6-digit code will arrive shortly'),
      findsOneWidget,
    );
    expect(find.text('6-DIGIT CODE'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), '123456');
    await tester.enterText(find.byType(TextFormField).at(1), 'Safe-pass-42');
    await tester.enterText(find.byType(TextFormField).at(2), 'Safe-pass-42');
    await tester.ensureVisible(find.text('Reset password'));
    await tester.tap(find.text('Reset password'));
    await _pumpApiResponse(tester);

    expect(find.text('Password updated'), findsOneWidget);
    expect(requests, hasLength(2));
    expect(
      requests[0].url.path,
      endsWith('/mobile/auth/password-reset/request'),
    );
    expect(jsonDecode(requests[0].body), {'email': 'resident@example.com'});
    expect(
      requests[1].url.path,
      endsWith('/mobile/auth/password-reset/complete'),
    );
    expect(jsonDecode(requests[1].body), {
      'email': 'resident@example.com',
      'code': '123456',
      'newPassword': 'Safe-pass-42',
    });
  });

  testWidgets('password recovery requires length, uppercase, and a number', (
    tester,
  ) async {
    var resetRequests = 0;
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/request')) {
        return http.Response(
          jsonEncode({'message': 'Code sent'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      resetRequests++;
      return http.Response(
        jsonEncode({'ok': true}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: PasswordResetPage(initialEmail: 'resident@example.com'),
      ),
    );
    await tester.tap(find.text('Send reset code'));
    await _pumpApiResponse(tester);
    await tester.enterText(find.byType(TextFormField).at(0), '123456');

    final passwordField = find.byType(TextFormField).at(1);
    final confirmationField = find.byType(TextFormField).at(2);
    const invalidPasswords = [
      ('Pass1', 'Use at least 8 characters.'),
      ('password1', 'Password needs at least 1 uppercase letter.'),
      ('Password', 'Password needs at least 1 number.'),
    ];
    for (final (password, validationMessage) in invalidPasswords) {
      await tester.enterText(passwordField, password);
      await tester.enterText(confirmationField, password);
      await tester.ensureVisible(find.text('Reset password'));
      await tester.tap(find.text('Reset password'));
      await tester.pump();

      expect(find.text(validationMessage), findsOneWidget);
    }

    expect(resetRequests, 0);
  });
}

Future<void> _pumpApiResponse(WidgetTester tester) async {
  for (var frame = 0; frame < 10; frame += 1) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

class _DisabledBiometricService extends BiometricSignInService {
  @override
  Future<bool> get isEnabled async => false;
}
