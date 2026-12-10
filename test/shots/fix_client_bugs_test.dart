// The client's two flow bugs of 2 Dec 2026, driven through the real app (real router, blocs, repositories and
// Dio against the fake network of test/support/shot_http.dart), plus their shots:
//
//   flutter test test/shots/fix_client_bugs_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=after2
//
// 1. "Cancel nahi ho raha" (order #133, awaiting_store_response): Cancel order > Cancel item > Yes must send
//    POST user/orders/items/{id}/cancel.
// 2. "Order went out with the other shop's product": Add a product of another shop (the cart holds two shops
//    already) and "View cart" at once; the add must reach the server (POST user/cart/add) before the cart page
//    loads the server cart.
// Skipped without the define, like every harness test.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import 'shot_app.dart';

Future<void> _tapText(WidgetTester tester, String text, {bool last = false}) async {
  final finder = find.text(text);
  expect(finder, findsWidgets, reason: 'no "$text" on screen');
  final target = last ? finder.last : finder.first;
  await tester.ensureVisible(target);
  await tester.tap(target);
}

/// Runs [body] on [screen] in the light theme, recording render errors instead of failing on them.
Future<List<String>> _onScreen(WidgetTester tester, ShotScreen screen, Future<void> Function() body) async {
  await loadShotFonts();
  setShotView(tester, size: screen.size);
  final errors = <String>[];
  final original = FlutterError.onError;
  FlutterError.onError = (d) => errors.add(d.exceptionAsString().split('\n').first);
  try {
    await ShotWorld.beforePump(tester, Brightness.light);
    ShotWorld.backend.requests.clear();
    await pumpShot(tester, ShotApp(screen: screen));
    await body();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  } finally {
    FlutterError.onError = original;
  }
  return errors;
}

void main() {
  setUpAll(() async {
    if (kShotsEnabled) await ShotWorld.setUp();
  });
  tearDownAll(() async {
    if (kShotsEnabled) await ShotWorld.tearDown();
  });

  testWidgets('order waiting for the store: Cancel order > Cancel item > Yes sends the cancel request',
      (tester) async {
    final errors = await _onScreen(tester, ShotScreen.orderDetailsPlaced, () async {
      await _tapText(tester, 'Cancel order');
      await settleShot(tester);
      await writeShot(tester, shotFileName('cancel-dialog', Brightness.light));
      await _tapText(tester, 'Cancel item');
      await settleShot(tester);
      await _tapText(tester, 'Yes', last: true);
      await settleShot(tester);
    });
    final posts = ShotWorld.backend.requests.where((r) => r.method == 'POST').map((r) => r.apiPath).toList();
    expect(posts, contains(matches(RegExp(r'^user/orders/items/\d+/cancel$'))));
    expect(errors, isEmpty);
  }, skip: !kShotsEnabled, timeout: const Timeout(Duration(minutes: 4)));

  testWidgets('Add then View cart at once: the add reaches the server before the cart page loads the cart',
      (tester) async {
    late int tappedViewCartAt;
    final errors = await _onScreen(tester, ShotScreen.productDetailsOtherShop, () async {
      await _tapText(tester, 'Add to cart');
      // Well inside the 600 ms debounce: the item is only on the phone.
      await tester.pump(const Duration(milliseconds: 150));
      expect(ShotWorld.backend.requests.where((r) => r.apiPath == 'user/cart/add'), isEmpty);
      tappedViewCartAt = ShotWorld.backend.requests.length;
      await _tapText(tester, 'View cart');
      await settleShot(tester);
      await writeShot(tester, shotFileName('cart-after-add', Brightness.light));
    });
    final after = ShotWorld.backend.requests.skip(tappedViewCartAt).toList();
    final add = after.indexWhere((r) => r.method == 'POST' && r.apiPath == 'user/cart/add');
    final cartGet = after.indexWhere((r) => r.method == 'GET' && r.apiPath == 'user/cart');
    expect(add, isNonNegative, reason: 'the add was sent');
    expect(cartGet, isNonNegative, reason: 'the cart page loaded the cart');
    expect(add, lessThan(cartGet), reason: 'the cart page waits for the add (client, order #133)');
    expect(errors, isEmpty);
  }, skip: !kShotsEnabled, timeout: const Timeout(Duration(minutes: 4)));
}
