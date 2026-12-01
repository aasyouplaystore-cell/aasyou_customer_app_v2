import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../../config/helper.dart';
import '../../l10n/app_localizations.dart';
import '../../services/user_cart/cart_validation.dart';
import 'custom_toast.dart';

class QuantityStepperInner extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final int currentLocalQty;
  final int stepSize;
  final int minQty;
  final int totalAllowedQuantity;
  final int stock;
  final bool isStoreOpen;
  final Color? color;

  const QuantityStepperInner({
    required Key key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.currentLocalQty,
    required this.stepSize,
    required this.minQty,
    required this.totalAllowedQuantity,
    required this.stock,
    required this.isStoreOpen,
    this.color
  }) : super(key: key);

  // customer-app-06: transparent hit area around the 16dp icon. Centred in
  // the same slot, so with spaceEvenly the icon positions do not move.
  static const Size _hitArea = Size(32, 40);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Semantics(
          container: true,
          button: true,
          label: l10n?.a11yDecreaseQuantity,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDecrement,
            child: SizedBox.fromSize(
              size: _hitArea,
              child: Center(
                child: Icon(
                  TablerIcons.minus,
                  size: 16.r,
                  color: color ?? Colors.white,
                ),
              ),
            ),
          ),
        ),
        Semantics(
          liveRegion: true,
          label: l10n?.qtyShort(quantity),
          excludeSemantics: l10n != null,
          child: Text(
            quantity.toString(),
            style: TextStyle(
              fontSize: isTablet(context) ? 18 : 12.sp,
              fontWeight: FontWeight.bold,
              color: color ?? Colors.white,
            ),
          ),
        ),
        Semantics(
          container: true,
          button: true,
          label: l10n?.a11yIncreaseQuantity,
          child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            final error = CartValidation.validateProductAddToCart(
              context: context,
              requestedQuantity: currentLocalQty + stepSize,
              minQty: minQty,
              maxQty: totalAllowedQuantity,
              stock: stock,
              isStoreOpen: isStoreOpen,
            );
            if (error != null) {
              ToastManager.show(
                  context: context, message: error, type: ToastType.error);
              return;
            } else {
              onIncrement();
            }
          },
          child: SizedBox.fromSize(
            size: _hitArea,
            child: Center(
              child: Icon(
                TablerIcons.plus,
                size: 16.r,
                color: color ?? Colors.white,
              ),
            ),
          ),
        ),
        ),
      ],
    );
  }
}