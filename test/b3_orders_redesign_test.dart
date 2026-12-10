// Orders and tracking redesign (B3, Dec 2026): the status timeline, the My Orders card, the tracking route
// timeline and the order_meta_card overflow fix.
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/model/delivery_tracking_model.dart';
import 'package:aasyou/screens/my_orders/model/order_detail_model.dart';
import 'package:aasyou/screens/my_orders/model/order_status.dart';
import 'package:aasyou/screens/my_orders/model/order_timeline.dart';
import 'package:aasyou/screens/my_orders/widgets/delivery_details_section.dart';
import 'package:aasyou/screens/my_orders/widgets/my_order_card.dart';
import 'package:aasyou/screens/my_orders/widgets/order_meta_card.dart';
import 'package:aasyou/screens/my_orders/widgets/order_status_hero_card.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {double width = 412, double textScale = 1.0}) => ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(size: Size(width, 900), textScaler: TextScaler.linear(textScale)),
          child: Scaffold(body: SingleChildScrollView(child: SizedBox(width: width, child: child))),
        ),
      ),
    );

List<DsStepState> _states(List<DsTimelineStep> steps) => [for (final s in steps) s.state];

void main() {
  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  group('order timeline', () {
    test('delivery order walks placed > confirmed > packed > out for delivery > delivered', () {
      List<DsStepState> at(OrderStatus s) =>
          _states(buildOrderTimelineSteps(l10n, s, selfPickup: false));
      const d = DsStepState.done, c = DsStepState.current, u = DsStepState.upcoming;
      // Client bug (#133, 2 Dec): an order the store has not accepted yet showed "Confirmed" as the current
      // step under an "Awaiting confirmation" hero. It is current on "Order placed" until the store accepts.
      expect(at(OrderStatus.placed), [c, u, u, u, u]);
      expect(at(OrderStatus.partiallyAccepted), [c, u, u, u, u]);
      expect(at(OrderStatus.confirmed), [d, c, u, u, u]);
      expect(at(OrderStatus.preparing), [d, c, u, u, u]);
      expect(at(OrderStatus.readyForPickup), [d, d, c, u, u]);
      expect(at(OrderStatus.assigned), [d, d, c, u, u]);
      expect(at(OrderStatus.shipped), [d, d, d, c, u]);
      expect(at(OrderStatus.outForDelivery), [d, d, d, c, u]);
      expect(at(OrderStatus.delivered), [d, d, d, d, d]);
    });

    test('the server statuses land on the step the order is really in', () {
      List<DsStepState> raw(String status, {bool selfPickup = false}) => _states(
          buildOrderTimelineSteps(l10n, OrderStatusX.fromString(status), selfPickup: selfPickup));
      const d = DsStepState.done, c = DsStepState.current, u = DsStepState.upcoming;
      expect(raw('pending'), [c, u, u, u, u]);
      expect(raw('awaiting_store_response'), [c, u, u, u, u]);
      expect(raw('partially_accepted'), [c, u, u, u, u]);
      expect(raw('accepted_by_seller'), [d, c, u, u, u]);
      expect(raw('preparing'), [d, c, u, u, u]);
      expect(raw('ready_for_pickup'), [d, d, c, u, u]);
      expect(raw('assigned'), [d, d, c, u, u]);
      expect(raw('collected'), [d, d, d, c, u]);
      expect(raw('out_for_delivery'), [d, d, d, c, u]);
      expect(raw('delivered'), [d, d, d, d, d]);
      expect(raw('awaiting_store_response', selfPickup: true), [c, u, u, u]);
      expect(raw('accepted_by_seller', selfPickup: true), [d, c, u, u]);
      expect(raw('ready_for_customer_pickup', selfPickup: true), [d, d, c, u]);
      expect(raw('picked_up_by_customer', selfPickup: true), [d, d, d, d]);
      for (final off in ['cancelled', 'rejected', 'rejected_by_seller', 'failed', 'returned', 'refunded', '??']) {
        expect(raw(off), isEmpty, reason: off);
      }
    });

    test('self pickup has four steps ending in picked up', () {
      final steps = buildOrderTimelineSteps(l10n, OrderStatus.readyForCustomerPickup, selfPickup: true);
      expect(steps.map((s) => s.title), ['Order placed', 'Confirmed', 'Ready for pickup', 'Picked up']);
      expect(_states(steps), [DsStepState.done, DsStepState.done, DsStepState.current, DsStepState.upcoming]);
      expect(
        buildOrderTimelineSteps(l10n, OrderStatus.pickedUpByCustomer, selfPickup: true).map((s) => s.state),
        everyElement(DsStepState.done),
      );
    });

    test('cancelled, failed, returned and unknown orders show no timeline', () {
      for (final s in [OrderStatus.cancelled, OrderStatus.failed, OrderStatus.returned, OrderStatus.unknown]) {
        expect(buildOrderTimelineSteps(l10n, s, selfPickup: false), isEmpty, reason: '$s');
      }
    });

    test('the placed and delivered times show under the first and last step', () {
      final steps = buildOrderTimelineSteps(
        l10n,
        OrderStatus.delivered,
        selfPickup: false,
        placedAt: '2026-12-01T10:00:00',
        doneAt: '2026-12-01T10:40:00',
      );
      expect(steps.first.subtitle, contains('1 Dec'));
      expect(steps.last.subtitle, contains('1 Dec'));
      expect(steps[1].subtitle, isNull);
    });

    test('a placed order shows when it was placed under its current first step, no finish time', () {
      final steps = buildOrderTimelineSteps(
        l10n,
        OrderStatus.placed,
        selfPickup: false,
        placedAt: '2026-12-02T17:23:12',
        doneAt: '2026-12-02T17:23:12',
      );
      expect(steps.first.state, DsStepState.current);
      expect(steps.first.subtitle, contains('2 Dec'));
      expect(steps.last.subtitle, isNull);
    });
  });

  group('OrderStatusHeroCard', () {
    OrderDetailData order(String status) =>
        OrderDetailData.fromJson({'id': 7, 'slug': 'order-7', 'status': status, 'items': <dynamic>[]});

    testWidgets('shows the timeline and a Track button only when a tracking action is given', (tester) async {
      var tracked = 0;
      await tester.pumpWidget(_app(OrderStatusHeroCard(
        order: order('out_for_delivery'),
        status: OrderStatus.outForDelivery,
        onTrack: () => tracked++,
      )));
      expect(find.text('Order placed'), findsOneWidget);
      expect(find.text('Out for delivery'), findsOneWidget);
      await tester.tap(find.text('Track your order'));
      expect(tracked, 1);

      await tester.pumpWidget(_app(OrderStatusHeroCard(order: order('delivered'), status: OrderStatus.delivered)));
      expect(find.text('Track your order'), findsNothing);
    });

    testWidgets('an order waiting for the store is in progress on "Order placed", not on "Confirmed"',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(OrderStatusHeroCard(
        order: order('awaiting_store_response'),
        status: OrderStatusX.fromString('awaiting_store_response'),
      )));
      expect(find.text('Awaiting confirmation'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Order placed, In progress')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Confirmed, Pending')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Confirmed, In progress')), findsNothing);
      semantics.dispose();
    });

    testWidgets('a cancelled order has no timeline', (tester) async {
      await tester.pumpWidget(_app(OrderStatusHeroCard(order: order('cancelled'), status: OrderStatus.cancelled)));
      expect(find.text('Order placed'), findsNothing);
      expect(find.text('Order cancelled'), findsOneWidget);
    });
  });

  group('OrderDeliveryCard (My Orders)', () {
    Widget card({required String status, bool delivered = false, bool rider = false}) => OrderDeliveryCard(
          status: status,
          statusLabel: status,
          dateTime: '2 Dec, 1:36 pm',
          productImages: const ['', ''],
          shops: const ['Sharma Kirana Store', 'Gupta General Store'],
          itemTitles: const ['Atta 5 kg', 'Toor Dal 1 kg', 'Salt 1 kg'],
          total: '₹284.00',
          onRateOrder: () {},
          onTrackOrder: () {},
          isDelivered: delivered,
          isDeliveryBoyAssigned: rider,
          orderSlug: 'ord-1',
          orderId: '30512',
        );

    testWidgets('shows the first shop in CAPS, the items line and the total', (tester) async {
      await tester.pumpWidget(_app(card(status: 'Out for delivery', rider: true)));
      expect(find.text('SHARMA KIRANA STORE +1'), findsOneWidget);
      expect(find.text('Atta 5 kg + 2 more'), findsOneWidget);
      expect(find.text('₹284.00'), findsOneWidget);
      expect(find.text('Track your order'), findsOneWidget);
      expect(find.text('Rate Order'), findsNothing);
    });

    testWidgets('a delivered order offers Rate Order, a cancelled one no action', (tester) async {
      await tester.pumpWidget(_app(card(status: 'Delivered', delivered: true)));
      expect(find.text('Rate Order'), findsOneWidget);
      await tester.pumpWidget(_app(card(status: 'Cancelled')));
      expect(find.text('Rate Order'), findsNothing);
      expect(find.text('Track your order'), findsNothing);
    });
  });

  group('DeliveryDetailsSection', () {
    RouteDetail stop(bool collected) => RouteDetail(storeName: 'S', isCollected: collected);

    test('collected stops are done, the next one is current, the rest upcoming', () {
      expect(
        DeliveryDetailsSection.stepStates([stop(true), stop(false), stop(false)], isDelivered: false),
        [DsStepState.done, DsStepState.current, DsStepState.upcoming],
      );
      expect(
        DeliveryDetailsSection.stepStates([stop(true), stop(false)], isDelivered: true),
        everyElement(DsStepState.done),
      );
    });
  });

  group('OrderMetaCard overflow (bug found by the shot harness)', () {
    // order_meta_card.dart:123 overflowed by a few px: the value Text sat in a Row without Flexible, so a
    // long "Placed on" date next to a trailing icon pushed past the half of the row it was given.
    testWidgets('a long value does not overflow at a narrow width and large text', (tester) async {
      await tester.pumpWidget(_app(
        const OrderMetaCard(
          orderId: '3051234567',
          paymentMethod: 'posKhata',
          createdAt: '2026-12-01T18:32:00.000000Z',
          invoiceUrl: 'https://example.com/invoice.pdf',
        ),
        width: 320,
        textScale: 1.6,
      ));
      expect(tester.takeException(), isNull);
      expect(find.text('#3051234567'), findsOneWidget);
    });
  });
}
