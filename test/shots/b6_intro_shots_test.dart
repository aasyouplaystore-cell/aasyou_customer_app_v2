// Shots of the intro slider's other pages (B6): the generic screen shot test only sees page 1.
//
//   flutter test test/shots/b6_intro_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=after
//
// writes <tag>-intro-2 / -3 / -4 (light and dark) next to the other shots. Skipped without the define.
import 'package:aasyou/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import 'shot_app.dart';

void main() {
  setUpAll(() async {
    if (kShotsEnabled) await ShotWorld.setUp();
  });
  tearDownAll(() async {
    if (kShotsEnabled) await ShotWorld.tearDown();
  });

  for (final page in [2, 3, 4]) {
    testWidgets('shot: intro-$page', (tester) async {
      final next = AppLocalizationsEn().next;
      final result = await shootLightAndDark(
        tester,
        'intro-$page',
        (_) => const ShotApp(screen: ShotScreen.intro),
        before: ShotWorld.beforePump,
        prepare: (tester) async {
          for (var i = 1; i < page; i++) {
            await tester.tap(find.text(next));
            await tester.pump(const Duration(milliseconds: 400));
            await tester.pump(const Duration(milliseconds: 400));
          }
        },
      );
      for (final f in result.files) {
        expect(f.lengthSync(), greaterThan(10000), reason: f.path);
      }
    }, skip: !kShotsEnabled || !shotSelected('intro-$page'), timeout: const Timeout(Duration(minutes: 4)));
  }
}
