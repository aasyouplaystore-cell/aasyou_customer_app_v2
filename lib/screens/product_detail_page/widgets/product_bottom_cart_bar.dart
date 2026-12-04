import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_event.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_state.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/model/user_cart_model/cart_addon.dart';
import 'package:aasyou/model/user_cart_model/cart_sync_action.dart';
import 'package:aasyou/model/user_cart_model/user_cart.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_detail_bloc/product_detail_bloc.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_detail_bloc/product_detail_state.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_detail_page/widgets/price_row_widget.dart';
import 'package:aasyou/screens/product_detail_page/widgets/addon_picker_sheet.dart';
import 'package:aasyou/services/user_cart/cart_validation.dart';
import 'package:aasyou/utils/widgets/custom_button.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/customisations_bottom_sheet.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// The sticky bar at the bottom of the product page: the price of what is selected (add-ons and quantity
/// folded in), and the brand "Add to cart" button that turns into the − qty + stepper once it is in the cart.
class ProductBottomCartBar extends StatelessWidget {
  final Map<String, SwatchValues> selectedVariants;
  final VoidCallback? onAddNewCustomisation;

  const ProductBottomCartBar({
    super.key,
    required this.selectedVariants,
    this.onAddNewCustomisation,
  });

  ProductVariants _getActiveVariant(ProductData product) {
    if (selectedVariants.isEmpty) {
      return product.variants.firstWhere(
        (v) => v.isDefault,
        orElse: () => product.variants.first,
      );
    }

    return product.variants.firstWhere(
      (v) {
        for (var attr in product.attributes) {
          final selected = selectedVariants[attr.name];
          if (selected != null) {
            final variantValue = v.attributes[attr.slug];
            if (variantValue?.toString().toLowerCase().trim() !=
                selected.value.toString().toLowerCase().trim()) {
              return false;
            }
          }
        }
        return true;
      },
      orElse: () => product.variants.firstWhere(
        (v) => v.isDefault,
        orElse: () => product.variants.first,
      ),
    );
  }

