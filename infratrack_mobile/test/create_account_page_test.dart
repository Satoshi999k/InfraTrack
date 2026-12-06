import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infatrack/main.dart';

import 'infra_localized_test_app.dart';

void main() {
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
}
