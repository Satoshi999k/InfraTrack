import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const languagePreferenceKey = 'infratrack.language';
const infraSupportedLocales = <Locale>[
  Locale('en', 'US'),
  Locale('fil', 'PH'),
  Locale('ceb', 'PH'),
];

final infraLocale = ValueNotifier<Locale>(infraSupportedLocales.first);

String localePreferenceValue(Locale locale) =>
    '${locale.languageCode}_${locale.countryCode}';

Locale _localeFromPreference(String? value) {
  for (final locale in infraSupportedLocales) {
    if (localePreferenceValue(locale) == value) return locale;
  }
  return infraSupportedLocales.first;
}

Future<void> loadInfraLocale() async {
  final preferences = await SharedPreferences.getInstance();
  infraLocale.value = _localeFromPreference(
    preferences.getString(languagePreferenceKey),
  );
}

Future<void> saveInfraLocale(Locale locale) async {
  if (!infraSupportedLocales.contains(locale)) {
    throw ArgumentError.value(locale, 'locale', 'Unsupported app language');
  }

  final preferences = await SharedPreferences.getInstance();
  await preferences.setString(
    languagePreferenceKey,
    localePreferenceValue(locale),
  );
  infraLocale.value = locale;
}
