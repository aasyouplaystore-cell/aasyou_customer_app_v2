import 'package:animations/animations.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart'
    show Badge, ProductData;
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/screens/product_detail_page/view/product_detail_page.dart';
import 'package:aasyou/services/auth_guard.dart';
import 'package:aasyou/utils/widgets/animated_button.dart';
import 'package:aasyou/utils/widgets/price_utils.dart';
import 'package:aasyou/utils/widgets/custom_delivery_time_widget.dart' show isValidDeliveryTime;
import 'package:aasyou/utils/widgets/product_indicator.dart';
import 'package:aasyou/utils/widgets/hero_tags.dart';
import 'package:aasyou/utils/widgets/sponsored_badge.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../bloc/user_cart_bloc/user_cart_bloc.dart';
import '../../bloc/user_cart_bloc/user_cart_event.dart';
import '../../bloc/user_cart_bloc/user_cart_state.dart';
import '../../config/global.dart';
import '../../config/helper.dart';
import '../../l10n/app_localizations.dart';
import '../../model/user_cart_model/user_cart.dart';
import '../../screens/wishlist_page/widgets/wishlist_bottom_sheet.dart';
import '../../screens/wishlist_page/bloc/get_user_wishlist_bloc/get_user_wishlist_bloc.dart';
import '../../screens/wishlist_page/bloc/get_user_wishlist_bloc/get_user_wishlist_state.dart';
import 'package:flutter/services.dart';
import '../../services/user_cart/cart_validation.dart';
import 'custom_toast.dart';
import 'customisations_bottom_sheet.dart';

enum ProductCardVariant { vertical, horizontal, storeGrid }

class CustomProductCard extends StatelessWidget {
  final int productId;
  final String productImage;
  final String productName;
  final String productSlug;
  final String productPrice;
  final List<String> productTags;
  final String specialPrice;
  final String estimatedDeliveryTime;
  final String? assetImage;
  final double ratings;
  final int ratingCount;
  final VoidCallback onAddToCart;
  final bool isStoreOpen;
  final bool isWishListed;
  final int productVariantId;
  final int storeId;
  final int wishlistItemId;
  final int totalStocks;
  final String imageFit;
  final bool showWishlist;
  final int? variantCount;
  final VoidCallback? onVariantSelectorRequested;
  final int quantityStepSize;
  final int minQty;
  final int totalAllowedQuantity;
  final String? indicator;
  final bool isRecommended;
  final bool isSponsored;
  final VoidCallback? onCardTap;
  final Badge? badge;
  final ProductCardVariant variant;

  const CustomProductCard({
    super.key,
    required this.productId,
    required this.productImage,
    required this.productName,
    required this.productSlug,
    required this.productPrice,
    required this.productTags,
    this.assetImage,
    required this.specialPrice,
    required this.estimatedDeliveryTime,
    required this.ratings,
    required this.ratingCount,
    required this.onAddToCart,
    required this.isStoreOpen,
    required this.isWishListed,
    required this.productVariantId,
    required this.storeId,
    required this.wishlistItemId,
    required this.totalStocks,
    required this.imageFit,
    this.showWishlist = true,
    this.variantCount,
    this.onVariantSelectorRequested,
    required this.quantityStepSize,
    required this.minQty,
    required this.totalAllowedQuantity,
    this.indicator,
    this.isRecommended = false,
    this.isSponsored = false,
    this.onCardTap,
    this.badge,
    this.variant = ProductCardVariant.vertical,
  });

