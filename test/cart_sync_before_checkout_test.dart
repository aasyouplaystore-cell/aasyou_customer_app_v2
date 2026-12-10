// Client bug (2 Dec 2026, order #133): "I was ordering from New Test store but the order got another shop's
// product". An Add only writes the phone's cart and reaches the server ~600 ms later (debounced sync); the
// order is placed from the SERVER cart, which held only the other shop's item. The cart page now sends
// unsynced changes first (CartBloc.syncPendingNow) before it loads and before checkout, and shows which
// shop(s) the order goes to.
import 'dart:async';
import 'dart:typed_data';

import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_event.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/model/user_cart_model/cart_addon.dart';
import 'package:aasyou/model/user_cart_model/cart_sync_action.dart';
import 'package:aasyou/model/user_cart_model/user_cart.dart';
import 'package:aasyou/screens/cart_page/bloc/get_user_cart/get_user_cart_bloc.dart';
import 'package:aasyou/screens/cart_page/model/get_cart_model.dart';
import 'package:aasyou/screens/cart_page/widgets/cart_shops_note.dart';
import 'package:aasyou/services/user_cart/user_cart_local.dart';
import 'package:aasyou/services/user_cart/user_cart_remote.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Records the add requests; answers each one when the test releases it (or at once with [instant]).
class _Remote extends CartRemoteRepository {
  _Remote({this.instant = false, this.fail = false});

  final bool instant;
  final bool fail;
  final List<({int quantity, bool replaceQty})> adds = [];
  final List<Completer<void>> pending = [];

  @override
  Future<Map<String, dynamic>> addItemToCart({
    required int productVariantId,
    required int storeId,
    required int quantity,
    required bool replaceQty,
    List<Map<String, int>>? addons,
  }) async {
    adds.add((quantity: quantity, replaceQty: replaceQty));
    if (fail) throw Exception('no internet');
    if (!instant) {
      final c = Completer<void>();
      pending.add(c);
      await c.future;
    }
    return {
      'success': true,
      'data': {
        'items': <dynamic>[
          <String, dynamic>{'id': 777, 'product_variant_id': productVariantId, 'store_id': storeId},
        ],
      },
    };
  }
}

/// Counts the cart reloads the sync asks for.
class _CountingGetUserCartBloc extends Fake implements GetUserCartBloc {
  final List<FetchUserCart> fetches = [];

  @override
  void add(GetUserCartEvent event) {
    if (event is FetchUserCart) fetches.add(event);
  }
}

UserCart _greenPot() => UserCart(
      productId: '1910',
      variantId: '2210',
      variantName: '',
      vendorId: '12',
      name: 'Green Pot',
      image: '',
      price: 349,
      originalPrice: 399,
      quantity: 1,
      minQty: 1,
      maxQty: 10,
      isOutOfStock: false,
      isSynced: false,
      updatedAt: DateTime(2026, 12, 2),
      syncAction: CartSyncAction.add,
    );

