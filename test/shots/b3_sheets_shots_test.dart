// B3 (orders and tracking) shots that need a tap first: the sheets and dialogs of the order screens.
//
//   flutter test test/shots/b3_sheets_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=after
//
// writes reports/customer-redesign-2026-12/shots/<tag>-<name>-<light|dark>.png. Skipped without the define.
// Each case opens a real screen of the shot app, taps the control that opens the sheet / dialog (found by
// its visible text or tooltip, so the same test runs against the old and the new design) and shoots it.
// AASYOU_SHOTS_ONLY=return-dialog (comma separated) shoots only some.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import 'shot_app.dart';

class _Case {
  const _Case(this.name, this.screen, this.open, {this.size});

  final String name;
  final ShotScreen screen;
  final Future<void> Function(WidgetTester tester) open;

  /// Overrides the screen's own size (the return dialog fills the screen height).
  final Size? size;
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  expect(finder, findsWidgets, reason: 'no "$text" on screen');
  await tester.ensureVisible(finder.first);
  await tester.tap(finder.first);
}

final List<_Case> _cases = [
  _Case('return-dialog', ShotScreen.orderDetailsDelivered, (t) => _tapText(t, 'Return'), size: kShotSize),
  _Case('order-filter-sheet', ShotScreen.orders, (t) async {
    await t.tap(find.byTooltip('Filters').first);
  }),
  _Case('order-items-sheet', ShotScreen.orderDetailsFull, (t) => _tapText(t, 'Tata Salt Iodised 1 kg')),
  _Case('seller-feedback-sheet', ShotScreen.rateExperience, (t) => _tapText(t, 'Leave Seller Feedback')),
];

void main() {
  setUpAll(() async {
    if (kShotsEnabled) await ShotWorld.setUp();
  });
  tearDownAll(() async {
    if (kShotsEnabled) await ShotWorld.tearDown();
  });

  for (final c in _cases) {
    testWidgets('shot: ${c.name}', (tester) async {
      ShotWorld.backend.requests.clear();
      final result = await shootLightAndDark(
        tester,
        c.name,
        (_) => ShotApp(screen: c.screen),
        before: ShotWorld.beforePump,
        size: c.size ?? c.screen.size,
        prepare: (t) async {
          await c.open(t);
          await settleShot(t);
        },
      );
      for (final f in result.files) {
        expect(f.lengthSync(), greaterThan(10000), reason: f.path);
      }
    }, skip: !kShotsEnabled || !shotSelected(c.name), timeout: const Timeout(Duration(minutes: 4)));
  }
}
