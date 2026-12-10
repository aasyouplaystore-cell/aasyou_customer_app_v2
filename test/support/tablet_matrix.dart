// Tablet sweep (Dec 2026, docs/TABLET-SWEEP-2026-12-11.md): every real screen of the shot harness at every
// tablet window the app must handle, plus two phones. Shared by the test/tablet_matrix_*_test.dart files
// (one file per screen group, so `flutter test` runs the groups in parallel).
//
// Each case opens the real app on one route (test/shots/shot_app.dart: real blocs, fake network) at one
// logical size and fails on any layout error (RenderFlex overflow, unbounded constraints, ...) or exception.
//
// Optional pictures (test-only, for the before/after review of the sweep):
//   flutter test test/tablet_matrix_a_test.dart --dart-define=AASYOU_SHOTS=true \
//     --dart-define=AASYOU_SHOTS_DIR=<absolute dir> [--dart-define=AASYOU_SHOTS_ONLY=home,cart]
// writes `<screen>-<size name>.png` (light theme): phones at 2x (to compare phone pixels before/after),
// tablets at 1x.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../shots/shot_app.dart';
import '../shots/shots_b4.dart';
import 'shot_harness.dart';

/// One window the app must lay out cleanly in: a short name (file names, failure messages) and its size.
typedef MatrixSize = ({String name, Size size});

/// Phones: their layout must not change (compact class, today's code path).
const List<MatrixSize> kMatrixPhones = [
  (name: 'phone-360x800', size: Size(360, 800)),
  (name: 'phone-412x915', size: Size(412, 915)),
];

/// Every tablet window of the sweep (logical px). Medium = tablet narrower than 840, expanded = 840 or wider.
const List<MatrixSize> kMatrixTablets = [
  (name: '7in-600x1024', size: Size(600, 1024)), // medium
  (name: '7in-1024x600', size: Size(1024, 600)), // expanded, very short
  (name: '10in-800x1280', size: Size(800, 1280)), // medium (also the 8" tablet)
  (name: '10in-1280x800', size: Size(1280, 800)), // expanded
  (name: '11in-834x1194', size: Size(834, 1194)), // medium (6dp under the expanded line)
  (name: '11in-1194x834', size: Size(1194, 834)), // expanded
  (name: '12in-1024x1366', size: Size(1024, 1366)), // expanded portrait
  (name: '12in-1366x1024', size: Size(1366, 1024)), // expanded
  (name: 'fold-673x841', size: Size(673, 841)), // medium, almost square
  (name: 'fold-841x673', size: Size(841, 673)), // expanded by 1dp, short
  (name: 'fold-884x1104', size: Size(884, 1104)), // expanded portrait
  (name: 'fold-1104x884', size: Size(1104, 884)), // expanded
];

const List<MatrixSize> kMatrixSizes = [...kMatrixPhones, ...kMatrixTablets];

/// Screens of the harness the matrix skips: a taller copy of another screen with the same data.
const Set<ShotScreen> kMatrixDuplicates = {
  ShotScreen.homeFull,
  ShotScreen.cartFull,
  ShotScreen.accountFull,
  ShotScreen.orderDetailsFull,
  ShotScreen.deliveryTrackingFull,
};

