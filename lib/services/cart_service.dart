//





import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/cart_state_bloc/cart_state_bloc.dart';
import '../bloc/user_cart_bloc/user_cart_state.dart';
import '../config/app_locales.dart';

class CartService {

  /// 🔹 Sync CartStateBloc from LOCAL Hive cart
  static void updateCartFromLocal(
      BuildContext context,
      CartState cartState,
      ) {
    final cartStateBloc = context.read<CartStateBloc>();

    if (cartState is CartLoaded) {
      final items = cartState.items;

      final totalQuantity = items.fold<int>(
        0,
            (sum, item) => sum + item.quantity,
      );

      final itemCount = items.length;


      cartStateBloc.add(
        UpdateCartVisibility(showViewCart: itemCount > 0),
      );

      cartStateBloc.add(
        UpdateCartItemCount(itemCount: itemCount),
      );

      if (totalQuantity > 0) {
        cartStateBloc.add(
          UpdateCartItemText(
            itemText:
            AppLocales.current.cmnCartItemCount(totalQuantity),
          ),
        );
      } else {
        cartStateBloc.add(
          UpdateCartItemText(itemText: null),
        );
      }
    }
  }

  /// 🎯 Trigger animation ONLY on first add
  static void triggerCartAnimationOnFirstAdd(
      BuildContext context,
      CartState current,
      ) {
    if ( current is CartLoaded) {
      if (current.items.isNotEmpty) {
        _showCart(context);
      }
    }
  }

  static void _showCart(BuildContext context) {
    final cartStateBloc = context.read<CartStateBloc>();
    cartStateBloc.add(UpdateCartVisibility(showViewCart: true));
  }
}
