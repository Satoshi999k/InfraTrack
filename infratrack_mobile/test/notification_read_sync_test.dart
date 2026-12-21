import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infatrack/api_service.dart';
import 'package:infatrack/main.dart';
import 'package:infatrack/push_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'infra_localized_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home unread badge updates when a notification is read', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final originalClientFactory = ApiService.httpClientFactory;
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/auth/login')) {
        return http.Response(
          jsonEncode({
            'token': 'notification-test-token',
            'user': {'id': 42, 'name': 'Test Resident'},
          }),
          200,
        );
      }

      if (request.url.path.endsWith('/mobile/issues')) {
        return http.Response(jsonEncode({'issues': []}), 200);
      }

      if (request.url.path.endsWith('/mobile/reports')) {
        return http.Response(jsonEncode({'reports': []}), 200);
      }

      if (request.url.path.endsWith('/mobile/overview')) {
        return http.Response(jsonEncode({'overview': {}}), 200);
      }

      if (request.url.path.endsWith('/mobile/notifications')) {
        return http.Response(
          jsonEncode({
            'notifications': [
              {
                'id': 7,
                'type': 'account',
                'title': "You're verified - welcome to InfraTrack!",
                'message': 'Your account has been approved. You can now submit community reports.',
                'created_at': '2026-10-20T10:00:00.000Z',
                'read_at': null,
              },
            ],
          }),
          200,
        );
      }

      if (request.url.path.endsWith('/mobile/notifications/7/read')) {
        return http.Response(jsonEncode({'ok': true}), 200);
      }

      return http.Response('Not found', 404);
    });

    try {
      await ApiService.login('resident@example.test', 'test-password');
      await tester.pumpWidget(
        infraLocalizedTestApp(home: const Scaffold(body: HomePage())),
      );
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();

      expect(find.text('VERIFIED'), findsOneWidget);
      expect(find.byIcon(Icons.verified_outlined), findsOneWidget);
      await tester.tap(find.text("You're verified - welcome to InfraTrack!"));
      await tester.pumpAndSettle();

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('1'), findsNothing);
      expect(
        tester
            .widget<Badge>(
              find.ancestor(
                of: find.byIcon(Icons.notifications_outlined),
                matching: find.byType(Badge),
              ),
            )
            .isLabelVisible,
        isFalse,
      );
    } finally {
      ApiService.httpClientFactory = originalClientFactory;
      await ApiService.signOutForExpiredSession();
    }
  });

  testWidgets('notifications can all be marked read and filters show icons', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final originalClientFactory = ApiService.httpClientFactory;
    final markedReadIds = <String>[];
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/auth/login')) {
        return http.Response(
          jsonEncode({
            'token': 'notification-test-token',
            'user': {'id': 42, 'name': 'Test Resident'},
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/mobile/notifications')) {
        return http.Response(
          jsonEncode({
            'notifications': [
              {
                'id': 8,
                'type': 'report',
                'title': 'Report update',
                'message': 'Your report was approved.',
                'created_at': '2026-10-21T10:00:00.000Z',
                'read_at': null,
              },
              {
                'id': 9,
                'type': 'account',
                'title': 'Account verified',
                'message': 'Your account is verified.',
                'created_at': '2026-10-20T10:00:00.000Z',
                'read_at': '2026-10-20T11:00:00.000Z',
              },
            ],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/mobile/notifications/8/read') ||
          request.url.path.endsWith('/mobile/notifications/9/read')) {
        expect(request.method, 'PATCH');
        markedReadIds.add(request.url.pathSegments[3]);
        return http.Response(jsonEncode({'ok': true, 'updated': 1}), 200);
      }
      return http.Response('Not found', 404);
    });

    try {
      await ApiService.login('resident@example.test', 'test-password');
      await tester.pumpWidget(
        infraLocalizedTestApp(home: const NotificationsPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mark all as read'), findsOneWidget);
      final filters = tester.widgetList<FilterChip>(find.byType(FilterChip));
      expect(filters, hasLength(4));
      expect(filters.every((chip) => chip.avatar is Icon), isTrue);

      await tester.tap(find.text('Mark all as read'));
      await tester.pumpAndSettle();

      expect(markedReadIds, ['8']);
      expect(find.text('Mark all as read'), findsNothing);
    } finally {
      ApiService.httpClientFactory = originalClientFactory;
      await ApiService.signOutForExpiredSession();
    }
  });

  testWidgets('in-app city advisory notification opens its matching detail', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final originalClientFactory = ApiService.httpClientFactory;
    var markedRead = false;
    var advisoryRequests = 0;
    final requestedSocialAdvisoryIds = <String>[];
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/auth/login')) {
        return http.Response(
          jsonEncode({
            'token': 'advisory-notification-test-token',
            'user': {'id': 42, 'name': 'Test Resident', 'role': 'resident'},
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/mobile/notifications')) {
        return http.Response(
          jsonEncode({
            'notifications': [
              {
                'id': 17,
                'advisory_id': 88,
                'type': 'maintenance',
                'title': 'Road maintenance tonight',
                'message': 'Roads will be closed from 8 PM to midnight.',
                'created_at': '2026-10-24T10:00:00.000Z',
                'read_at': null,
              },
              {
                'id': 18,
                'advisory_id': 89,
                'type': 'announcement',
                'title': 'Community meeting',
                'message': 'Join the community meeting this weekend.',
                'created_at': '2026-10-24T10:00:00.000Z',
                'read_at': null,
              },
              {
                'id': 19,
                'advisory_id': 90,
                'type': 'advertisement',
                'title': 'Market day',
                'message': 'Visit the local market this Saturday.',
                'created_at': '2026-10-24T10:00:00.000Z',
                'read_at': null,
              },
            ],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/mobile/notifications/17/read')) {
        markedRead = true;
        return http.Response(jsonEncode({'ok': true}), 200);
      }
      if (request.url.path.endsWith('/mobile/advisories')) {
        advisoryRequests++;
        return http.Response(
          jsonEncode({
            'advisories': [
              {
                'id': 88,
                'type': 'maint',
                'title': 'Road maintenance tonight',
                'message': 'Roads will be closed from 8 PM to midnight.',
                'audience': 'All barangays',
                'created_at': '2026-10-24T10:00:00.000Z',
              },
              {
                'id': 89,
                'type': 'gen',
                'title': 'Community meeting',
                'message': 'Join the community meeting this weekend.',
                'audience': 'All barangays',
                'created_at': '2026-10-24T10:00:00.000Z',
              },
              {
                'id': 90,
                'type': 'alert',
                'title': 'Market day',
                'message': 'Visit the local market this Saturday.',
                'audience': 'All barangays',
                'created_at': '2026-10-24T10:00:00.000Z',
              },
            ],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/mobile/advisories/88/social')) {
        requestedSocialAdvisoryIds.add('88');
        return http.Response(
          jsonEncode({
            'advisory': {
              'id': 88,
              'type': 'maint',
              'title': 'Road maintenance tonight',
              'message': 'Roads will be closed from 8 PM to midnight.',
              'audience': 'All barangays',
              'created_at': '2026-10-24T10:00:00.000Z',
            },
            'reaction_count': 0,
            'user_has_reacted': false,
            'comments': [],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/mobile/issues')) {
        return http.Response(jsonEncode({'issues': []}), 200);
      }
      if (request.url.path.endsWith('/mobile/reports')) {
        return http.Response(jsonEncode({'reports': []}), 200);
      }
      if (request.url.path.endsWith('/mobile/overview')) {
        return http.Response(jsonEncode({'overview': {}}), 200);
      }
      return http.Response('Not found', 404);
    });

    try {
      await ApiService.login('resident@example.test', 'test-password');
      await tester.pumpWidget(infraLocalizedTestApp(home: const MainShell()));
      await tester.pumpAndSettle();
      final initialAdvisoryRequests = advisoryRequests;

      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('City updates'));
      await tester.pumpAndSettle();
      expect(find.text('MAINTENANCE'), findsOneWidget);
      expect(find.text('ANNOUNCEMENT'), findsOneWidget);
      expect(find.text('ADVERTISEMENT'), findsOneWidget);
      await tester.tap(find.text('Road maintenance tonight'));
      await tester.pumpAndSettle();

      expect(markedRead, isTrue);
      expect(find.byType(NavigationBar), findsNothing);
      expect(advisoryRequests, greaterThan(initialAdvisoryRequests));
      expect(requestedSocialAdvisoryIds, ['88']);
      expect(find.byType(AdvisoryDetailsPage), findsOneWidget);
      expect(find.text('Road maintenance tonight'), findsOneWidget);
      expect(find.text('Community meeting'), findsNothing);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      ApiService.httpClientFactory = originalClientFactory;
      await ApiService.signOutForExpiredSession();
    }
  });

  testWidgets('tapping an advisory push opens its detail page directly', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final originalClientFactory = ApiService.httpClientFactory;
    var markedRead = false;
    final requestedSocialAdvisoryIds = <String>[];
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/auth/login')) {
        return http.Response(
          jsonEncode({
            'token': 'advisory-push-test-token',
            'user': {'id': 42, 'name': 'Test Resident', 'role': 'resident'},
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/mobile/notifications/17/read')) {
        markedRead = true;
        return http.Response(jsonEncode({'ok': true}), 200);
      }
      if (request.url.path.endsWith('/mobile/advisories/88/social')) {
        requestedSocialAdvisoryIds.add('88');
        return http.Response(
          jsonEncode({
            'advisory': {
              'id': 88,
              'type': 'maint',
              'title': 'Road maintenance tonight',
              'message': 'Roads will be closed from 8 PM to midnight.',
              'audience': 'All barangays',
              'created_at': '2026-10-24T10:00:00.000Z',
            },
            'reaction_count': 0,
            'user_has_reacted': false,
            'comments': [],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/mobile/advisories')) {
        return http.Response(
          jsonEncode({
            'advisories': [
              {
                'id': 88,
                'type': 'maint',
                'title': 'Road maintenance tonight',
                'message': 'Roads will be closed from 8 PM to midnight.',
                'audience': 'All barangays',
                'created_at': '2026-10-24T10:00:00.000Z',
              },
            ],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/mobile/issues')) {
        return http.Response(jsonEncode({'issues': []}), 200);
      }
      if (request.url.path.endsWith('/mobile/reports')) {
        return http.Response(jsonEncode({'reports': []}), 200);
      }
      if (request.url.path.endsWith('/mobile/overview')) {
        return http.Response(jsonEncode({'overview': {}}), 200);
      }
      if (request.url.path.endsWith('/mobile/notifications')) {
        return http.Response(jsonEncode({'notifications': []}), 200);
      }
      return http.Response('Not found', 404);
    });

    try {
      await ApiService.login('resident@example.test', 'test-password');
      await tester.pumpWidget(infraLocalizedTestApp(home: const MainShell()));
      await tester.pumpAndSettle();

      final onNotificationTap = PushNotifications.instance.onNotificationTap;
      expect(onNotificationTap, isNotNull);
      onNotificationTap!({'notificationId': '17', 'advisoryId': '88'});
      await tester.pump();
      await tester.pumpAndSettle();

      expect(markedRead, isTrue);
      expect(requestedSocialAdvisoryIds, ['88']);
      expect(find.byType(AdvisoryDetailsPage), findsOneWidget);
      expect(find.text('Road maintenance tonight'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      ApiService.httpClientFactory = originalClientFactory;
      await ApiService.signOutForExpiredSession();
    }
  });
}
