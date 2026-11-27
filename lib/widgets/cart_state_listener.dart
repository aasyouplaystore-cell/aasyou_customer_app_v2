import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_state.dart';
import '../screens/cart_page/bloc/get_user_cart/get_user_cart_bloc.dart';
import '../services/cart_service.dart';
import '../utils/widgets/custom_toast.dart';
import '../utils/widgets/pickup_only_cart_dialog.dart';
import 'package:aasyou/l10n/app_localizations.dart';

class CartStateListener extends StatelessWidget {
  final Widget child;

  const CartStateListener({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<CartBloc, CartState>(
      listener: (context, state) {
        CartService.updateCartFromLocal(context, state);

        // #94: an item was refused because a pickup-only shop cannot share
        // the cart; offer to start a new cart with it.
        if (state is CartLoaded && state.conflict != null) {
          PickupOnlyCartDialog.show(state.conflict!);
        }

        if (state is GetUserCartFailed) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ToastManager.show(
              context: context,
              message: AppLocalizations.of(context)?.failed ?? 'Failed',
              type: ToastType.error,
            );
          });
        }
      },
      child: child,
    );
  }
}