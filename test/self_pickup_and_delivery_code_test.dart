import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/cart_page/model/get_cart_model.dart' as cart;
import 'package:aasyou/screens/my_orders/model/order_detail_model.dart';
import 'package:aasyou/screens/my_orders/model/order_status.dart';
import 'package:aasyou/screens/my_orders/view/order_detail_page.dart';
import 'package:aasyou/screens/my_orders/widgets/delivery_otp_card.dart';

/// #18 self pickup (cart offers it only for one store that allows it) and #6
/// delivery code (order page shows the code the rider must be given).
void main() {
  cart.CartItem item(int storeId, {bool pickup = true}) => cart.CartItem(
        store: cart.Store.fromJson({
          'id': storeId,
          'name': 'Store $storeId',
          'allow_self_pickup': pickup,
          'address': 'Shop 4, MI Road',
          'city': 'Jaipur',
          'latitude': '26.91',
          'longitude': 75.78,
        }),
      );

  group('cartAllowsSelfPickup', () {
    test('one store that allows pickup', () {
      expect(cart.cartAllowsSelfPickup([item(7), item(7)]), isTrue);
    });

    test('a store that does not allow it, two stores, or an empty cart', () {
      expect(cart.cartAllowsSelfPickup([item(7, pickup: false)]), isFalse);
      expect(cart.cartAllowsSelfPickup([item(7), item(8)]), isFalse);
      expect(cart.cartAllowsSelfPickup(const []), isFalse);
    });

    test('older servers without the flag never offer pickup', () {
      final legacy = cart.CartItem(store: cart.Store.fromJson({'id': 7, 'name': 'Old'}));
      expect(legacy.store!.allowSelfPickup, isFalse);
      expect(cart.cartAllowsSelfPickup([legacy]), isFalse);
      expect(legacy.store!.pickupAddress, isNull);
    });
  });

  test('store parses the pickup address and position', () {
    final store = item(7).store!;
    expect(store.pickupAddress, 'Shop 4, MI Road, Jaipur');
    expect(store.latitude, 26.91);
    expect(store.longitude, 75.78);
  });

  group('DeliveryOtpCard.codeToShow', () {
    test('shows the code while riders are asked for it', () {
      expect(
        DeliveryOtpCard.codeToShow({'delivery_otp': '246810', 'required': true, 'delivered': false}),
        '246810',
      );
    });

    test('hidden when not required, delivered, or no code', () {
      expect(DeliveryOtpCard.codeToShow({'delivery_otp': '246810', 'required': false}), isNull);
      expect(DeliveryOtpCard.codeToShow({'delivery_otp': null, 'required': true, 'delivered': true}), isNull);
      expect(DeliveryOtpCard.codeToShow({'delivery_otp': '', 'required': true}), isNull);
      expect(DeliveryOtpCard.codeToShow(const {}), isNull);
    });
  });

  group('showsDeliveryCode', () {
    OrderDetailData order(String status, {String? mode}) => OrderDetailData.fromJson({
          'id': 1,
          'slug': 'order-1',
          'status': status,
          if (mode != null) 'delivery_mode': mode,
          'items': <dynamic>[],
        });

    bool shows(String status, {String? mode}) =>
        showsDeliveryCode(order(status, mode: mode), OrderStatusX.fromString(status));

    test('delivery orders on their way', () {
      expect(shows('out_for_delivery'), isTrue);
      expect(shows('assigned', mode: 'delivery'), isTrue);
      expect(shows('collected'), isTrue);
      expect(shows('ready_for_pickup'), isTrue);
    });

    test('not before packing, not when done, never for self pickup', () {
      expect(shows('pending'), isFalse);
      expect(shows('delivered'), isFalse);
      expect(shows('cancelled'), isFalse);
      expect(shows('ready_for_customer_pickup', mode: 'self_pickup'), isFalse);
      expect(shows('out_for_delivery', mode: 'self_pickup'), isFalse);
    });
  });

  group('DeliveryOtpCard widget', () {
    Future<void> pumpCard(WidgetTester tester, Map<String, dynamic> payload) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: DeliveryOtpCard(orderSlug: 'order-1', loader: (_) async => payload),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('shows the code and the hint', (tester) async {
      await pumpCard(tester, {'delivery_otp': '246810', 'required': true, 'delivered': false});
      expect(find.text('246810'), findsOneWidget);
      expect(find.text('Delivery code'), findsOneWidget);
      expect(find.text('Tell this code to the delivery partner at your door'), findsOneWidget);
    });

    testWidgets('renders nothing while the setting is off', (tester) async {
      await pumpCard(tester, {'delivery_otp': '246810', 'required': false, 'delivered': false});
      expect(find.text('246810'), findsNothing);
      expect(find.text('Delivery code'), findsNothing);
    });
  });
}
