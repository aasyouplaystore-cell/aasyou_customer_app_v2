import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/model/order_detail_model.dart';
import 'package:aasyou/screens/my_orders/model/order_status.dart';
import 'package:aasyou/screens/my_orders/widgets/order_status_hero_card.dart';

/// Self-pickup orders move ready_for_customer_pickup -> picked_up_by_customer.
/// Until 2026-11-12 both parsed to OrderStatus.unknown, so the hero pill read
/// "UNKNOWN", and the "head to the store" copy was attached to ready_for_pickup,
/// which is the DELIVERY status meaning "packed, waiting for the rider".
void main() {
  group('OrderStatusX.fromString', () {
    test('maps both self-pickup statuses', () {
      expect(OrderStatusX.fromString('ready_for_customer_pickup'),
          OrderStatus.readyForCustomerPickup);
      expect(OrderStatusX.fromString('picked_up_by_customer'),
          OrderStatus.pickedUpByCustomer);
      expect(OrderStatusX.fromString('ready_for_pickup'),
          OrderStatus.readyForPickup);
    });

    test('maps the order statuses the server really sends (OrderStatusEnum)', () {
      expect(OrderStatusX.fromString('pending'), OrderStatus.placed);
      expect(OrderStatusX.fromString('awaiting_store_response'), OrderStatus.placed);
      expect(OrderStatusX.fromString('partially_accepted'), OrderStatus.partiallyAccepted);
      // These three parsed to unknown before (hero pill "UNKNOWN", raw code as the headline, no timeline).
      expect(OrderStatusX.fromString('accepted_by_seller'), OrderStatus.confirmed);
      expect(OrderStatusX.fromString('rejected_by_seller'), OrderStatus.cancelled);
      expect(OrderStatusX.fromString('collected'), OrderStatus.outForDelivery);
      expect(OrderStatusX.fromString('preparing'), OrderStatus.preparing);
      expect(OrderStatusX.fromString('assigned'), OrderStatus.assigned);
      expect(OrderStatusX.fromString('out_for_delivery'), OrderStatus.outForDelivery);
      expect(OrderStatusX.fromString('delivered'), OrderStatus.delivered);
      expect(OrderStatusX.fromString('cancelled'), OrderStatus.cancelled);
      expect(OrderStatusX.fromString('failed'), OrderStatus.failed);
    });

    test('picked up is terminal and re-orderable, never returnable or trackable', () {
      const s = OrderStatus.pickedUpByCustomer;
      expect(s.isTerminal, isTrue);
      expect(s.allowsReorder, isTrue);
      expect(s.allowsReturn, isFalse);
      expect(s.allowsTrack, isFalse);
      expect(s.allowsCancel, isFalse);
    });

    test('ready for customer pickup is live but neither cancellable nor trackable', () {
      const s = OrderStatus.readyForCustomerPickup;
      expect(s.isTerminal, isFalse);
      expect(s.allowsCancel, isFalse);
      expect(s.allowsTrack, isFalse);
    });
  });

  group('OrderStatusHeroCard copy', () {
    Future<void> pumpHero(WidgetTester tester, String raw) async {
      final order = OrderDetailData.fromJson({
        'id': 1,
        'slug': 'order-1',
        'status': raw,
        'items': <dynamic>[],
      });
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: OrderStatusHeroCard(
                order: order,
                status: OrderStatusX.fromString(raw),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('delivery order waiting for the rider is not sent to the store',
        (tester) async {
      await pumpHero(tester, 'ready_for_pickup');
      expect(find.text('PACKED'), findsOneWidget);
      expect(find.text('Packed and ready'), findsOneWidget);
      expect(find.text('Head to the store to collect your order'), findsNothing);
    });

    testWidgets('self-pickup order that is ready tells the customer to collect it',
        (tester) async {
      await pumpHero(tester, 'ready_for_customer_pickup');
      expect(find.text('READY FOR PICKUP'), findsOneWidget);
      expect(find.text('Your order is ready for pickup'), findsOneWidget);
      expect(find.text('Head to the store to collect your order'), findsOneWidget);
      expect(find.text('UNKNOWN'), findsNothing);
    });

    testWidgets('collected self-pickup order reads picked up', (tester) async {
      await pumpHero(tester, 'picked_up_by_customer');
      expect(find.text('PICKED UP'), findsOneWidget);
      expect(find.text('Picked up from the store'), findsOneWidget);
      expect(find.text('UNKNOWN'), findsNothing);
    });
  });
}
