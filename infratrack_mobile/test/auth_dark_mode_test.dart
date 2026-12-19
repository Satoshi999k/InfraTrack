import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infatrack/appearance_preferences.dart';
import 'package:infatrack/main.dart';

import 'infra_localized_test_app.dart';

ThemeData _darkTheme() =>
    buildInfraTheme(const InfraAppearance(theme: 'dark'), Brightness.dark);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login uses dark surfaces and readable text', (tester) async {
    final theme = _darkTheme();
    await tester.pumpWidget(
      infraLocalizedTestApp(
        home: const LoginPage(),
        theme: theme,
        darkTheme: theme,
        themeMode: ThemeMode.dark,
      ),
    );
    await tester.pump();

    final intro = find.text(
      'Log in to track your reports and get updates\nfrom the LGU.',
    );
    final card = tester.widget<Container>(
      find.ancestor(of: intro, matching: find.byType(Container)).first,
    );
    expect((card.decoration! as BoxDecoration).color, infraDarkSurface);
    expect(
      tester.widget<Text>(intro).style?.color,
      theme.colorScheme.onSurfaceVariant,
    );
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byType(TextFormField).first,
              matching: find.byType(TextField),
            ),
          )
          .decoration
          ?.fillColor,
      infraDarkControl,
    );
  });

  testWidgets('sign-up uses dark surfaces for the form and barangay field', (
    tester,
  ) async {
    final theme = _darkTheme();
    await tester.pumpWidget(
      infraLocalizedTestApp(
        home: const CreateAccountPage(),
        theme: theme,
        darkTheme: theme,
        themeMode: ThemeMode.dark,
      ),
    );

    final heading = find.text('Create your citizen account');
    final card = tester.widget<Container>(
      find.ancestor(of: heading, matching: find.byType(Container)).first,
    );
    expect((card.decoration! as BoxDecoration).color, infraDarkSurface);
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byType(TextFormField).first,
              matching: find.byType(TextField),
            ),
          )
          .decoration
          ?.fillColor,
      infraDarkControl,
    );
    final barangayField = tester.widget<InputDecorator>(
      find.descendant(
        of: find.byKey(const ValueKey('barangay-picker-field')),
        matching: find.byType(InputDecorator),
      ),
    );
    expect(barangayField.decoration.fillColor, infraDarkControl);

    final barangayFieldFinder = find.byKey(
      const ValueKey('barangay-picker-field'),
    );
    await tester.ensureVisible(barangayFieldFinder);
    await tester.pumpAndSettle();
    await tester.tap(barangayFieldFinder);
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Material>(find.byKey(const ValueKey('barangay-picker-panel')))
          .color,
      infraDarkSurface,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('barangay-search')))
          .decoration
          ?.fillColor,
      infraDarkControl,
    );
  });

  testWidgets('ID verification screen and type filters follow dark mode', (
    tester,
  ) async {
    final theme = _darkTheme();
    await tester.pumpWidget(
      infraLocalizedTestApp(
        home: const VerifyIdPage(),
        theme: theme,
        darkTheme: theme,
        themeMode: ThemeMode.dark,
      ),
    );

    final heading = find.text('Verify a government ID');
    final card = tester.widget<Container>(
      find.ancestor(of: heading, matching: find.byType(Container)).first,
    );
    expect((card.decoration! as BoxDecoration).color, infraDarkSurface);
    expect(
      tester.widget<Text>(heading).style?.color,
      theme.colorScheme.onSurface,
    );
    final idTypes = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
    final selected = idTypes.first;
    final unselected = idTypes.elementAt(1);
    expect(selected.selected, isTrue);
    expect(selected.selectedColor, theme.colorScheme.primary);
    expect(selected.labelStyle?.color, theme.colorScheme.onPrimary);
    expect(unselected.backgroundColor, infraDarkControl);
    expect(unselected.labelStyle?.color, theme.colorScheme.onSurface);
  });
}
