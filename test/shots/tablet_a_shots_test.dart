// Tablet shots of group A (browse and discovery) at 1280x800 (expanded) and 800x1280 (medium),
// docs/CUSTOMER-TABLET-2026-12.md.
//
//   flutter test test/shots/tablet_a_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=tablet
//
// writes D:/Current_Developments/aasyou_2.0/reports/tablet-2026-12/customer/<tag>-a-<screen>-<tablet-land|tablet-port>-<light|dark>.png
// (AASYOU_SHOTS_DIR overrides). Skipped without the define. AASYOU_SHOTS_ONLY filters by the full shot name;
// AASYOU_SHOTS_LIGHT_ONLY=true skips the dark variants (the dark ones that matter most are home, store and
// category-products: shoot those without the define).
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import 'shot_app.dart';
import 'shots_b4.dart';

const _screens = [
  ShotScreen.home,
  ShotScreen.homeFull,
  ShotScreen.markets,
  ShotScreen.marketDetail,
  ShotScreen.marketDetailStores,
  ShotScreen.storesTab,
  ShotScreen.store,
  ShotScreen.categoryProducts,
  ShotScreen.search,
  ShotScreen.searchResults,
  ShotScreen.categories,
  ShotScreen.subCategories,
  ShotScreen.brands,
  ShotScreen.wishlist,
  ShotScreen.wishlistProducts,
  ShotScreen.saveForLater,
  ShotScreen.shoppingList,
  ShotScreen.deliveryZones,
  ShotScreen.deliveryZoneDetail,
];

/// `home-full` is a long page: twice the tablet height so every section shows in one image.
Size _sizeFor(ShotScreen screen, Size tablet) =>
    screen == ShotScreen.homeFull ? Size(tablet.width, tablet.height * 2) : tablet;

void main() {
  setUpAll(() async {
    if (!kShotsEnabled) return;
    await ShotWorld.setUp();
    // The Google map of the zone detail draws a street-grid stand-in (no native view in a widget test).
    installB4ShotPlatform();
  });
  tearDownAll(() async {
    if (kShotsEnabled) await ShotWorld.tearDown();
  });

  for (final screen in _screens) {
    for (final entry in kShotTabletSizes.entries) {
      final name = 'a-${screen.shotName}-${entry.key}';
      testWidgets('tablet shot: $name', (tester) async {
        final result = await shootLightAndDark(
          tester,
          name,
          (_) => ShotApp(screen: screen),
          before: ShotWorld.beforePump,
          size: _sizeFor(screen, entry.value),
          dir: tabletShotsDir,
        );
        for (final f in result.files) {
          expect(f.lengthSync(), greaterThan(10000), reason: f.path);
        }
        final overflow = result.errors.where((e) => e.contains('overflowed')).toList();
        expect(overflow, isEmpty, reason: overflow.join('\n'));
        // The image cache schedules a 10 s clean-up for a picture first seen inside the test (the wishlist
        // pane's products): let it run so no timer outlives the test.
        await tester.pump(const Duration(seconds: 11));
      }, skip: !kShotsEnabled || !shotSelected(name), timeout: const Timeout(Duration(minutes: 4)));
    }
  }
}
