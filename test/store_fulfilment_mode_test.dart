import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/model/store_fulfilment.dart';
import 'package:aasyou/screens/cart_page/bloc/cart_ui_bloc/cart_ui_state.dart';
import 'package:aasyou/screens/cart_page/model/cart_fulfilment_options.dart';
import 'package:aasyou/screens/cart_page/model/get_cart_model.dart' as cart;
import 'package:aasyou/screens/cart_page/widgets/fulfillment_toggle_widget.dart';
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:aasyou/services/user_cart/cart_conflict.dart';

/// #94: a shop is delivery only, pickup only, or both; the cart offers only
/// what every shop in it allows, and a pickup-only shop never shares the cart.
void main() {
  Map<String, dynamic> storeJson(int id, String mode) => {
        'id': id,
        'name': 'Store $id',
        'allow_self_pickup': mode != 'delivery',
        'allow_home_delivery': mode != 'pickup',
        'fulfilment_mode': mode,
      };

  cart.CartItem item(int storeId, String mode) =>
      cart.CartItem(store: cart.Store.fromJson(storeJson(storeId, mode)));

  group('store parsing', () {
    test('reads the three modes', () {
      final delivery = cart.Store.fromJson(storeJson(1, 'delivery'));
      expect(delivery.allowHomeDelivery, isTrue);
      expect(delivery.allowSelfPickup, isFalse);
      expect(delivery.fulfilmentMode, 'delivery');
      expect(delivery.isPickupOnly, isFalse);

      final pickup = cart.Store.fromJson(storeJson(2, 'pickup'));
      expect(pickup.allowHomeDelivery, isFalse);
      expect(pickup.allowSelfPickup, isTrue);
      expect(pickup.fulfilmentMode, 'pickup');
      expect(pickup.isPickupOnly, isTrue);

      final both = cart.Store.fromJson(storeJson(3, 'both'));
      expect(both.allowHomeDelivery, isTrue);
      expect(both.allowSelfPickup, isTrue);
      expect(both.fulfilmentMode, 'both');
    });

    test('no delivery flag (older server) means the shop delivers', () {
      final legacy = cart.Store.fromJson({'id': 7, 'name': 'Old'});
      expect(legacy.allowHomeDelivery, isTrue);
      expect(legacy.isPickupOnly, isFalse);
      expect(legacy.fulfilmentMode, 'delivery');

      final pickupFlagOnly =
          cart.Store.fromJson({'id': 7, 'allow_self_pickup': true});
      expect(pickupFlagOnly.allowHomeDelivery, isTrue);
      expect(pickupFlagOnly.fulfilmentMode, 'both');
    });

    test('flags as 0/1 and the mode alone are understood', () {
      final f = StoreFulfilment.fromJson(
          {'allow_self_pickup': 1, 'allow_home_delivery': '0'});
      expect(f.isPickupOnly, isTrue);
      expect(f.mode, 'pickup');

      final modeOnly = StoreFulfilment.fromJson({'fulfilment_mode': 'pickup'});
      expect(modeOnly.allowHomeDelivery, isFalse);
      expect(modeOnly.allowSelfPickup, isTrue);
    });

    test('store page model carries the same fields', () {
      final store = StoreData.fromJson(storeJson(4, 'pickup'));
      expect(store.isPickupOnly, isTrue);
      expect(store.fulfilmentMode, 'pickup');
      expect(store.copyWith(isFollowed: true).isPickupOnly, isTrue);
      expect(StoreData.fromJson({'id': 5}).isPickupOnly, isFalse);
    });
  });

  group('CartFulfilmentOptions', () {
    test('delivery-only shop: delivery only', () {
      final o = CartFulfilmentOptions.forItems([item(1, 'delivery')]);
      expect(o.delivery, isTrue);
      expect(o.selfPickup, isFalse);
      expect(o.resolve(FulfillmentMode.delivery), FulfillmentMode.delivery);
      expect(o.resolve(FulfillmentMode.selfPickup), FulfillmentMode.delivery);
    });

    test('pickup-only shop: self pickup is the only choice', () {
      final o = CartFulfilmentOptions.forItems([item(2, 'pickup'), item(2, 'pickup')]);
      expect(o.delivery, isFalse);
      expect(o.selfPickup, isTrue);
      expect(o.pickupOnly, isTrue);
      // Never ordered as delivery, whatever was chosen before.
      expect(o.resolve(FulfillmentMode.delivery), FulfillmentMode.selfPickup);
      expect(o.resolve(FulfillmentMode.delivery)!.apiValue, 'self_pickup');
    });

    test('shop with both: the customer chooses', () {
      final o = CartFulfilmentOptions.forItems([item(3, 'both')]);
      expect(o.both, isTrue);
      expect(o.pickupOnly, isFalse);
      expect(o.resolve(FulfillmentMode.delivery), FulfillmentMode.delivery);
      expect(o.resolve(FulfillmentMode.selfPickup), FulfillmentMode.selfPickup);
    });

    test('two delivering shops: delivery only (pickup needs one shop)', () {
      final o = CartFulfilmentOptions.forItems([item(1, 'delivery'), item(3, 'both')]);
      expect(o.delivery, isTrue);
      expect(o.selfPickup, isFalse);
      expect(o.resolve(FulfillmentMode.selfPickup), FulfillmentMode.delivery);
    });

    test('pickup-only shop mixed with another shop: neither, with the shop named', () {
      final o = CartFulfilmentOptions.forItems([item(1, 'delivery'), item(2, 'pickup')]);
      expect(o.none, isTrue);
      expect(o.pickupOnlyStoreName, 'Store 2');
      expect(o.resolve(FulfillmentMode.delivery), isNull);
      expect(o.resolve(FulfillmentMode.selfPickup), isNull);
    });

    test('older server (no flags): delivery, no pickup', () {
      final legacy = cart.CartItem(store: cart.Store.fromJson({'id': 9}));
      final o = CartFulfilmentOptions.forItems([legacy]);
      expect(o.delivery, isTrue);
      expect(o.selfPickup, isFalse);
    });

    test('empty cart offers nothing and needs no explanation', () {
      final o = CartFulfilmentOptions.forItems(const []);
      expect(o.delivery, isFalse);
      expect(o.selfPickup, isFalse);
      expect(o.none, isFalse);
      expect(o.resolve(FulfillmentMode.delivery), isNull);
    });
  });

  group('pickup-only cart refusal', () {
    test('add-to-cart error code', () {
      expect(
        isPickupOnlyCartRefusal({'error_code': 'cart_pickup_only_single_store', 'store_id': 4}),
        isTrue,
      );
      expect(isPickupOnlyCartRefusal({'error_code': 'something_else'}), isFalse);
      expect(isPickupOnlyCartRefusal(const []), isFalse);
      expect(isPickupOnlyCartRefusal(null), isFalse);
    });

    test('cart sync reports the reason of the refused item', () {
      final response = {
        'success': true,
        'data': {
          'failed_items': [
            {'reason': 'Out of stock', 'details': null},
            {
              'reason': 'Shop only offers self pickup',
              'details': {'error_code': 'cart_pickup_only_single_store', 'store_id': 4},
            },
          ],
        },
      };
      expect(pickupOnlySyncRefusal(response), 'Shop only offers self pickup');
      expect(
        pickupOnlySyncRefusal({
          'success': true,
          'data': {'failed_items': <dynamic>[]},
        }),
        isNull,
      );
      expect(pickupOnlySyncRefusal({'success': false, 'data': <dynamic>[]}), isNull);
    });

    test('every conflict is a new state', () {
      final a = PickupOnlyCartConflict(items: const [], message: 'x');
      final b = PickupOnlyCartConflict(items: const [], message: 'x');
      expect(a == b, isFalse);
    });
  });

  group('FulfillmentToggleWidget', () {
    Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(body: child),
            ),
          ),
        );

    testWidgets('pickup-only shop: no Delivery tile, the note is shown', (tester) async {
      await pump(
        tester,
        FulfillmentToggleWidget(
          selectedMode: FulfillmentMode.selfPickup,
          isDeliveryAvailable: false,
          note: 'This shop only offers self pickup',
          onModeChanged: (_) {},
        ),
      );
      expect(find.text('Delivery'), findsNothing);
      expect(find.text('Self Pickup'), findsOneWidget);
      expect(find.text('This shop only offers self pickup'), findsOneWidget);
    });

    testWidgets('shop with both: both tiles', (tester) async {
      await pump(
        tester,
        FulfillmentToggleWidget(
          selectedMode: FulfillmentMode.delivery,
          onModeChanged: (_) {},
        ),
      );
      expect(find.text('Delivery'), findsOneWidget);
      expect(find.text('Self Pickup'), findsOneWidget);
    });
  });
}
