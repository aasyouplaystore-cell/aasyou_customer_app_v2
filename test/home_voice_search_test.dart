// Home voice search (owner, 15 Dec 2026: "Search me jo mic laga h vo bhi kam nhi kr rha h"): the language
// picks, the listening sheet with a fake recognizer, the mic on the home search bar, and the shop search
// opened with what was said (the real app, fake backend).
import 'package:aasyou/screens/home_page/widgets/sections/home_header_section.dart';
import 'package:aasyou/screens/home_page/widgets/voice_search_sheet.dart';
import 'package:aasyou/screens/near_by_stores/view/nearyby_stores_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shots/shot_app.dart';
import 'support/shot_harness.dart';
import 'widgets/ds/ds_test_support.dart';

class _FakeRecognizer implements VoiceRecognizer {
  _FakeRecognizer({this.initOk = true, this.micGranted = true});

  bool initOk;
  bool micGranted;
  final List<String> locales = const ['en_US', 'hi_IN', 'en_IN'];
  int initCalls = 0;
  int cancels = 0;
  final List<String?> listenedIn = [];
  late void Function(String error) onError;
  late void Function(String status) onStatus;
  void Function(String words, bool isFinal)? onResult;

  @override
  Future<bool> initialize({
    required void Function(String error) onError,
    required void Function(String status) onStatus,
  }) async {
    initCalls++;
    this.onError = onError;
    this.onStatus = onStatus;
    return initOk;
  }

  @override
  Future<List<String>> localeIds() async => locales;

  @override
  Future<void> listen({String? localeId, required void Function(String words, bool isFinal) onResult}) async {
    listenedIn.add(localeId);
    this.onResult = onResult;
  }

  @override
  Future<void> cancel() async => cancels++;

  @override
  Future<bool> micPermissionGranted() async => micGranted;
}

