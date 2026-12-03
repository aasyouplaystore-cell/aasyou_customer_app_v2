// Tablet shots of the shell (tab screens inside the Dashboard: NavigationRail on the landscape tablet,
// bottom nav on the portrait tablet), light and dark (docs/CUSTOMER-TABLET-2026-12.md).
//
//   flutter test test/shots/tablet_shell_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=tablet
//
// writes D:/Current_Developments/aasyou_2.0/reports/tablet-2026-12/customer/<tag>-shell-<screen>-<tablet-land|tablet-port>-<light|dark>.png
// (AASYOU_SHOTS_DIR overrides). Skipped without the define. AASYOU_SHOTS_ONLY filters by the full shot name.
import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import 'shot_app.dart';

const _screens = [
  ShotScreen.home,
  ShotScreen.markets,
  ShotScreen.storesTab,
  ShotScreen.account,
  ShotScreen.orders,
];

void main() {
  setUpAll(() async {
    if (kShotsEnabled) await ShotWorld.setUp();
  });
  tearDownAll(() async {
    if (kShotsEnabled) await ShotWorld.tearDown();
  });

  for (final screen in _screens) {
    for (final entry in kShotTabletSizes.entries) {
      final name = 'shell-${screen.shotName}-${entry.key}';
      testWidgets('tablet shot: $name', (tester) async {
        final result = await shootLightAndDark(
          tester,
          name,
          (_) => ShotApp(screen: screen),
          before: ShotWorld.beforePump,
          size: entry.value,
          dir: tabletShotsDir,
        );
        for (final f in result.files) {
          expect(f.lengthSync(), greaterThan(10000), reason: f.path);
        }
        final overflow = result.errors.where((e) => e.contains('overflowed')).toList();
        expect(overflow, isEmpty, reason: overflow.join('\n'));
      }, skip: !kShotsEnabled || !shotSelected(name), timeout: const Timeout(Duration(minutes: 4)));
    }
  }
}
