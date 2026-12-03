import 'package:flutter/material.dart';
import 'package:infatrack/infratrack_localizations.dart';
import 'package:infatrack/language_preferences.dart';

Widget infraLocalizedTestApp({
  required Widget home,
  ThemeData? theme,
  ThemeData? darkTheme,
  ThemeMode? themeMode,
}) => ValueListenableBuilder<Locale>(
  valueListenable: infraLocale,
  builder: (context, locale, _) => MaterialApp(
    locale: locale,
    localizationsDelegates: infraLocalizationsDelegates,
    supportedLocales: infraSupportedLocales,
    theme: theme,
    darkTheme: darkTheme,
    themeMode: themeMode,
    home: home,
  ),
);
