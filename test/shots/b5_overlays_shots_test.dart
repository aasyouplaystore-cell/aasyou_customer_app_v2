// B5 overlay shots: the Account tab with the appearance sheet, the language sheet and the logout dialog
// open (new names, so there is no before shot).
//
//   flutter test test/shots/b5_overlays_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=after
//
// Writes reports/customer-redesign-2026-12/shots/<tag>-<overlay>-<light|dark>.png. Skipped without the define.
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

  // (shot name, text of the Account row that opens it)
  const overlays = <(String, String)>[
    ('appearance-sheet', 'Appearance'),
    ('language-sheet', 'Language'),
    ('logout-dialog', 'Logout'),
  ];

  for (final (name, rowText) in overlays) {
    testWidgets('shot: $name', (tester) async {
      await shootLightAndDark(
        tester,
        name,
        (_) => const ShotApp(screen: ShotScreen.accountFull),
        before: ShotWorld.beforePump,
        size: ShotScreen.accountFull.size,
        prepare: (t) async {
          await t.tap(find.text(rowText).first);
          await t.pump(const Duration(milliseconds: 400));
        },
      );
    }, skip: !kShotsEnabled || !shotSelected(name), timeout: const Timeout(Duration(minutes: 4)));
  }
}
