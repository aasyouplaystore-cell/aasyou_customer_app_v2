import 'dart:math';

import 'package:aasyou/services/location/places_search_session.dart';
import 'package:flutter_test/flutter_test.dart';

// Map bill (2 Dec 2026): the address search called Places Autocomplete on
// every keystroke with no session token, so each request and the Place
// Details call were billed one by one. Now one search = one session token,
// and typing waits for a pause before it asks.
void main() {
  final uuidV4 = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

  group('session token', () {
    test('is a version 4 UUID', () {
      for (var i = 0; i < 50; i++) {
        final token = PlacesSearchSession.uuidV4();
        expect(token, matches(uuidV4));
        expect(token.length, 36);
      }
      expect(PlacesSearchSession.uuidV4(Random(1)), matches(uuidV4));
    });

    test('tokens do not repeat', () {
      final tokens = {for (var i = 0; i < 500; i++) PlacesSearchSession.uuidV4()};
      expect(tokens.length, 500);
    });

    test('every autocomplete request of one search shares the token', () {
      final session = PlacesSearchSession();
      final first = session.autocompleteToken;
      expect(session.autocompleteToken, first);
      expect(session.autocompleteToken, first);
      session.cancel(); // field cleared mid-search: still the same search
      expect(session.autocompleteToken, first);
    });

    test('the details call ends the session with that token, then it rotates',
        () {
      var made = 0;
      final session = PlacesSearchSession(newToken: () => 'token-${++made}');

      expect(session.autocompleteToken, 'token-1');
      expect(session.autocompleteToken, 'token-1');
      expect(session.takeDetailsToken(), 'token-1');

      // The next search is a new session.
      expect(session.autocompleteToken, 'token-2');
      expect(session.takeDetailsToken(), 'token-2');
      expect(made, 2);
    });

    test('a details call without any autocomplete sends no token', () {
      final session = PlacesSearchSession();
      expect(session.takeDetailsToken(), isNull);
    });
  });

  group('debounce', () {
    testWidgets('typing fires one request after the pause, with the last text',
        (tester) async {
      final session = PlacesSearchSession();
      final searched = <String>[];

      for (final text in ['jai', 'jaip', 'jaipu', 'jaipur']) {
        session.debounced(() => searched.add(text));
        await tester.pump(const Duration(milliseconds: 120));
      }
      expect(searched, isEmpty, reason: 'still typing');

      await tester.pump(PlacesSearchSession.defaultDebounce -
          const Duration(milliseconds: 121));
      expect(searched, isEmpty);

      await tester.pump(const Duration(milliseconds: 1));
      expect(searched, ['jaipur']);

      await tester.pump(const Duration(seconds: 2));
      expect(searched, ['jaipur'], reason: 'one pause, one request');
      session.dispose();
    });

    testWidgets('clearing the field drops a search that has not run',
        (tester) async {
      final session = PlacesSearchSession();
      var runs = 0;
      session.debounced(() => runs++);
      expect(session.hasPendingSearch, isTrue);
      session.cancel();
      expect(session.hasPendingSearch, isFalse);
      await tester.pump(const Duration(seconds: 1));
      expect(runs, 0);
    });

    testWidgets('dispose stops a pending search', (tester) async {
      final session = PlacesSearchSession();
      var runs = 0;
      session.debounced(() => runs++);
      session.dispose();
      await tester.pump(const Duration(seconds: 1));
      expect(runs, 0);
    });

    test('the minimum query is three characters', () {
      expect(PlacesSearchSession.minChars, 3);
      expect(PlacesSearchSession.defaultDebounce.inMilliseconds,
          inInclusiveRange(300, 400));
    });
  });

  group('late replies', () {
    test('only the latest request may fill the list', () {
      final session = PlacesSearchSession();
      final older = session.startRequest();
      final newer = session.startRequest();
      expect(session.isCurrent(older), isFalse);
      expect(session.isCurrent(newer), isTrue);
    });

    test('a cleared field or a picked place makes replies stale', () {
      final session = PlacesSearchSession();
      final ticket = session.startRequest();
      session.cancel();
      expect(session.isCurrent(ticket), isFalse);
    });
  });
}
