import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infatrack/api_service.dart';
import 'package:infatrack/appearance_preferences.dart';
import 'package:infatrack/main.dart';

import 'infra_localized_test_app.dart';

void main() {
  final originalHttpClientFactory = ApiService.httpClientFactory;

  tearDown(() {
    ApiService.httpClientFactory = originalHttpClientFactory;
  });

  testWidgets(
    'barangay picker searches all 26 options in a height-limited list',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        infraLocalizedTestApp(home: const CreateAccountPage()),
      );

      final pickerField = find.byKey(const ValueKey('barangay-picker-field'));
      expect(pickerField, findsOneWidget);
      expect(find.text('Central'), findsOneWidget);
      expect(find.text('Central (City Proper)'), findsNothing);
      await tester.tap(pickerField);
      await tester.pumpAndSettle();

      final pickerPanel = find.byKey(const ValueKey('barangay-picker-panel'));
      expect(pickerPanel, findsOneWidget);
      expect(tester.getSize(pickerPanel).height, lessThanOrEqualTo(620));

      final searchField = find.byKey(const ValueKey('barangay-search'));
      expect(searchField, findsOneWidget);
      const expectedBarangays = [
        'Badas',
        'Bobon',
        'Buso',
        'Cabuaya',
        'Central',
        'Culian',
        'Dahican',
        'Danao',
        'Dawan',
        'Don Enrique Lopez',
        'Don Martin Marundan',
        'Don Salvador Lopez, Sr.',
        'Langka',
        'Lawigan',
        'Libudon',
        'Luban',
        'Macambol',
        'Mamali',
        'Matiao',
        'Mayo',
        'Sainz',
        'Sanghay',
        'Tagabakid',
        'Tagbinonga',
        'Taguibo',
        'Tamisan',
      ];

      for (final barangay in expectedBarangays) {
        await tester.enterText(searchField, barangay);
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(ListTile, barangay),
          findsOneWidget,
          reason: '$barangay should be searchable',
        );
      }

      await tester.enterText(searchField, 'no matching barangay');
      await tester.pumpAndSettle();
      expect(find.text('No barangays found'), findsOneWidget);

      await tester.enterText(searchField, 'taguibo');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Taguibo'));
      await tester.pumpAndSettle();
      expect(find.text('Taguibo'), findsOneWidget);
    },
  );

  testWidgets('selected barangay is passed into resident ID verification', (
    tester,
  ) async {
    ApiService.httpClientFactory = () => MockClient((request) async {
      return http.Response(
        jsonEncode({'available': true}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      infraLocalizedTestApp(home: const CreateAccountPage()),
    );

    final pickerField = find.byKey(const ValueKey('barangay-picker-field'));
    expect(pickerField, findsOneWidget);
    await tester.tap(pickerField);
    await tester.pumpAndSettle();

    final searchField = find.byKey(const ValueKey('barangay-search'));
    await tester.enterText(searchField, 'Cabuaya');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Cabuaya'));
    await tester.pumpAndSettle();

    final formFields = find.byType(TextFormField);
    await tester.enterText(formFields.at(0), 'Test Citizen');
    await tester.enterText(formFields.at(1), 'citizen@example.com');
    await tester.enterText(formFields.at(2), '09123456789');
    await tester.enterText(formFields.at(3), 'StrongPass1');
    await tester.enterText(formFields.at(4), 'StrongPass1');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to ID verification'));
    await tester.pumpAndSettle();

    final verificationPage = tester.widget<VerifyIdPage>(
      find.byType(VerifyIdPage),
    );
    expect(verificationPage.barangay, 'Cabuaya');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(pickerField);
    await tester.pumpAndSettle();
    await tester.enterText(searchField, 'Central');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Central'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to ID verification'));
    await tester.pumpAndSettle();

    final centralVerificationPage = tester.widget<VerifyIdPage>(
      find.byType(VerifyIdPage),
    );
    expect(centralVerificationPage.barangay, 'Central');
  });

  testWidgets(
    'duplicate registration details are reported before ID verification',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final requests = <http.Request>[];
      ApiService.httpClientFactory = () => MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode({
            'error': 'An account with this name, email, or mobile number already exists',
            'code': 'ACCOUNT_ALREADY_EXISTS',
          }),
          409,
          headers: {'content-type': 'application/json'},
        );
      });
      await tester.pumpWidget(
        infraLocalizedTestApp(home: const CreateAccountPage()),
      );

      final formFields = find.byType(TextFormField);
      await tester.enterText(formFields.at(0), 'Maria Santos');
      await tester.enterText(formFields.at(1), 'maria@example.com');
      await tester.enterText(formFields.at(2), '09123456789');
      await tester.enterText(formFields.at(3), 'StrongPass1');
      await tester.enterText(formFields.at(4), 'StrongPass1');
      await tester.ensureVisible(find.text('Continue to ID verification'));
      await tester.tap(find.text('Continue to ID verification'));
      await tester.pumpAndSettle();

      expect(find.byType(VerifyIdPage), findsNothing);
      expect(
        find.text(
          'An account with this name, email, or mobile number already exists',
        ),
        findsOneWidget,
      );
      expect(requests, hasLength(1));
      expect(requests.single.url.path, endsWith('/auth/register/availability'));
    },
  );

  testWidgets(
    'password confirmation shows live match status while fields stay obscured',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        infraLocalizedTestApp(home: const CreateAccountPage()),
      );

      final passwordFields = find.byType(TextFormField);
      final passwordField = passwordFields.at(3);
      final confirmField = passwordFields.at(4);
      await tester.enterText(passwordField, 'StrongPass1');
      await tester.enterText(confirmField, 'StrongPass2');
      await tester.pump();

      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: passwordField,
                matching: find.byType(TextField),
              ),
            )
            .obscureText,
        isTrue,
      );
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: confirmField,
                matching: find.byType(TextField),
              ),
            )
            .obscureText,
        isTrue,
      );
      await tester.enterText(confirmField, 'StrongPass1');
      await tester.pump();
      expect(find.text('Passwords match'), findsOneWidget);
      expect(find.text('Passwords do not match'), findsNothing);

      await tester.enterText(passwordField, 'DifferentPass1');
      await tester.pump();
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(find.text('Passwords match'), findsNothing);
    },
  );

  testWidgets('ID photo source sheet uses dark surfaces in dark mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const appearance = InfraAppearance(theme: 'dark');
    final darkTheme = buildInfraTheme(appearance, Brightness.dark);
    await tester.pumpWidget(
      infraLocalizedTestApp(
        home: const VerifyIdPage(),
        theme: darkTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.dark,
      ),
    );

    await tester.ensureVisible(find.text('Front side'));
    await tester.tap(find.text('Front side'));
    await tester.pumpAndSettle();

    final sheet = find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration! as BoxDecoration).borderRadius ==
              const BorderRadius.vertical(top: Radius.circular(26)),
    );
    expect(tester.widget<Container>(sheet).decoration, isA<BoxDecoration>());
    expect(
      (tester.widget<Container>(sheet).decoration! as BoxDecoration).color,
      infraDarkSurface,
    );
    expect(
      tester.widget<Text>(find.text('Add front of ID')).style?.color,
      darkTheme.colorScheme.onSurface,
    );
    final photoTile = find.widgetWithText(ListTile, 'Take a photo');
    final photoTileMaterial = find.ancestor(
      of: photoTile,
      matching: find.byWidgetPredicate(
        (widget) => widget is Material && widget.color == infraDarkControl,
      ),
    );
    expect(photoTileMaterial, findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Take a photo')).style?.color,
      darkTheme.colorScheme.onSurface,
    );
    expect(tester.takeException(), isNull);
  });
}