void main() {
  group('picks', () {
    test('Hindi app: Hindi first, then Indian English; English / Hinglish app: the other way round', () {
      expect(voiceLocalePreference(const Locale('hi')), ['hi_IN', 'en_IN']);
      expect(voiceLocalePreference(const Locale('en')), ['en_IN', 'hi_IN']);
      expect(voiceLocalePreference(const Locale.fromSubtags(languageCode: 'hi', scriptCode: 'Latn')), ['en_IN', 'hi_IN']);
    });

    test('the first preferred language the phone has, spelled as the phone spells it', () {
      expect(pickVoiceLocale(['en-US', 'hi-IN', 'en-IN'], const ['hi_IN', 'en_IN']), 'hi-IN');
      expect(pickVoiceLocale(['en_US', 'en_IN'], const ['hi_IN', 'en_IN']), 'en_IN');
      expect(pickVoiceLocale(['en_US'], const ['hi_IN', 'en_IN']), isNull, reason: "the phone's default");
      expect(pickVoiceLocale(const [], const ['hi_IN']), isNull);
    });

    test('recognizer errors as what to tell the customer', () {
      expect(voiceProblemFor('error_permission'), VoiceSearchProblem.permissionDenied);
      expect(voiceProblemFor('error_insufficient_permissions'), VoiceSearchProblem.permissionDenied);
      expect(voiceProblemFor('error_network'), VoiceSearchProblem.offline);
      expect(voiceProblemFor('error_server'), VoiceSearchProblem.offline);
      expect(voiceProblemFor('error_recognizer_busy'), VoiceSearchProblem.unavailable);
      expect(voiceProblemFor('error_no_match'), VoiceSearchProblem.noMatch);
      expect(voiceProblemFor('error_speech_timeout'), VoiceSearchProblem.noMatch);
    });
  });

  group('the listening sheet', () {
    Future<List<String?>> openSheet(WidgetTester tester, VoiceRecognizer recognizer) async {
      final results = <String?>[];
      await pumpKit(
        tester,
        Brightness.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async => results.add(await showVoiceSearchSheet(context, recognizer: recognizer)),
                child: const Text('mic'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('mic'));
      await tester.pumpAndSettle();
      return results;
    }

    testWidgets('listens in Indian English (English app) and returns the final words', (tester) async {
      final r = _FakeRecognizer();
      final results = await openSheet(tester, r);
      expect(find.text('Listening...'), findsOneWidget);
      expect(find.text('Say a shop, market or product name'), findsOneWidget);
      expect(r.listenedIn, ['en_IN']);

      r.onResult!('sharma', false);
      await tester.pump();
      expect(find.text('"sharma"'), findsOneWidget);
      r.onResult!('sharma kirana ', true);
      await tester.pumpAndSettle();
      expect(results, ['sharma kirana']);
      expect(find.byType(VoiceSearchSheet), findsNothing);
      expect(r.cancels, 0, reason: 'a finished session is not cancelled');
    });

    testWidgets('"done" after partial words also returns them', (tester) async {
      final r = _FakeRecognizer();
      final results = await openSheet(tester, r);
      r.onResult!('atta', false);
      r.onStatus('notListening');
      await tester.pump();
      expect(find.byType(VoiceSearchSheet), findsOneWidget, reason: 'notListening can come before the last result');
      r.onStatus('done');
      await tester.pumpAndSettle();
      expect(results, ['atta']);
    });

    testWidgets("nothing heard: a friendly line and Try again listens again", (tester) async {
      final r = _FakeRecognizer();
      await openSheet(tester, r);
      r.onStatus('done');
      await tester.pump();
      expect(find.text("Didn't catch that. Please try again."), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(r.listenedIn, hasLength(2));
      expect(find.text('Listening...'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('microphone permission off: says so and offers the settings', (tester) async {
      final r = _FakeRecognizer(initOk: false, micGranted: false);
      final results = await openSheet(tester, r);
      expect(find.text('Allow microphone access to search by voice.'), findsOneWidget);
      expect(find.text('Open Settings'), findsOneWidget);
      expect(r.listenedIn, isEmpty);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(results, [null]);
      expect(r.cancels, 1);
    });

    testWidgets('no recognizer on the phone: says so, no settings button', (tester) async {
      final r = _FakeRecognizer(initOk: false, micGranted: true);
      await openSheet(tester, r);
      expect(find.text('Voice search is not available on this phone.'), findsOneWidget);
      expect(find.text('Open Settings'), findsNothing);
    });

    testWidgets('a permission error while listening', (tester) async {
      final r = _FakeRecognizer();
      await openSheet(tester, r);
      r.onError('error_permission');
      await tester.pump();
      expect(find.text('Allow microphone access to search by voice.'), findsOneWidget);
    });
  });

  testWidgets('home search bar: the bar opens the search, the mic starts voice search', (tester) async {
    var opens = 0, mics = 0;
    await pumpKit(tester, Brightness.light, child: HomeSearchBar(onTap: () => opens++, onMicTap: () => mics++));
    await tester.tap(find.text('Search markets, stores, products…'));
    await tester.tap(find.byTooltip('Voice search'));
    expect((opens, mics), (1, 1));
  });

  group('the shop search opened with what was said (real app)', () {
    setUpAll(ShotWorld.setUp);
    tearDownAll(ShotWorld.tearDown);

    testWidgets('the words are in the search box and searched', (tester) async {
      await loadShotFonts();
      setShotView(tester);
      await ShotWorld.beforePump(tester, Brightness.light);
      await pumpShot(tester, const ShotApp(screen: ShotScreen.home));
      ShotWorld.backend.requests.clear();

      openHomeSearch(tester.element(find.byType(HomeSearchBar)), query: 'sharma kirana');
      await settleShot(tester);

      expect(find.byType(NearbyStoresPage), findsOneWidget);
      expect(find.widgetWithText(TextField, 'sharma kirana'), findsOneWidget);
      expect(
        ShotWorld.backend.requests
            .where((r) => r.apiPath == 'delivery-zone/stores' && r.uri.queryParameters['search'] == 'sharma kirana'),
        isNotEmpty,
      );
      expect(NearbyStoresPage.pendingQuery, isNull, reason: 'used once');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 11));
    }, timeout: const Timeout(Duration(minutes: 3)));
  });
}
