import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:aasyou/bloc/language_bloc/language_bloc.dart';
import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/config/global.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/language_select/language_select_page.dart';

void main() {
  late Directory hiveDir;
  setUpAll(() {
    hiveDir = Directory.systemTemp.createTempSync('aasyou_lang_test');
    Hive.init(hiveDir.path);
  });
  tearDownAll(() async {
    await Hive.close();
    hiveDir.deleteSync(recursive: true);
  });

  group('AppLocales', () {
    test('three languages in picker order', () {
      expect(AppLocales.codes, ['en', 'hi', 'hi_Latn']);
      expect(Global.supportedLanguages.map((l) => l['code']), AppLocales.codes);
      expect(Global.supportedLanguages.map((l) => l['nativeName']),
          ['English', 'हिंदी', 'Hinglish']);
    });

    test('a removed or unknown saved language falls back to English', () {
      for (final old in ['ar', 'fr', 'gu', 'te', '', null, 'xx']) {
        expect(AppLocales.normalize(old), 'en', reason: '$old');
        expect(AppLocales.localeFor(old), const Locale('en'));
      }
      expect(AppLocales.normalize('hi'), 'hi');
      expect(AppLocales.normalize('hi_Latn'), 'hi_Latn');
    });

    test('codes and locales round-trip', () {
      for (final code in AppLocales.codes) {
        expect(AppLocales.codeFor(AppLocales.localeFor(code)), code);
      }
      expect(AppLocales.localeFor('hi_Latn').scriptCode, 'Latn');
      expect(AppLocales.isHinglish(AppLocales.localeFor('hi')), isFalse);
      expect(AppLocales.apiLanguageCode(AppLocales.hinglishLocale), 'en');
      expect(AppLocales.apiLanguageCode(const Locale('hi')), 'hi');
    });

    test('every app language has its own strings', () {
      final en = lookupAppLocalizations(AppLocales.localeFor('en'));
      final hi = lookupAppLocalizations(AppLocales.localeFor('hi'));
      final hl = lookupAppLocalizations(AppLocales.localeFor('hi_Latn'));
      expect(en.placeOrder, 'Place Order');
      expect(hi.placeOrder, 'ऑर्डर करें');
      expect(hl.placeOrder, 'Order karo');
      expect(hl.nReviews(3), '3 reviews');
      expect(hi.nReviews(1), '1 रिव्यू');
    });

    test('a language choice made before login is kept on the device', () async {
      // Nobody is logged in (no user record): the choice is still saved.
      await Global.setLanguage('hi_Latn');
      expect(Global.hasChosenLanguage, isTrue);
      expect(Global.currentLanguage, 'hi_Latn');
      expect(AppLocales.current.placeOrder, 'Order karo');
      final box = await Hive.openBox('AppPrefsBox');
      expect(box.get('appLanguage'), 'hi_Latn');
      await Global.setLanguage('fr');
      expect(Global.currentLanguage, 'en');
      await Global.setLanguage('en');
    });
  });

  group('Built-in Flutter labels', () {
    Future<MaterialLocalizations> materialFor(
        WidgetTester tester, Locale locale) async {
      late MaterialLocalizations result;
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (context) {
          result = MaterialLocalizations.of(context);
          return const SizedBox.shrink();
        }),
      ));
      return result;
    }

    testWidgets('Hinglish uses the English Material labels, Hindi the Hindi ones',
        (tester) async {
      final english =
          await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
      final hindi =
          await GlobalMaterialLocalizations.delegate.load(const Locale('hi'));
      final hl = await materialFor(tester, AppLocales.hinglishLocale);
      expect(hl.cancelButtonLabel, english.cancelButtonLabel);
      final hiLabels = await materialFor(tester, const Locale('hi'));
      expect(hiLabels.cancelButtonLabel, hindi.cancelButtonLabel);
      expect(hiLabels.cancelButtonLabel, isNot(english.cancelButtonLabel));
    });
  });

  group('First-launch language picker', () {
    testWidgets('tapping a language switches the screen; Continue keeps it',
        (tester) async {
      // The language save is real Hive file IO, so the bloc lives and works
      // on the real clock; the widgets are pumped after each step.
      Future<void> settle() async {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 300)));
        await tester.pumpAndSettle();
      }

      final bloc = (await tester.runAsync(() async {
        final b = LanguageBloc()..add(const LoadLanguage());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return b;
      }))!;
      addTearDown(() => tester.runAsync(bloc.close));
      final router = GoRouter(
        initialLocation: AppRoutes.chooseLanguage,
        routes: [
          GoRoute(
            path: AppRoutes.chooseLanguage,
            builder: (_, __) => const LanguageSelectPage(),
          ),
          GoRoute(
            path: AppRoutes.home,
            builder: (_, __) => const Scaffold(body: Text('home')),
          ),
        ],
      );
      await tester.pumpWidget(BlocProvider.value(
        value: bloc,
        child: BlocBuilder<LanguageBloc, LanguageState>(
          builder: (context, state) => MaterialApp.router(
            routerConfig: router,
            locale: state is LanguageLoaded ? state.locale : const Locale('en'),
            localizationsDelegates: AppLocales.delegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Choose your language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('हिंदी'), findsOneWidget);
      expect(find.text('Hinglish'), findsOneWidget);

      await tester.tap(find.text('हिंदी'));
      await settle();
      expect(find.text('अपनी भाषा चुनें'), findsOneWidget);

      await tester.tap(find.text('Hinglish'));
      await settle();
      expect(find.text('Apni bhasha chuno'), findsOneWidget);

      await tester.tap(find.byKey(const Key('language-continue')));
      await settle();
      expect(find.text('home'), findsOneWidget);
      expect(Global.currentLanguage, 'hi_Latn');
      expect(Global.hasChosenLanguage, isTrue);
      await tester.runAsync(() => Global.setLanguage('en'));
    });
  });
}
