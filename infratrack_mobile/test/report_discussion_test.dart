import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infatrack/api_service.dart';
import 'package:infatrack/appearance_preferences.dart';
import 'package:infatrack/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'infra_localized_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('public report follow-up can be read without signing in', () async {
    SharedPreferences.setMockInitialValues({});
    final originalClientFactory = ApiService.httpClientFactory;
    String? authorization;
    ApiService.httpClientFactory = () => MockClient((request) async {
      authorization = request.headers['authorization'];
      return http.Response(
        jsonEncode({
          'comments': [_comment(1, 'A public progress update.')],
        }),
        200,
      );
    });

    try {
      await ApiService.signOutForExpiredSession();
      final comments = await ApiService.reportDiscussion('MT-2026-241');

      expect(comments.single['body'], 'A public progress update.');
      expect(authorization, isNull);
    } finally {
      ApiService.httpClientFactory = originalClientFactory;
    }
  });

  testWidgets('issue details text remains readable in dark mode', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final originalClientFactory = ApiService.httpClientFactory;
    ApiService.httpClientFactory = () => MockClient(
      (_) async => http.Response(jsonEncode({'comments': []}), 200),
    );

    try {
      await tester.pumpWidget(
        infraLocalizedTestApp(
          theme: buildInfraTheme(const InfraAppearance(), Brightness.light),
          darkTheme: buildInfraTheme(
            const InfraAppearance(theme: 'dark'),
            Brightness.dark,
          ),
          themeMode: ThemeMode.dark,
          home: MyReportDetailsPage(
            report: _report(
              reportId: 'MT-2026-242',
              title: 'Dark-mode road report',
              status: 'Reported',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final text in [
        'Issue details',
        'Dark-mode road report',
        'Description',
        'A reported infrastructure issue.',
        'Roads',
      ]) {
        expect(
          tester.widget<Text>(find.text(text)).style?.color,
          infraDarkText,
        );
      }
    } finally {
      ApiService.httpClientFactory = originalClientFactory;
    }
  });

  testWidgets('report progress and follow-up cards use dark surfaces', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final darkTheme = buildInfraTheme(
      const InfraAppearance(theme: 'dark'),
      Brightness.dark,
    );
    final originalClientFactory = ApiService.httpClientFactory;
    ApiService.httpClientFactory = () => MockClient(
      (_) async => http.Response(jsonEncode({'comments': []}), 200),
    );

    try {
      await tester.pumpWidget(
        infraLocalizedTestApp(
          theme: darkTheme,
          home: MyReportDetailsPage(
            report: _report(
              reportId: 'MT-2026-243',
              title: 'Dark-mode streetlight report',
              status: 'In progress',
              progressUpdates: [
                {
                  'note': 'Streetlight wiring replacement has begun.',
                  'created_at': '2026-10-21T05:00:00.000Z',
                },
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final heading in ['CITY TEAM PROGRESS', 'OFFICIAL FOLLOW-UP']) {
        expect(
          tester
              .widgetList<Container>(
                find.ancestor(
                  of: find.text(heading),
                  matching: find.byType(Container),
                ),
              )
              .any(
                (container) =>
                    container.decoration is BoxDecoration &&
                    (container.decoration! as BoxDecoration).color ==
                        darkTheme.colorScheme.surface,
              ),
          isTrue,
        );
      }

      expect(
        tester.widget<Text>(find.text('Work is underway')).style?.color,
        darkTheme.colorScheme.onSurface,
      );
      expect(
        tester
            .widget<Text>(
              find.text('Streetlight wiring replacement has begun.'),
            )
            .style
            ?.color,
        darkTheme.colorScheme.onSurface,
      );
      expect(
        tester
            .widget<Text>(
              find.text(
                'Visible to the community. Only you and the response team can reply.',
              ),
            )
            .style
            ?.color,
        darkTheme.colorScheme.onSurfaceVariant,
      );
      expect(
        tester
            .widget<Text>(find.text('No follow-up replies yet.'))
            .style
            ?.color,
        darkTheme.colorScheme.onSurfaceVariant,
      );
      for (final panelText in [
        'Streetlight wiring replacement has begun.',
        'No follow-up replies yet.',
      ]) {
        expect(
          tester
              .widgetList<Container>(
                find.ancestor(
                  of: find.text(panelText),
                  matching: find.byType(Container),
                ),
              )
              .any(
                (container) =>
                    container.decoration is BoxDecoration &&
                    (container.decoration! as BoxDecoration).color ==
                        darkTheme.colorScheme.surfaceContainerHighest,
              ),
          isTrue,
        );
      }
      expect(tester.takeException(), isNull);
    } finally {
      ApiService.httpClientFactory = originalClientFactory;
    }
  });

  testWidgets('report owner can read, expand, and reply to follow-up', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2200);
    tester.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues({});
    final originalClientFactory = ApiService.httpClientFactory;
    final comments = [
      _comment(1, 'Earlier reply'),
      _comment(2, 'Middle reply'),
      _comment(3, 'Latest reply'),
    ];
    var postedReply = false;
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/auth/login')) {
        return http.Response(
          jsonEncode({
            'token': 'discussion-test-token',
            'user': {'id': 42, 'name': 'Test Resident', 'role': 'resident'},
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/mobile/issues/MT-2026-238/discussion') &&
          request.method == 'GET') {
        return http.Response(jsonEncode({'comments': comments}), 200);
      }
      if (request.url.path.endsWith('/mobile/issues/MT-2026-238/discussion') &&
          request.method == 'POST') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['body'], 'Thanks for the update.');
        postedReply = true;
        final reply = _comment(4, body['body'] as String);
        comments.add(reply);
        return http.Response(jsonEncode({'comment': reply}), 201);
      }
      return http.Response('Not found', 404);
    });

    try {
      await ApiService.login('resident@example.test', 'test-password');
      await tester.pumpWidget(
        infraLocalizedTestApp(
          theme: buildInfraTheme(
            const InfraAppearance(accent: 'rose'),
            Brightness.light,
          ),
          home: MyReportDetailsPage(
            report: _report(
              reportId: 'MT-2026-238',
              title: 'Broken road near the market',
              status: 'In progress',
            ),
            canReply: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('OFFICIAL FOLLOW-UP'));

      expect(find.text('OFFICIAL FOLLOW-UP'), findsOneWidget);
      expect(find.text('Earlier reply'), findsNothing);
      expect(find.text('Middle reply'), findsOneWidget);
      expect(find.text('Latest reply'), findsOneWidget);
      expect(find.text('View all 3 replies'), findsOneWidget);
      final sendReplyButton = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text('Send reply'),
          matching: find.byType(FilledButton),
        ),
      );
      expect(
        sendReplyButton.style?.backgroundColor?.resolve({}),
        appearanceAccentColors['rose'],
      );

      await tester.tap(find.text('View all 3 replies'));
      await tester.pumpAndSettle();
      expect(find.text('Earlier reply'), findsOneWidget);
      expect(find.text('Show latest replies'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Thanks for the update.');
      await tester.tap(find.text('Send reply'));
      await tester.pumpAndSettle();

      expect(postedReply, isTrue);
      expect(find.text('Thanks for the update.'), findsOneWidget);
      expect(find.text('4 replies'), findsOneWidget);
    } finally {
      ApiService.httpClientFactory = originalClientFactory;
      await ApiService.signOutForExpiredSession();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }
  });

  testWidgets('closed report follow-up remains readable but not replyable', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final originalClientFactory = ApiService.httpClientFactory;
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/auth/login')) {
        return http.Response(
          jsonEncode({
            'token': 'closed-discussion-test-token',
            'user': {'id': 42, 'name': 'Test Resident', 'role': 'resident'},
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/mobile/issues/MT-2026-239/discussion') &&
          request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'comments': [_comment(1, 'The city team completed the repair.')],
          }),
          200,
        );
      }
      return http.Response('Not found', 404);
    });

    try {
      await ApiService.login('resident@example.test', 'test-password');
      await tester.pumpWidget(
        infraLocalizedTestApp(
          home: MyReportDetailsPage(
            report: _report(
              reportId: 'MT-2026-239',
              title: 'Resolved drainage issue',
              status: 'Resolved',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('OFFICIAL FOLLOW-UP'));

      expect(find.text('The city team completed the repair.'), findsOneWidget);
      expect(
        find.text(
          'Replies are closed for resolved reports. You can still read the follow-up.',
        ),
        findsOneWidget,
      );
      expect(find.text('Send reply'), findsNothing);
    } finally {
      ApiService.httpClientFactory = originalClientFactory;
      await ApiService.signOutForExpiredSession();
    }
  });

  testWidgets('community viewers can read follow-up but cannot reply', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final originalClientFactory = ApiService.httpClientFactory;
    ApiService.httpClientFactory = () => MockClient((request) async {
      if (request.url.path.endsWith('/mobile/issues/MT-2026-240/discussion') &&
          request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'comments': [_comment(1, 'The city crew inspected this issue.')],
          }),
          200,
        );
      }
      return http.Response('Not found', 404);
    });

    try {
      await tester.pumpWidget(
        infraLocalizedTestApp(
          home: MyReportDetailsPage(
            report: _report(
              reportId: 'MT-2026-240',
              title: 'Community road issue',
              status: 'In progress',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('OFFICIAL FOLLOW-UP'));

      expect(find.text('The city crew inspected this issue.'), findsOneWidget);
      expect(
        find.text(
          'Only the reporter and authorized staff can reply. Everyone can read this follow-up.',
        ),
        findsOneWidget,
      );
      expect(find.text('Send reply'), findsNothing);
      expect(find.byType(TextField), findsNothing);
    } finally {
      ApiService.httpClientFactory = originalClientFactory;
    }
  });
}

