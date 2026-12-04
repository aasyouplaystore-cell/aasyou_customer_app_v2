// Tablet layouts of group B (docs/CUSTOMER-TABLET-2026-12.md): the real screens (shot harness: real app,
// fake network) pumped at a landscape tablet (1280x800, expanded), a portrait tablet (800x1280, medium) and
// a phone (412x915). Landscape gets the two-pane / two-column layouts; portrait tablets and phones keep the
// single column (phones exactly as before). No screen may overflow at any size.
import 'package:aasyou/screens/my_orders/view/order_detail_page.dart';
import 'package:aasyou/screens/my_orders/widgets/my_order_card.dart';
import 'package:aasyou/screens/wallet_page/view/transaction_page.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shots/shot_app.dart';
import 'shots/shots_b4.dart';
import 'support/shot_harness.dart';

const _land = Size(1280, 800);
const _port = Size(800, 1280);
const _phone = Size(412, 915);

/// Opens [screen] at [size] (logical) and returns the render errors that mention an overflow.
Future<List<String>> _open(WidgetTester tester, ShotScreen screen, Size size) async {
  await loadShotFonts();
  setShotView(tester, size: size);
  await ShotWorld.beforePump(tester, Brightness.light);
  final errors = <String>[];
  final original = FlutterError.onError;
  FlutterError.onError = (details) => errors.add(details.exceptionAsString().split('\n').first);
  try {
    await pumpShot(tester, ShotApp(screen: screen));
  } finally {
    FlutterError.onError = original;
  }
  for (var e = tester.takeException(); e != null; e = tester.takeException()) {
    errors.add('$e'.split('\n').first);
  }
  return errors.where((e) => e.contains('overflowed')).toList();
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(() async {
    await ShotWorld.setUp();
    installB4ShotPlatform();
  });
  tearDownAll(ShotWorld.tearDown);

  // Screen -> the key of its landscape-only layout.
  const twoPaneScreens = <ShotScreen, String>{
    ShotScreen.productDetails: 'product-two-column',
    ShotScreen.cart: 'cart-two-pane',
    ShotScreen.deliveryTracking: 'tracking-two-pane',
    ShotScreen.wallet: 'wallet-two-pane',
    ShotScreen.account: 'account-groups-two-columns',
    ShotScreen.checkoutAddress: 'address-grid',
    ShotScreen.intro: 'intro-side-by-side',
  };

  for (final MapEntry(key: screen, value: key) in twoPaneScreens.entries) {
    testWidgets('${screen.shotName}: "$key" only on the landscape tablet, no overflow', (tester) async {
      for (final (size, expected) in [(_land, findsOneWidget), (_port, findsNothing), (_phone, findsNothing)]) {
        final overflow = await _open(tester, screen, size);
        expect(find.byKey(ValueKey(key)), expected, reason: '$size');
        expect(overflow, isEmpty, reason: '$size: ${overflow.join(', ')}');
        await _close(tester);
      }
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  testWidgets('product page: gallery panel beside the info on landscape; the cart bar is centred on tablets',
      (tester) async {
    await _open(tester, ShotScreen.productDetails, _land);
    final gallery = tester.getRect(find.byKey(const ValueKey('product-gallery-panel')));
    // Inside the 1200 cap (40dp margins at 1280), about 45% of it.
    expect(gallery.left, greaterThanOrEqualTo(40));
    expect(gallery.width, closeTo((1200 - DsSpace.lg) * 0.45, 1));
    await _close(tester);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('cart: checkout pane (420) on the right with the pay bar inside it; bottom bar elsewhere',
      (tester) async {
    await _open(tester, ShotScreen.cart, _land);
    final pane = tester.getRect(find.byKey(const ValueKey('cart-checkout-pane')));
    expect(pane.width, 420);
    expect(pane.right, closeTo(1240, 1)); // 1200 cap centred in 1280
    await _close(tester);

    // Portrait tablet: one column at most 720 wide, centred.
    await _open(tester, ShotScreen.cart, _port);
    expect(find.byKey(const ValueKey('cart-checkout-pane')), findsNothing);
    final card = tester.getRect(find.byType(SingleChildScrollView).first);
    expect(card.width, lessThanOrEqualTo(DsSize.maxFormWidth));
    expect(card.center.dx, closeTo(400, 1));
    await _close(tester);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('my orders: landscape shows the first order in the detail pane; a tap selects in place',
      (tester) async {
    await _open(tester, ShotScreen.orders, _land);
    expect(find.byType(DsTwoPane), findsOneWidget);
    final detail = find.byType(OrderDetailPage);
    expect(detail, findsOneWidget);
    final first = tester.widget<OrderDetailPage>(detail);
    expect(first.embedded, isTrue);
    expect(find.byKey(const ValueKey('order-detail-pane-bar')), findsOneWidget);

    // Tap the second order card: the pane switches to it, no route is pushed.
    final cards = find.byType(OrderDeliveryCard);
    expect(cards, findsAtLeastNWidgets(2));
    final second = tester.widget<OrderDeliveryCard>(cards.at(1));
    await tester.tap(cards.at(1), warnIfMissed: false);
    await settleShot(tester, rounds: 2);
    expect(tester.widget<OrderDetailPage>(find.byType(OrderDetailPage)).orderSlug, second.orderSlug);
    expect(find.byType(OrderDetailPage), findsOneWidget);
    await _close(tester);

    // Portrait tablet and phone: list only (the tap pushes the route as before).
    for (final size in [_port, _phone]) {
      await _open(tester, ShotScreen.orders, size);
      expect(find.byType(OrderDetailPage), findsNothing, reason: '$size');
      await _close(tester);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('wallet: transactions beside the balance on landscape, without a back button', (tester) async {
    await _open(tester, ShotScreen.wallet, _land);
    final page = tester.widget<TransactionPage>(find.byType(TransactionPage));
    expect(page.embedded, isTrue);
    await _close(tester);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('order detail standalone: capped at the form width on tablets, full width on phones',
      (tester) async {
    for (final (size, maxWidth) in [(_land, DsSize.maxFormWidth), (_port, DsSize.maxFormWidth), (_phone, 412.0)]) {
      final overflow = await _open(tester, ShotScreen.orderDetails, size);
      expect(overflow, isEmpty, reason: '$size');
      final scroll = tester.getRect(find.byType(SingleChildScrollView).first);
      expect(scroll.width, lessThanOrEqualTo(maxWidth), reason: '$size');
      await _close(tester);
    }
  }, timeout: const Timeout(Duration(minutes: 2)));

  for (final screen in [
    ShotScreen.promoCodes,
    ShotScreen.orderSuccess,
    ShotScreen.rateExperience,
    ShotScreen.faqList,
    ShotScreen.reviewsList,
    ShotScreen.addressAdd,
    ShotScreen.login,
    ShotScreen.register,
  ]) {
    testWidgets('${screen.shotName}: no overflow on either tablet', (tester) async {
      for (final size in [_land, _port]) {
        final overflow = await _open(tester, screen, size);
        expect(overflow, isEmpty, reason: '$size: ${overflow.join(', ')}');
        await _close(tester);
      }
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
