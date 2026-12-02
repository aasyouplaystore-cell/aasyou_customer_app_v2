// Store page redesign (client mockup "dukan", Dec 2026): shots of the real page through the real app. The tab /
// swipe / header behaviour is tested in test/store_page_redesign_test.dart (normal suite).
//
//   flutter test test/shots/store3_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=after3
//
// writes reports/customer-redesign-2026-12/shots/<tag>-store[-category-selected|-closed]-<light|dark>.png.
// Skipped without the define, like every harness test.
import 'dart:io';

import 'package:aasyou/screens/near_by_stores/widgets/store_category_tabs.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import 'fixtures_catalog.dart';
import 'fixtures_store3.dart';
import 'shot_app.dart';

const bool _log = bool.fromEnvironment('AASYOU_SHOTS_LOG');

/// The second tab of Sharma Kirana Store (its first category by title).
String get _firstCategory => storeCategories(kSharmaKirana.slug).first.title;

Future<void> _tapTab(WidgetTester tester, String label) async {
  final tab = find.descendant(of: find.byType(StoreCategoryTabs), matching: find.text(label));
  expect(tab, findsOneWidget, reason: 'no "$label" tab');
  await tester.tap(tab, warnIfMissed: false);
}

final List<(String, ShotScreen, Future<void> Function(WidgetTester)?)> _shots = [
  ('store', ShotScreen.store, null),
  ('store-category-selected', ShotScreen.store, (tester) => _tapTab(tester, _firstCategory)),
  ('store-closed', ShotScreen.storeClosed, null),
];

void main() {
  setUpAll(() async {
    if (kShotsEnabled) await ShotWorld.setUp();
  });
  tearDownAll(() async {
    if (kShotsEnabled) await ShotWorld.tearDown();
  });

  for (final (name, screen, prepare) in _shots) {
    testWidgets('shot store3: $name', (tester) async {
      ShotWorld.backend.requests.clear();
      ShotWorld.backend.unmatched.clear();
      final result = await shootLightAndDark(
        tester,
        name,
        (_) => ShotApp(screen: screen),
        before: ShotWorld.beforePump,
        prepare: prepare,
        size: screen.size,
      );
      if (_log) {
        final file = File('$shotsDir${Platform.pathSeparator}_logs${Platform.pathSeparator}store3-$name.txt');
        file.parent.createSync(recursive: true);
        file.writeAsStringSync([
          '# $name',
          '## requests (${ShotWorld.backend.requests.length})',
          ...ShotWorld.backend.requests.map((r) => '$r'),
          '## unanswered',
          ...ShotWorld.backend.unmatched.map((r) => '$r'),
          '## render errors (${result.errors.length})',
          ...result.errors,
        ].join('\n'));
      }
      expect(result.errors, isEmpty);
      for (final f in result.files) {
        expect(f.lengthSync(), greaterThan(10000), reason: f.path);
      }
    }, skip: !kShotsEnabled || !shotSelected(name), timeout: const Timeout(Duration(minutes: 4)));
  }
}