Map<String, dynamic> _comment(int id, String body) => {
  'id': id,
  'body': body,
  'author_name': id == 1 ? 'InfraTrack Staff' : 'Resident',
  'author_role': id == 1 ? 'staff' : 'resident',
  'created_at': '2026-10-23T08:00:00.000Z',
};

_TestReport _report({
  required String reportId,
  required String title,
  required String status,
  List<Map<String, dynamic>> progressUpdates = const [],
}) => (
  title: title,
  reportId: reportId,
  description: 'A reported infrastructure issue.',
  location: 'Central Mati',
  category: 'Roads',
  severity: 'Medium',
  assignedTeam: '',
  resolutionNote: '',
  progressPercentage: 30,
  progressUpdates: progressUpdates,
  statusHistory: <Map<String, dynamic>>[],
  coordinates: '',
  age: '2026-10-20T10:00:00.000Z',
  image: '',
  thumbnail: '',
  mediaKind: '',
  resolutionImage: '',
  status: status,
  color: teal,
  icon: Icons.add_road_rounded,
);

typedef _TestReport = ({
  String title,
  String reportId,
  String description,
  String location,
  String category,
  String severity,
  String assignedTeam,
  String resolutionNote,
  int progressPercentage,
  List<Map<String, dynamic>> progressUpdates,
  List<Map<String, dynamic>> statusHistory,
  String coordinates,
  String age,
  String image,
  String thumbnail,
  String mediaKind,
  String resolutionImage,
  String status,
  Color color,
  IconData icon,
});