void main() {
  late Box<UserCart> box;
  late _CountingGetUserCartBloc getUserCart;

  Future<BuildContext> contextFor(WidgetTester tester) async {
    getUserCart = _CountingGetUserCartBloc();
    await tester.pumpWidget(RepositoryProvider<GetUserCartBloc>.value(
      value: getUserCart,
      child: const SizedBox(),
    ));
    return tester.element(find.byType(SizedBox));
  }

  setUpAll(() {
    if (!Hive.isAdapterRegistered(CartSyncActionAdapter().typeId)) Hive.registerAdapter(CartSyncActionAdapter());
    if (!Hive.isAdapterRegistered(CartAddonAdapter().typeId)) Hive.registerAdapter(CartAddonAdapter());
    if (!Hive.isAdapterRegistered(UserCartAdapter().typeId)) Hive.registerAdapter(UserCartAdapter());
  });

  setUp(() async {
    box = await Hive.openBox<UserCart>('cart_flush_${DateTime.now().microsecondsSinceEpoch}', bytes: Uint8List(0));
  });

  group('CartBloc.syncPendingNow', () {
    testWidgets('sends an item that is only on the phone at once and completes after the server answered',
        (tester) async {
      final context = await contextFor(tester);
      final local = CartLocalRepository(box);
      final remote = _Remote();
      local.addItem(_greenPot());

      await tester.runAsync(() async {
        final bloc = CartBloc(local, remote);
        expect(bloc.hasPendingSync, isTrue);
        var done = false;
        final flush = bloc.syncPendingNow(context: context, isFromCartPage: true, addressId: 5)
          ..then((_) => done = true);
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(remote.adds, hasLength(1), reason: 'no 600 ms debounce wait');
        expect(done, isFalse, reason: 'still waiting for the server');

        remote.pending.single.complete();
        await flush;
        expect(bloc.hasPendingSync, isFalse);
        expect(local.getItemByKey(_greenPot().cartKey)!.serverCartItemId, 777);
        // The cart page reload it asked for carries the page's own parameters.
        expect(getUserCart.fetches.last.addressId, 5);
        await bloc.close();
      });
    });

    testWidgets('an Add followed by checkout within the debounce sends the item once, not twice',
        (tester) async {
      final context = await contextFor(tester);
      final local = CartLocalRepository(box);
      final remote = _Remote(instant: true);

      await tester.runAsync(() async {
        final bloc = CartBloc(local, remote);
        // Logged-out AddToCart would not sync; drive the logged-in path directly: write + debounce.
        local.addItem(_greenPot());
        bloc.add(SyncLocalCart(context: context)); // a sync that was already queued
        await bloc.syncPendingNow(context: context);
        await Future<void>.delayed(const Duration(milliseconds: 700)); // past any debounce
        expect(remote.adds, hasLength(1));
        expect(bloc.hasPendingSync, isFalse);
        await bloc.close();
      });
    });

    testWidgets('completes at once when nothing is pending, and when the add fails it stays pending',
        (tester) async {
      final context = await contextFor(tester);
      final local = CartLocalRepository(box);

      await tester.runAsync(() async {
        final idle = CartBloc(local, _Remote(instant: true));
        await idle.syncPendingNow(context: context).timeout(const Duration(seconds: 2));
        await idle.close();

        local.addItem(_greenPot());
        final remote = _Remote(fail: true);
        final offline = CartBloc(local, remote);
        await offline.syncPendingNow(context: context).timeout(const Duration(seconds: 2));
        expect(remote.adds, hasLength(1));
        expect(offline.pendingSyncItems.map((i) => i.name), ['Green Pot'],
            reason: 'checkout names it and lets the customer decide');
        await offline.close();
      });
    });
  });

  group('shops in the cart', () {
    CartItem item(int id, String? store) => CartItem.fromJson({
          'id': id,
          'product_id': id,
          'product_variant_id': id,
          'store_id': id,
          'quantity': 1,
          if (store != null) 'store': {'id': id, 'name': store, 'slug': 's$id'},
        });

    test('cartShopNames lists each shop once, in cart order, skipping unnamed', () {
      expect(cartShopNames([item(1, 'Air Store'), item(2, 'New Test'), item(3, 'Air Store'), item(4, null), item(5, ' ')]),
          ['Air Store', 'New Test']);
      expect(cartShopNames(const []), isEmpty);
    });

    Widget app(Widget child) => MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        );

    testWidgets('one shop reads "Ordering from SHOP"; more than one says how many', (tester) async {
      await tester.pumpWidget(app(const CartShopsNote(shops: ['Air Store'])));
      expect(find.text('Ordering from AIR STORE'), findsOneWidget);

      await tester.pumpWidget(app(const CartShopsNote(shops: ['Air Store', 'New Test'], boxed: true)));
      expect(find.text('You are ordering from 2 shops'), findsOneWidget);
      expect(find.text('AIR STORE, NEW TEST'), findsOneWidget);

      await tester.pumpWidget(app(const CartShopsNote(shops: [])));
      expect(find.byType(Row), findsNothing);
    });
  });
}
