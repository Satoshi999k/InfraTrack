import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infatrack/language_preferences.dart';
import 'package:infatrack/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'infra_localized_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    infraLocale.value = const Locale('en', 'US');
  });

  test('restores a saved Cebuano locale', () async {
    SharedPreferences.setMockInitialValues({languagePreferenceKey: 'ceb_PH'});

    await loadInfraLocale();

    expect(infraLocale.value, const Locale('ceb', 'PH'));
  });

  test('uses English US when the saved locale is unsupported', () async {
    SharedPreferences.setMockInitialValues({languagePreferenceKey: 'fr_FR'});

    await loadInfraLocale();

    expect(infraLocale.value, const Locale('en', 'US'));
  });

  testWidgets('selecting Cebuano persists and applies its translations', (
    tester,
  ) async {
    await tester.pumpWidget(
      infraLocalizedTestApp(home: const LanguageSettingsPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('App language'), findsOneWidget);
    await tester.tap(find.text('Cebuano (Bisaya)'));
    await tester.pumpAndSettle();

    expect(infraLocale.value, const Locale('ceb', 'PH'));
    expect(find.text('Pinulongan sa app'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString(languagePreferenceKey), 'ceb_PH');
  });
}