  UserCart? _getCartItem(
    CartState state,
    int productId,
    int productVariantId,
    int storeId,
  ) {
    if (state is CartLoaded) {
      try {
        return state.items.firstWhere(
          (item) =>
              int.parse(item.productId) == productId &&
              int.parse(item.variantId) == productVariantId &&
              int.parse(item.vendorId) == storeId,
        );
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;

    return BlocBuilder<ProductDetailBloc, ProductDetailState>(
      builder: (context, state) {
        if (state is! ProductDetailLoaded) {
          return const SizedBox.shrink();
        }

        final product = state.productData[0];

        // Browse-only shared link (viewer outside the delivery zones):
        // replace add-to-cart with a clear notice — ordering isn't possible
        // here, but the product stays fully viewable.
        if (!product.isDeliverable) {
          return _BarFrame(
            child: Row(
              children: [
                Icon(Icons.location_off_outlined, color: ds.error),
                const SizedBox(width: DsSpace.md),
                Expanded(
                  child: Text(
                    l10n.deliveryNotAvailableAtThisLocation,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: ds.textStrong,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final activeVariant = _getActiveVariant(product);

        return _BarFrame(
          child: Row(
            children: [
              // Displayed price folds in the matched cart row's
              Expanded(
                child: BlocBuilder<CartBloc, CartState>(
                  builder: (context, cartState) {
                    final UserCart? priceCartItem = _getCartItem(
                      cartState,
                      product.id,
                      activeVariant.id,
                      activeVariant.storeId,
                    );
                    final double addonsAddPerUnit =
                        priceCartItem?.addonsTotal ?? 0.0;
                    final int qty = priceCartItem?.quantity ?? 1;

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PriceRowWidget(
                          originalPrice:
                              (activeVariant.price.toDouble() +
                                      addonsAddPerUnit) *
                                  qty,
                          salePrice:
                              (activeVariant.specialPrice.toDouble() +
                                      addonsAddPerUnit) *
                                  qty,
                        ),
                        // The price shown is tax-inclusive whenever the product
                        // carries a tax class — the server grosses exclusive rows
                        // up — so say so in both cases. Gating on the flag alone
                        // hid the label exactly where GST had been added (1050 ->
                        // 1239 with no explanation).
                        if (product.isInclusiveTax || product.gstRate > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              l10n.inclusiveOfAllTax,
                              style: DsText.caption(ds),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: DsSpace.md),
              if (activeVariant.stock > 0)
                BlocBuilder<CartBloc, CartState>(
                  builder: (context, cartState) {
                    final cartItem = _getCartItem(
                      cartState,
                      product.id,
                      activeVariant.id,
                      activeVariant.storeId,
                    );
                    final isInCart = cartItem != null;
                    final bool hasCustomisations =
                        activeVariant.addonGroups.isNotEmpty;

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder:
                              (Widget child, Animation<double> animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: ScaleTransition(
                                scale: Tween<double>(begin: 0.9, end: 1.0)
                                    .animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: isInCart
                              ? _CartStepper(
                                  key: const ValueKey('stepper_inner'),
                                  cartItem: cartItem,
                                  product: product,
                                  activeVariant: activeVariant,
                                  hasCustomisations: hasCustomisations,
                                  onAddNewCustomisation: onAddNewCustomisation,
                                )
                              : _AddButton(
                                  key: const ValueKey('add_button_inner'),
                                  product: product,
                                  selectedVariants: selectedVariants,
                                  cartItem: cartItem,
                                  onOpenAddonPicker: (selectedVariant) {
                                    showAddonPickerSheet(
                                      context: context,
                                      product: product,
                                      selectedVariant: selectedVariant,
                                    );
                                  },
                                ),
                        ),
                        if (hasCustomisations)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              l10n.customisable,
                              style: DsText.caption(ds),
                            ),
                          ),
                      ],
                    );
                  },
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: DsSpace.lg, vertical: DsSpace.md),
                  decoration: BoxDecoration(
                    color: ds.errorSoft,
                    borderRadius: DsRadius.pillAll,
                  ),
                  child: Text(
                    l10n.outOfStock,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ds.error,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// White bar with a hairline above it, kept clear of the system gesture area.
class _BarFrame extends StatelessWidget {
  final Widget child;
  const _BarFrame({required this.child});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      decoration: BoxDecoration(
        color: ds.surface,
        border: Border(top: BorderSide(color: ds.divider)),
        boxShadow: DsShadow.floating(ds),
      ),
      padding: const EdgeInsets.symmetric(
          horizontal: DsSpace.lg, vertical: DsSpace.sm),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          // Tablets: price + button centred at the form width instead of at the far edges.
          child: context.isTablet ? DsContent(maxWidth: DsSize.maxFormWidth, child: child) : child,
        ),
      ),
    );
  }
}

/// The − qty + stepper of the cart row; the handlers are the same ones the old stepper called.
class _CartStepper extends StatelessWidget {
  final UserCart cartItem;
  final ProductData product;
  final ProductVariants activeVariant;
  final bool hasCustomisations;
  final VoidCallback? onAddNewCustomisation;

  const _CartStepper({
    super.key,
    required this.cartItem,
    required this.product,
    required this.activeVariant,
    this.hasCustomisations = false,
    this.onAddNewCustomisation,
  });

  void _openCustomisationsSheet(BuildContext context) {
    showCustomisationsBottomSheet(
      context: context,
      productId: product.id,
      storeId: activeVariant.storeId,
      productName: product.title,
      productSlug: product.slug,
      productImage: product.mainImage,
      quantityStepSize: product.quantityStepSize,
      minQty: product.minimumOrderQuantity,
      totalAllowedQuantity: product.totalAllowedQuantity,
      isStoreOpen: product.storeStatus?.isOpen ?? true,
      onAddNewCustomisation: onAddNewCustomisation ?? () {},
    );
  }

  Future<void> _decrement(BuildContext context) async {
    await HapticFeedback.lightImpact();
    if (hasCustomisations) {
      if (context.mounted) _openCustomisationsSheet(context);
      return;
    }
    if (cartItem.quantity > product.quantityStepSize) {
      if (context.mounted) {
        context.read<CartBloc>().add(
              UpdateCartQty(
                cartKey: cartItem.cartKey,
                quantity: cartItem.quantity - product.quantityStepSize,
                cartItemId: cartItem.serverCartItemId,
                context: context,
              ),
            );
      }
    } else {
      if (context.mounted) {
        context.read<CartBloc>().add(
              RemoveFromCart(
                cartKey: cartItem.cartKey,
                context: context,
              ),
            );
      }
    }
  }

  Future<void> _increment(BuildContext context) async {
    await HapticFeedback.lightImpact();
    // Customisable products: route through the sheet so the user
    if (hasCustomisations) {
      if (context.mounted) _openCustomisationsSheet(context);
      return;
    }
    if (context.mounted) {
      final error = CartValidation.validateProductAddToCart(
        context: context,
        requestedQuantity: cartItem.quantity + product.quantityStepSize,
        minQty: product.minimumOrderQuantity,
        maxQty: product.totalAllowedQuantity,
        stock: activeVariant.stock,
        isStoreOpen: product.storeStatus!.isOpen,
      );

      if (error != null) {
        ToastManager.show(
          context: context,
          message: error,
          type: ToastType.error,
        );
        return;
      } else {
        context.read<CartBloc>().add(
              UpdateCartQty(
                cartKey: cartItem.cartKey,
                quantity: cartItem.quantity + product.quantityStepSize,
                cartItemId: cartItem.serverCartItemId,
                context: context,
              ),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DsCartStepper(
      quantity: cartItem.quantity,
      productName: product.title,
      onAdd: null,
      onIncrement: () => _increment(context),
      onDecrement: () => _decrement(context),
    );
  }
}

class _AddButton extends StatelessWidget {
  final ProductData product;
  final Map<String, SwatchValues> selectedVariants;
  final UserCart? cartItem;

  final void Function(ProductVariants variant)? onOpenAddonPicker;

  const _AddButton({
    super.key,
    required this.product,
    required this.selectedVariants,
    required this.cartItem,
    this.onOpenAddonPicker,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 160,
      child: CustomButton(
        onPressed: () {
          final isStoreOpen = product.storeStatus?.isOpen ?? true;

          // Resolve selected variant using all selected attributes
          ProductVariants? selectedVariant;

          if (product.attributes.isNotEmpty) {
            if (selectedVariants.isEmpty) {
              ToastManager.show(
                context: context,
                message: l10n.pleaseSelectVariant,
                type: ToastType.error,
              );
              return;
            }

            selectedVariant = product.variants.firstWhere(
              (v) {
                for (var attr in product.attributes) {
                  final selected = selectedVariants[attr.name];
                  if (selected != null) {
                    final variantValue = v.attributes[attr.slug];
                    if (variantValue?.toString().toLowerCase().trim() !=
                        selected.value.toString().toLowerCase().trim()) {
                      return false;
                    }
                  }
                }
                return true;
              },
              orElse: () =>
                  product.variants.firstWhere((v) => v.isDefault),
            );
          } else {
            selectedVariant =
                product.variants.firstWhere((v) => v.isDefault);
          }

          if (selectedVariant.addonGroups.isNotEmpty) {
            onOpenAddonPicker?.call(selectedVariant);
            return;
          }

          // No-addon path — direct add.
          final cartBloc = context.read<CartBloc>();

          final requestedQty = cartItem != null
              ? cartItem!.quantity + product.quantityStepSize
              : product.quantityStepSize;

          final productError = CartValidation.validateProductAddToCart(
            context: context,
            requestedQuantity: requestedQty,
            minQty: product.minimumOrderQuantity,
            maxQty: product.totalAllowedQuantity,
            stock: selectedVariant.stock,
            isStoreOpen: isStoreOpen,
          );

          if (productError != null) {
            ToastManager.show(
              context: context,
              message: productError,
              type: ToastType.error,
            );
            return;
          }

          final item = UserCart(
            productId: product.id.toString(),
            variantId: selectedVariant.id.toString(),
            variantName: selectedVariant.title,
            vendorId: selectedVariant.storeId.toString(),
            name: product.title,
            image: product.mainImage,
            price: selectedVariant.specialPrice.toDouble(),
            originalPrice: selectedVariant.price.toDouble(),
            quantity: product.quantityStepSize,
            serverCartItemId: null,
            syncAction: CartSyncAction.add,
            updatedAt: DateTime.now(),
            minQty: product.minimumOrderQuantity,
            maxQty: product.totalAllowedQuantity,
            isOutOfStock: selectedVariant.stock <= 0,
            isSynced: false,
            addons: const <CartAddon>[],
          );

          cartBloc.add(AddToCart(item: item, context: context));
        },
        child: Text(
          l10n.pdpAddToCart,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
