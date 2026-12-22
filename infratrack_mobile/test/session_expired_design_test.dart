import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infatrack/api_service.dart';
import 'package:infatrack/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'infra_localized_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('expired restored session shows a persistent sign-in notice', (
    WidgetTester tester,
  ) async {
    final lastOpened = DateTime.now()
        .subtract(const Duration(days: 8))
        .millisecondsSinceEpoch;
    SharedPreferences.setMockInitialValues({
      'session_token': 'expired-session-test-token',
      'session_user': jsonEncode({'id': 42, 'name': 'Test Resident'}),
      'session_last_opened': lastOpened,
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;

    try {
      await tester.pumpWidget(
        infraLocalizedTestApp(home: const AppLoadingPage()),
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5),
      );

      expect(find.byType(AppLoadingPage), findsNothing);
      expect(find.text('Your session has ended'), findsOneWidget);
      expect(
        find.image(
          const AssetImage('assets/icons/session_expired_hourglass.png'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('7 days of inactivity'), findsOneWidget);
      expect(
        find.textContaining('Your reports and account details are safe'),
        findsOneWidget,
      );
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      await ApiService.signOutForExpiredSession();
    }
  });

  test('restores a session used within the previous seven days', () async {
    final lastOpened = DateTime.now()
        .subtract(const Duration(days: 6))
        .millisecondsSinceEpoch;
    SharedPreferences.setMockInitialValues({
      'session_token': 'active-session-test-token',
      'session_user': jsonEncode({'id': 42, 'name': 'Test Resident'}),
      'session_last_opened': lastOpened,
    });

    try {
      await ApiService.restoreSession();

      expect(ApiService.isSignedIn, isTrue);
      expect(ApiService.consumeSessionNotice(), isNull);
    } finally {
      await ApiService.signOutForExpiredSession();
    }
  });
}
