import 'dart:async';
import 'dart:typed_data';

import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_event.dart';
import 'package:aasyou/model/user_cart_model/cart_addon.dart';
import 'package:aasyou/model/user_cart_model/cart_sync_action.dart';
import 'package:aasyou/model/user_cart_model/user_cart.dart';
import 'package:aasyou/services/user_cart/user_cart_local.dart';
import 'package:aasyou/screens/cart_page/bloc/get_user_cart/get_user_cart_bloc.dart';
import 'package:aasyou/services/user_cart/user_cart_remote.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Records add / update calls; each add waits until the test releases it,
/// like a slow network.
class _SlowRemote extends CartRemoteRepository {
  final List<int> addQuantities = [];
  final List<int> updateQuantities = [];
  final List<Completer<void>> pending = [];

  @override
  Future<Map<String, dynamic>> addItemToCart({
    required int productVariantId,
    required int storeId,
    required int quantity,
    required bool replaceQty,
    List<Map<String, int>>? addons,
  }) async {
    addQuantities.add(quantity);
    final c = Completer<void>();
    pending.add(c);
    await c.future;
    return {
      'success': true,
      'data': {
        'items': <dynamic>[
          <String, dynamic>{'id': 501, 'product_variant_id': productVariantId, 'store_id': storeId},
        ],
      },
    };
  }

  @override
  Future<void> updateItemQuantity({
    required int cartItemId,
    required int quantity,
    List<Map<String, int>>? addons,
  }) async {
    updateQuantities.add(quantity);
  }
}

/// The sync ends by asking GetUserCartBloc to refetch; swallow that here.
class _NoopGetUserCartBloc extends Fake implements GetUserCartBloc {
  @override
  void add(GetUserCartEvent event) {}
}

Future<BuildContext> _context(WidgetTester tester) async {
  await tester.pumpWidget(RepositoryProvider<GetUserCartBloc>.value(
    value: _NoopGetUserCartBloc(),
    child: const SizedBox(),
  ));
  return tester.element(find.byType(SizedBox));
}

UserCart _item() => UserCart(
      productId: '1664',
      variantId: '1780',
      variantName: '',
      vendorId: '6',
      name: 'STEEL POLPAT CHAKLA',
      image: '',
      price: 299,
      originalPrice: 499,
      quantity: 1,
      minQty: 1,
      maxQty: 10,
      isOutOfStock: false,
      isSynced: false,
      updatedAt: DateTime(2026, 11, 28),
      syncAction: CartSyncAction.add,
    );

void main() {
  late Box<UserCart> box;

  setUpAll(() {
    if (!Hive.isAdapterRegistered(CartSyncActionAdapter().typeId)) {
      Hive.registerAdapter(CartSyncActionAdapter());
    }
    if (!Hive.isAdapterRegistered(CartAddonAdapter().typeId)) {
      Hive.registerAdapter(CartAddonAdapter());
    }
    if (!Hive.isAdapterRegistered(UserCartAdapter().typeId)) {
      Hive.registerAdapter(UserCartAdapter());
    }
  });

  setUp(() async {
    box = await Hive.openBox<UserCart>(
      'cart_sync_serial_${DateTime.now().microsecondsSinceEpoch}',
      bytes: Uint8List(0),
    );
  });

  testWidgets('overlapping syncs send a pending add only once', (tester) async {
    final context = await _context(tester);
    final local = CartLocalRepository(box);
    final remote = _SlowRemote();
    local.addItem(_item());

    await tester.runAsync(() async {
      final bloc = CartBloc(local, remote);
      bloc.add(SyncLocalCart(context: context));
      bloc.add(SyncLocalCart(context: context));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(remote.addQuantities, [1], reason: 'second sync must wait for the first');

      remote.pending.first.complete();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await bloc.close();
    });

    expect(remote.addQuantities, [1], reason: 'the add is never re-sent');
    expect(local.getItemByKey(_item().cartKey)!.syncAction, CartSyncAction.none);
  });

  testWidgets('a + tapped while the add is in flight is kept and sent as an update',
      (tester) async {
    final context = await _context(tester);
    final local = CartLocalRepository(box);
    final remote = _SlowRemote();
    local.addItem(_item());

    await tester.runAsync(() async {
      final bloc = CartBloc(local, remote);
      bloc.add(SyncLocalCart(context: context));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      local.updateQuantity(_item().cartKey, 2); // user taps + mid-flight
      bloc.add(SyncLocalCart(context: context));
      remote.pending.first.complete();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await bloc.close();
    });

    expect(remote.addQuantities, [1]);
    expect(remote.updateQuantities, [2]);
    final item = local.getItemByKey(_item().cartKey)!;
    expect(item.quantity, 2);
    expect(item.serverCartItemId, 501);
    expect(item.syncAction, CartSyncAction.none);
  });
}
