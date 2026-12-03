import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/generated/app_localizations.dart';

const infraLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  _InfraMaterialLocalizationsDelegate(),
  _InfraCupertinoLocalizationsDelegate(),
  GlobalWidgetsLocalizations.delegate,
];

class _InfraMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _InfraMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'ceb' ||
      GlobalMaterialLocalizations.delegate.isSupported(locale);

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(
        locale.languageCode == 'ceb' ? const Locale('en', 'US') : locale,
      );

  @override
  bool shouldReload(_InfraMaterialLocalizationsDelegate old) => false;
}

class _InfraCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _InfraCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'ceb' ||
      GlobalCupertinoLocalizations.delegate.isSupported(locale);

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(
        locale.languageCode == 'ceb' ? const Locale('en', 'US') : locale,
      );

  @override
  bool shouldReload(_InfraCupertinoLocalizationsDelegate old) => false;
}
