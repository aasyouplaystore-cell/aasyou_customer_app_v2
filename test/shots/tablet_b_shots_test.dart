// Tablet shots of group B (buy, orders, account, auth) at 1280x800 (landscape, expanded) and 800x1280
// (portrait, medium), light and dark (docs/CUSTOMER-TABLET-2026-12.md).
//
//   flutter test test/shots/tablet_b_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=tablet
//
// writes D:/Current_Developments/aasyou_2.0/reports/tablet-2026-12/customer/<tag>-b-<screen>-<tablet-land|tablet-port>-<light|dark>.png
// (AASYOU_SHOTS_DIR overrides). Skipped without the define. AASYOU_SHOTS_ONLY filters by the full shot name
// (e.g. b-cart-tablet-land); AASYOU_SHOTS_LIGHT_ONLY=true skips the dark pass.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import 'shot_app.dart';
import 'shots_b4.dart';

/// The "-full" shots show a long page in one image: same width (same breakpoint), taller window.
const Map<String, Size> _tallSizes = {'tablet-land': Size(1280, 1800), 'tablet-port': Size(800, 2400)};

const _screens = <(ShotScreen, bool)>[
  // First: its bloc chains Hive writes that another screen's pending write can block (see screens_shots_test).
  (ShotScreen.userProfile, false),
  (ShotScreen.productDetails, false),
  (ShotScreen.productDetailsFull, true),
  (ShotScreen.cart, false),
  (ShotScreen.cartFull, true),
  (ShotScreen.checkoutAddress, false),
  (ShotScreen.addressAdd, false),
  (ShotScreen.payment, false),
  (ShotScreen.promoCodes, false),
  (ShotScreen.orders, false),
  (ShotScreen.orderDetails, false),
  (ShotScreen.deliveryTracking, false),
  (ShotScreen.orderSuccess, false),
  (ShotScreen.account, false),
  (ShotScreen.wallet, false),
  (ShotScreen.khata, false),
  (ShotScreen.login, false),
  (ShotScreen.otp, false),
  (ShotScreen.register, false),
  (ShotScreen.intro, false),
  // Extra sub-pages (not in the brief's list, cheap to keep an eye on).
  (ShotScreen.transactions, false),
  (ShotScreen.reviewsList, false),
  (ShotScreen.faqList, false),
  (ShotScreen.rateExperience, false),
  (ShotScreen.language, false),
  (ShotScreen.referAndEarn, false),
  (ShotScreen.support, false),
];

void main() {
  setUpAll(() async {
    if (!kShotsEnabled) return;
    await ShotWorld.setUp();
    // Drawn stand-in for the Google map (location picker, tracking): a widget test has no native view.
    installB4ShotPlatform();
  });
  tearDownAll(() async {
    if (kShotsEnabled) await ShotWorld.tearDown();
  });

  for (final (screen, tall) in _screens) {
    for (final entry in kShotTabletSizes.entries) {
      final name = 'b-${screen.shotName}-${entry.key}';
      testWidgets('tablet shot: $name', (tester) async {
        final result = await shootLightAndDark(
          tester,
          name,
          (_) => ShotApp(screen: screen),
          before: ShotWorld.beforePump,
          size: tall ? _tallSizes[entry.key]! : entry.value,
          prepare: screen.settleRounds == 0 ? null : (t) => settleShot(t, rounds: screen.settleRounds),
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

  // The add-address form open (location picker: map | form on the landscape tablet).
  final form = kB4Shots.firstWhere((s) => s.name == 'address-form');
  for (final entry in kShotTabletSizes.entries) {
    final name = 'b-address-form-${entry.key}';
    testWidgets('tablet shot: $name', (tester) async {
      final result = await shootLightAndDark(
        tester,
        name,
        (_) => ShotApp(screen: form.screen),
        before: ShotWorld.beforePump,
        prepare: form.prepare,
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