/// The screen groups, one test file each (`test/tablet_matrix_<group>_test.dart`). Together they hold every
/// [ShotScreen] except [kMatrixDuplicates] (tablet_matrix_a_test.dart checks that).
const Map<String, List<ShotScreen>> kMatrixGroups = {
  'a': [
    // Home and browse.
    ShotScreen.home,
    ShotScreen.homeFewCategories,
    ShotScreen.homeOneCategory,
    ShotScreen.homeEmptySections,
    ShotScreen.markets,
    ShotScreen.marketDetail,
    ShotScreen.marketDetailStores,
    ShotScreen.storesTab,
    ShotScreen.categories,
    ShotScreen.subCategories,
    ShotScreen.brands,
    ShotScreen.followedShops,
  ],
  'b': [
    // Stores, products, search.
    ShotScreen.store,
    ShotScreen.storeClosed,
    ShotScreen.productDetails,
    ShotScreen.productDetailsFull,
    ShotScreen.productDetailsAdd,
    ShotScreen.productDetailsOtherShop,
    ShotScreen.reviewsList,
    ShotScreen.faqList,
    ShotScreen.categoryProducts,
    ShotScreen.categoryProductsSub,
    ShotScreen.search,
    ShotScreen.searchResults,
  ],
  'c': [
    // Cart, checkout, addresses, location.
    ShotScreen.cart,
    ShotScreen.checkoutAddress,
    ShotScreen.payment,
    ShotScreen.paymentShops,
    ShotScreen.promoCodes,
    ShotScreen.orderSuccess,
    ShotScreen.locationPicker,
    ShotScreen.addressAdd,
    ShotScreen.deliveryZones,
    ShotScreen.deliveryZoneDetail,
  ],
  'd': [
    // Orders and tracking.
    ShotScreen.orders,
    ShotScreen.orderDetails,
    ShotScreen.orderDetailsDelivered,
    ShotScreen.orderDetailsCancelled,
    ShotScreen.orderDetailsPlaced,
    ShotScreen.orderDelivered,
    ShotScreen.deliveryTracking,
    ShotScreen.rateExperience,
    ShotScreen.parcelTrack,
    ShotScreen.posBillMissing,
  ],
  'e': [
    // Account, money, lists. User profile first: a Hive write another screen starts inside the fake-async
    // zone may never finish and would block its own (as in test/shots/screens_shots_test.dart).
    ShotScreen.userProfile,
    ShotScreen.account,
    ShotScreen.wallet,
    ShotScreen.addMoney,
    ShotScreen.transactions,
    ShotScreen.orderTransactions,
    ShotScreen.referAndEarn,
    ShotScreen.khata,
    ShotScreen.khataPassbook,
    ShotScreen.notifications,
    ShotScreen.support,
    ShotScreen.policy,
  ],
  'f': [
    // Wishlists and lists.
    ShotScreen.wishlist,
    ShotScreen.wishlistProducts,
    ShotScreen.sharedWishlist,
    ShotScreen.sharedWishlistMissing,
    ShotScreen.saveForLater,
    ShotScreen.shoppingList,
  ],
  'g': [
    // Sign-in, onboarding, system pages.
    ShotScreen.login,
    ShotScreen.loginPassword,
    ShotScreen.otp,
    ShotScreen.intro,
    ShotScreen.language,
    ShotScreen.register,
    ShotScreen.forgotPassword,
    ShotScreen.referralEntry,
    ShotScreen.emailVerification,
    ShotScreen.mobileVerification,
    ShotScreen.noInternet,
    ShotScreen.maintenance,
  ],
};

/// Call from setUpAll: the shot world (temp dir, fake network, pictures) and the map / geocoder stand-ins.
Future<void> setUpMatrix() async {
  await ShotWorld.setUp();
  installB4ShotPlatform();
}

/// Runs [body] and returns every render error and exception it raised (first line of each, plus the app
/// frame or widget it points at when Flutter names one).
Future<List<String>> captureLayoutErrors(WidgetTester tester, Future<void> Function() body) async {
  final errors = <String>[];
  final original = FlutterError.onError;
  FlutterError.onError = (details) => errors.add(_describe(details));
  try {
    await body();
  } finally {
    FlutterError.onError = original;
  }
  for (var e = tester.takeException(); e != null; e = tester.takeException()) {
    errors.add('$e'.split('\n').first);
  }
  return errors;
}

String _describe(FlutterErrorDetails details) {
  final message = details.exceptionAsString().split('\n').first;
  bool inApp(String l) => l.contains('package:aasyou/') || l.contains('/lib/screens/') || l.contains('/lib/utils/');
  final where = details.toString().split('\n').firstWhere(inApp, orElse: () => '').trim();
  return where.isEmpty ? message : '$message  @ $where';
}

