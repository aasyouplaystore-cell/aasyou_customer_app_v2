import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../l10n/app_localizations.dart';
import 'global.dart';

/// The three app languages, in the order they are shown everywhere:
/// English, हिंदी (Devanagari) and Hinglish (Hindi in English letters).
///
/// Hinglish is `hi_Latn`. Flutter ships no Hinglish Material/Cupertino
/// labels, so for it the built-in widgets (date picker, text selection
/// menu, back-button tooltips) use the English labels; `hi` uses the
/// Hindi ones.
class AppLocales {
  AppLocales._();

  static const String english = 'en';
  static const String hindi = 'hi';
  static const String hinglish = 'hi_Latn';

  /// Language codes in picker order.
  static const List<String> codes = [english, hindi, hinglish];

  static const Locale hinglishLocale =
      Locale.fromSubtags(languageCode: 'hi', scriptCode: 'Latn');

  /// Saved code -> app code. Anything that is not one of the three (an old
  /// ar / fr / gu / te choice, an empty value) falls back to English.
  static String normalize(String? code) {
    final c = (code ?? '').trim();
    if (c == hindi) return hindi;
    if (c == hinglish || c == 'hi-Latn' || c == 'hinglish') return hinglish;
    return english;
  }

  static Locale localeFor(String? code) {
    switch (normalize(code)) {
      case hindi:
        return const Locale('hi');
      case hinglish:
        return hinglishLocale;
      default:
        return const Locale('en');
    }
  }

  static String codeFor(Locale locale) {
    if (locale.languageCode == 'hi') {
      return locale.scriptCode == 'Latn' ? hinglish : hindi;
    }
    return english;
  }

  static bool isHinglish(Locale locale) =>
      locale.languageCode == 'hi' && locale.scriptCode == 'Latn';

  /// Language code to send to third-party APIs (e.g. Google Places): a
  /// Hinglish reader wants Latin-script results, so ask for English.
  static String apiLanguageCode(Locale locale) =>
      isHinglish(locale) ? 'en' : locale.languageCode;

  /// Strings for code that has no [BuildContext] (blocs, repositories,
  /// models): the language the user picked.
  static AppLocalizations get current =>
      lookupAppLocalizations(localeFor(Global.currentLanguage));

  /// Delegates for [MaterialApp.localizationsDelegates].
  static const List<LocalizationsDelegate<dynamic>> delegates = [
    AppLocalizations.delegate,
    _MaterialDelegate(),
    _CupertinoDelegate(),
    GlobalWidgetsLocalizations.delegate,
  ];

  /// Locale the Flutter built-in widgets should use for [locale].
  static Locale builtInLocale(Locale locale) =>
      isHinglish(locale) ? const Locale('en') : locale;
}

class _MaterialDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialDelegate();

  @override
  bool isSupported(Locale locale) => GlobalMaterialLocalizations.delegate
      .isSupported(AppLocales.builtInLocale(locale));

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate
          .load(AppLocales.builtInLocale(locale));

  @override
  bool shouldReload(_MaterialDelegate old) => false;
}

class _CupertinoDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoDelegate();

  @override
  bool isSupported(Locale locale) => GlobalCupertinoLocalizations.delegate
      .isSupported(AppLocales.builtInLocale(locale));

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate
          .load(AppLocales.builtInLocale(locale));

  @override
  bool shouldReload(_CupertinoDelegate old) => false;
}