  BoxFit get _boxFit {
    switch (imageFit.toLowerCase()) {
      case 'cover':
        return BoxFit.cover;
      case 'contain':
      default:
        return BoxFit.contain;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDim = totalStocks <= 0 || !isStoreOpen;
    final discountPct = PriceUtils.calculateDiscountPercentage(
      double.tryParse(productPrice) ?? 0,
      double.tryParse(specialPrice) ?? 0,
    );
    final horizontal = variant == ProductCardVariant.horizontal;

    // Customer redesign (docs/CUSTOMER-APP-REDESIGN-2026-12.md): every variant draws with the ds kit
    // (DsProductCard for vertical / storeGrid, DsProductTile for horizontal). Cart, wishlist and navigation
    // handlers are unchanged.
    return OpenContainer(
      clipBehavior: Clip.antiAlias,
      transitionDuration: const Duration(milliseconds: 500),
      transitionType: ContainerTransitionType.fade,
      closedElevation: 0,
      openElevation: 0,
      closedShape: const RoundedRectangleBorder(borderRadius: DsRadius.cardAll),
      openShape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      closedColor: Colors.transparent,
      openColor: Theme.of(context).colorScheme.surface,
      tappable: false,
      useRootNavigator: true,
      closedBuilder: (context, openContainer) {
        void open() {
          onCardTap?.call();
          openContainer();
        }

        return horizontal
            ? _dsTile(context, open: open, isDim: isDim, discountPct: discountPct)
            : _dsCard(context, open: open, isDim: isDim, discountPct: discountPct);
      },
      openBuilder: (context, closeContainer) {
        return ProductDetailPage(
          productSlug: productSlug,
          initialData: ProductInitialData(
            title: productName,
            mainImage: productImage,
          ),
          closeContainer: closeContainer,
        );
      },
    );
  }

  Widget _dsCard(
    BuildContext context, {
    required VoidCallback open,
    required bool isDim,
    required int discountPct,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return DsProductCard(
      // #176: a closed shop's photos stay in full colour; only out-of-stock fades.
      image: _picture(context, totalStocks <= 0),
      title: productName,
      percentOff: discountPct,
      eta: isValidDeliveryTime(estimatedDeliveryTime) ? l10n.cmnMinutesValue(estimatedDeliveryTime) : null,
      rating: ratings > 0 && ratingCount > 0 ? ratings : null,
      ratingCount: '$ratingCount',
      showUnrated: variant == ProductCardVariant.storeGrid,
      badge: _badgeRow(context, isDim),
      outOfStock: isDim,
      fadePicture: totalStocks <= 0,
      unavailableLabel: isStoreOpen ? null : l10n.storeClosed,
      price: _price(discountPct, showPercent: false),
      topEnd: !isDim && showWishlist ? _wishlistButton(context) : null,
      action: isDim ? null : _cartButton(context),
      onTap: open,
    );
  }

  Widget _dsTile(
    BuildContext context, {
    required VoidCallback open,
    required bool isDim,
    required int discountPct,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return DsProductTile(
      // #176: a closed shop's photos stay in full colour; only out-of-stock fades.
      image: _picture(context, totalStocks <= 0),
      title: productName,
      percentOff: discountPct,
      eta: isValidDeliveryTime(estimatedDeliveryTime) ? l10n.cmnMinutesValue(estimatedDeliveryTime) : null,
      rating: ratings > 0 && ratingCount > 0 ? ratings : null,
      ratingCount: '$ratingCount',
      badge: _badgeRow(context, isDim),
      outOfStock: isDim,
      fadePicture: totalStocks <= 0,
      price: _price(discountPct, showPercent: true),
      action: isDim ? null : _cartButton(context),
      onTap: open,
    );
  }

  Widget _price(int discountPct, {required bool showPercent}) {
    final double regular = double.tryParse(productPrice) ?? 0.0;
    final double special = double.tryParse(specialPrice) ?? 0.0;
    final bool hasDiscount = special > 0 && special < regular;
    return DsPriceBlock(
      price: PriceUtils.formatPrice(hasDiscount ? special : regular),
      mrp: hasDiscount ? PriceUtils.formatPrice(regular) : null,
      percentOff: hasDiscount ? discountPct : 0,
      showPercent: showPercent,
    );
  }

  /// Product picture (Hero for the open transition), greyed out when unavailable.
  Widget _picture(BuildContext context, bool isDim) {
    // Grid cards: every photo fills the same box (client, #167: "product photo chhoti badi aa rhi hai"), whatever
    // the product's own fit setting; list tiles keep the product's setting.
    // Grid cards show the whole photo (client 11 Dec: "bahar image cut rhi hai, open karne par sahi"): contain
    // on the white tile, no padding, so every box stays the same size (#167) and nothing is cropped.
    final fit = variant == ProductCardVariant.horizontal ? _boxFit : BoxFit.contain;
    final pad = variant == ProductCardVariant.horizontal && fit == BoxFit.contain
        ? const EdgeInsets.all(DsSpace.sm)
        : EdgeInsets.zero;
    if (productImage.isEmpty) {
      return DsNetImage(
        path: assetImage ?? '',
        fallbackText: productName,
        padding: pad,
        background: context.ds.isDark ? null : Colors.white,
      );
    }
    return Hero(
      tag: productHeroTag(productSlug),
      child: ColorFiltered(
        colorFilter: isDim
            ? const ColorFilter.matrix([
                0.2126, 0.7152, 0.0722, 0, 0,
                0.2126, 0.7152, 0.0722, 0, 0,
                0.2126, 0.7152, 0.0722, 0, 0,
                0,      0,      0,      1, 0,
              ])
            : const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
        child: DsNetImage(
          path: productImage,
          fallbackText: productName,
          fit: fit,
          padding: pad,
          memCacheWidth: 400,
          // Catalogue photos have white backgrounds: a white tile hides their edges (no grey band at the sides).
          background: context.ds.isDark ? null : Colors.white,
        ),
      ),
    );
  }

  /// Veg mark, "Ad" chip and the server badge, above the name.
  Widget? _badgeRow(BuildContext context, bool isDim) {
    final children = <Widget>[
      if (indicator != null && (indicator == 'veg' || indicator == 'non_veg')) productIndicator(indicator!),
      if (!isDim && isSponsored) const SponsoredBadge(style: SponsoredBadgeStyle.chip),
      if (!isDim && badge?.label?.isNotEmpty == true) _apiBadgeWidget(context),
    ];
    if (children.isEmpty) return null;
    return Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: children);
  }

  // ── Badge / wishlist / cart helpers ────────────────────────────────────────

  Widget _apiBadgeWidget(BuildContext context) {
    final bgColor = _hexToColor(badge!.bgColor) ?? AppTheme.discountCardColor;
    final textColor = _hexToColor(badge!.textColor) ?? Colors.white;
    final borderColor = _hexToColor(badge!.borderColor);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 110),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
          border: borderColor != null ? Border.all(color: borderColor, width: 1) : null,
        ),
        child: Text(
          capitalizeFirstLetter(badge!.label!),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isTablet(context) ? 12 : 10.5,
            color: textColor,
            fontFamily: AppTheme.fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _wishlistButton(BuildContext context) {
    return BlocBuilder<UserWishlistBloc, UserWishlistState>(
      builder: (context, wishlistState) {
        final bloc = context.read<UserWishlistBloc>();
        final isWishListedFromBloc =
            bloc.isProductWishlisted(productId, productVariantId, storeId);
        final currentWishlistItemId =
            bloc.getWishlistItemId(productId, productVariantId, storeId);
        final hasBlocData =
            bloc.hasProductData(productId, productVariantId, storeId);

        final finalIsWishListed =
            hasBlocData ? isWishListedFromBloc : isWishListed;
        final finalWishlistItemId = currentWishlistItemId ?? wishlistItemId;
        final ds = context.ds;

        Future<void> onTap() async {
          if (Global.userData != null) {
            context.read<UserWishlistBloc>().add(GetUserWishlistRequest());
            // Tablet: the wishlist picker opens as a centred dialog; phones keep the sheet.
            if (dsSheetAsDialog(context)) {
              await showDsDialogSheet<String>(
                context,
                useRootNavigator: true,
                builder: (_) => AddToWishlistSheetBody(
                  productId: productId,
                  productVariantId: productVariantId,
                  storeId: storeId,
                  wishlistItemId: finalWishlistItemId,
                ),
              );
              return;
            }
            await showModalBottomSheet<String>(
              context: context,
              useSafeArea: true,
              isScrollControlled: true,
              useRootNavigator: true,
              backgroundColor: Theme.of(context).colorScheme.surface,
              constraints: BoxConstraints(maxHeight: 500.h),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              builder: (_) => AddToWishlistSheetBody(
                productId: productId,
                productVariantId: productVariantId,
                storeId: storeId,
                wishlistItemId: finalWishlistItemId,
              ),
            );
          } else {
            await AuthGuard.ensureLoggedIn(context);
          }
        }

        return Semantics(
          container: true,
          button: true,
          selected: finalIsWishListed,
          label: '${AppLocalizations.of(context)?.wishlist ?? 'Wishlist'}, $productName',
          onTap: onTap,
          excludeSemantics: true,
          child: SizedBox(
            width: DsSize.tapTarget,
            height: DsSize.tapTarget,
            child: AnimatedButton(
              onTap: onTap,
              child: Center(
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: ds.surface,
                    shape: BoxShape.circle,
                    boxShadow: DsShadow.card(ds),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    finalIsWishListed ? AppHelpers.wishListedIcon : AppHelpers.notWishListedIcon,
                    color: finalIsWishListed ? ds.brandText : ds.textMuted,
                    size: 17,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _cartButton(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        final cartItem = _getCartItem(state);
        final isInCart = cartItem != null;
        final totalQtyAcrossVariants = _getTotalQuantityAcrossVariants(state);
        final Set<int> currentStoreIds = {};
        int currentTotalItems = 0;

        if (state is CartLoaded) {
          currentStoreIds.addAll(
            state.items
                .map((item) => int.tryParse(item.vendorId))
                .where((id) => id != null)
                .cast<int>(),
          );
          currentTotalItems = state.items.length;
        }

        final l10n = AppLocalizations.of(context)!;
        return DsCartStepper(
          quantity: isInCart ? totalQtyAcrossVariants : 0,
          productName: productName,
          enabled: totalStocks > 0,
          optionsLabel: !isInCart && (variantCount ?? 0) > 1 ? l10n.dsVariantOptions(variantCount!) : null,
          onAdd: totalStocks > 0
              ? () async {
                  await HapticFeedback.lightImpact();
                  if (!context.mounted) return;
                  final error = CartValidation.validateProductAddToCart(
                    context: context,
                    requestedQuantity: quantityStepSize,
                    minQty: minQty,
                    maxQty: totalAllowedQuantity,
                    stock: totalStocks,
                    isStoreOpen: isStoreOpen,
                  );
                  final cartError = CartValidation.validateBeforeAddToCart(
                    context: context,
                    currentCartItemCount: currentTotalItems,
                    requestedAddQuantity: quantityStepSize,
                    currentStoreIdsInCart: currentStoreIds,
                    thisProductStoreId: storeId,
                  );
                  if (error != null || cartError != null) {
                    ToastManager.show(
                      context: context,
                      message: cartError ?? error!,
                      type: ToastType.error,
                    );
                  } else {
                    onAddToCart();
                  }
                }
              : null,
          onIncrement: isInCart ? () => _handleIncrement(context, cartItem) : null,
          onDecrement: isInCart ? () => _handleDecrement(context, cartItem) : null,
        );
      },
    );
  }

  // ── Cart event handlers ───────────────────────────────────────────────────

  void _handleIncrement(BuildContext context, UserCart cartItem) async {
    await HapticFeedback.lightImpact();
    final bool hasCustomisations =
        (variantCount != null && variantCount! > 1) ||
            cartItem.addons.isNotEmpty;
    if (hasCustomisations && onVariantSelectorRequested != null) {
      if (context.mounted) {
        showCustomisationsBottomSheet(
          context: context,
          productId: productId,
          storeId: storeId,
          productName: productName,
          productSlug: productSlug,
          productImage: productImage,
          quantityStepSize: quantityStepSize,
          minQty: minQty,
          totalAllowedQuantity: totalAllowedQuantity,
          isStoreOpen: isStoreOpen,
          indicator: indicator,
          onAddNewCustomisation: onVariantSelectorRequested!,
        );
      }
      return;
    }
    if (!context.mounted) return;
    final error = CartValidation.validateProductAddToCart(
      context: context,
      requestedQuantity: cartItem.quantity + quantityStepSize,
      minQty: minQty,
      maxQty: totalAllowedQuantity,
      stock: totalStocks,
      isStoreOpen: isStoreOpen,
    );
    if (error != null) {
      ToastManager.show(context: context, message: error, type: ToastType.error);
    } else {
      context.read<CartBloc>().add(
            UpdateCartQty(
              cartKey: cartItem.cartKey,
              quantity: cartItem.quantity + quantityStepSize,
              cartItemId: cartItem.serverCartItemId,
              context: context,
            ),
          );
    }
  }

  void _handleDecrement(BuildContext context, UserCart cartItem) async {
    await HapticFeedback.lightImpact();
    final bool hasCustomisations =
        (variantCount != null && variantCount! > 1) ||
            cartItem.addons.isNotEmpty;
    if (hasCustomisations && onVariantSelectorRequested != null) {
      if (context.mounted) {
        showCustomisationsBottomSheet(
          context: context,
          productId: productId,
          storeId: storeId,
          productName: productName,
          productSlug: productSlug,
          productImage: productImage,
          quantityStepSize: quantityStepSize,
          minQty: minQty,
          totalAllowedQuantity: totalAllowedQuantity,
          isStoreOpen: isStoreOpen,
          indicator: indicator,
          onAddNewCustomisation: onVariantSelectorRequested!,
        );
      }
      return;
    }
    if (!context.mounted) return;
    if (cartItem.quantity > quantityStepSize) {
      context.read<CartBloc>().add(
            UpdateCartQty(
              cartKey: cartItem.cartKey,
              quantity: cartItem.quantity - quantityStepSize,
              cartItemId: cartItem.serverCartItemId,
              context: context,
            ),
          );
    } else {
      context.read<CartBloc>().add(
            RemoveFromCart(cartKey: cartItem.cartKey, context: context),
          );
    }
  }

  // ── Misc helpers ──────────────────────────────────────────────────────────

  int _getTotalQuantityAcrossVariants(CartState state) {
    if (state is! CartLoaded) return 0;
    return state.items
        .where((item) =>
            int.tryParse(item.productId) == productId &&
            int.tryParse(item.vendorId) == storeId)
        .fold(0, (sum, item) => sum + item.quantity);
  }

  UserCart? _getCartItem(CartState state) {
    if (state is CartLoaded) {
      try {
        return state.items.firstWhere(
          (item) =>
              int.parse(item.productId) == productId &&
              int.parse(item.vendorId) == storeId,
        );
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}

/// Parses a CSS-style hex color string (`#RGB`, `#RRGGBB`, `#AARRGGBB`) to [Color].
Color? _hexToColor(String? hex) {
  if (hex == null || hex.isEmpty) return null;
  final cleaned = hex.replaceAll('#', '');
  final expanded = cleaned.length == 3
      ? cleaned.split('').map((c) => '$c$c').join()
      : cleaned;
  final withAlpha = expanded.length == 6 ? 'FF$expanded' : expanded;
  final value = int.tryParse(withAlpha, radix: 16);
  return value != null ? Color(value) : null;
}

/// Text-block height for a grid of [products] drawn with [CustomProductCard]: only reserves the ETA / badge
/// line and the rating line when at least one product on screen shows them.
double productGridInfoExtent(
  BuildContext context,
  Iterable<ProductData> products, {
  ProductCardVariant variant = ProductCardVariant.vertical,
}) {
  final etaLine = products.any((p) =>
      isValidDeliveryTime(p.estimatedDeliveryTime) ||
      p.isSponsored ||
      p.indicator == 'veg' ||
      p.indicator == 'non_veg' ||
      (p.badge?.label?.isNotEmpty ?? false));
  final rating = variant == ProductCardVariant.storeGrid || products.any((p) => p.ratings > 0 && p.ratingCount > 0);
  return DsProductCard.infoExtent(context, etaLine: etaLine, rating: rating);
}