/// Opens [screen] at [size] (logical, status bar 24dp like the shot harness) and returns its render errors.
/// Screens whose bloc chains Hive writes get their extra settle rounds ([ShotScreen.settleRounds]).
Future<List<String>> openMatrixScreen(WidgetTester tester, ShotScreen screen, Size size) async {
  await loadShotFonts();
  setShotView(tester, size: size);
  await ShotWorld.beforePump(tester, Brightness.light);
  return captureLayoutErrors(tester, () async {
    await pumpShot(tester, ShotApp(screen: screen));
    if (screen.settleRounds > 0) await settleShot(tester, rounds: screen.settleRounds);
  });
}

/// Disposes the app and lets the image cache's 10 s clean-up timer run.
Future<void> closeMatrixScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 11));
}

/// Writes the current frame to `<AASYOU_SHOTS_DIR>/<name>.png` when shots are on (phones 2x, tablets 1x).
Future<void> maybeWriteMatrixShot(WidgetTester tester, String name, Size size) async {
  if (!kShotsEnabled) return;
  const dir = String.fromEnvironment('AASYOU_SHOTS_DIR');
  if (dir.isEmpty) return;
  final ratio = size.shortestSide < 600 ? 2.0 : 1.0;
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(kShotBoundaryKey));
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: ratio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  });
  final file = File('$dir${Platform.pathSeparator}$name.png');
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!);
}

/// One test per screen: opens it at every [sizes] entry and fails with the list of (size: errors) found.
/// [check] runs after a clean open for targeted assertions (it may return more problems).
void matrixScreenTest(
  ShotScreen screen, {
  List<MatrixSize> sizes = kMatrixSizes,
  Future<List<String>> Function(WidgetTester tester, MatrixSize size)? check,
}) {
  if (!shotSelected(screen.shotName)) return;
  testWidgets('${screen.shotName}: lays out cleanly on every tablet and phone size', (tester) async {
    final problems = <String>[];
    for (final s in sizes) {
      final errors = await openMatrixScreen(tester, screen, s.size);
      if (errors.isEmpty && check != null) {
        errors.addAll(await captureLayoutErrors(tester, () async {
          errors.addAll(await check(tester, s));
        }));
      }
      await maybeWriteMatrixShot(tester, '${screen.shotName}-${s.name}', s.size);
      if (errors.isNotEmpty) problems.add('${s.name}: ${errors.toSet().join(' | ')}');
      await closeMatrixScreen(tester);
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 10)));
}

/// Fails when a [ShotScreen] is missing from [kMatrixGroups] (and is not a [kMatrixDuplicates] copy) or sits
/// in two groups, so a screen added to the harness is not silently left out of the sweep.
void matrixCoverageTest() {
  test('tablet matrix covers every harness screen exactly once', () {
    final seen = <ShotScreen, List<String>>{};
    kMatrixGroups.forEach((group, screens) {
      for (final s in screens) {
        seen.putIfAbsent(s, () => []).add(group);
      }
    });
    final missing = ShotScreen.values.where((s) => !seen.containsKey(s) && !kMatrixDuplicates.contains(s));
    final twice = seen.entries.where((e) => e.value.length > 1 || kMatrixDuplicates.contains(e.key));
    expect(missing.map((s) => s.shotName), isEmpty, reason: 'add these screens to a kMatrixGroups group');
    expect(twice.map((e) => '${e.key.shotName} in ${e.value}'), isEmpty);
  });
}

/// The whole test file of one [kMatrixGroups] group: the shot world once, then one test per screen.
void runMatrixGroup(String group, {Map<ShotScreen, Future<List<String>> Function(WidgetTester, MatrixSize)>? checks}) {
  setUpAll(setUpMatrix);
  tearDownAll(ShotWorld.tearDown);
  for (final screen in kMatrixGroups[group]!) {
    matrixScreenTest(screen, check: checks?[screen]);
  }
}
