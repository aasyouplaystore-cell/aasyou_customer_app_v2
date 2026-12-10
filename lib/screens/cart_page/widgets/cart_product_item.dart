import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/save_for_later_page/bloc/save_for_later_bloc/save_for_later_event.dart';
import 'package:aasyou/utils/widgets/custom_button.dart';
import 'package:aasyou/utils/widgets/custom_dotted_divider.dart';
import 'package:open_filex/open_filex.dart';
import '../../../bloc/user_cart_bloc/user_cart_bloc.dart';
import '../../../bloc/user_cart_bloc/user_cart_event.dart';
import '../../../bloc/user_cart_bloc/user_cart_state.dart';
import '../../../config/helper.dart';
import '../../../services/user_cart/cart_validation.dart';
import '../../../utils/widgets/custom_toast.dart';
import '../../../utils/widgets/debounce_function.dart';
import '../../../utils/widgets/price_utils.dart';
import '../../save_for_later_page/bloc/save_for_later_bloc/save_for_later_bloc.dart';
import '../bloc/attachment/attachment_bloc.dart';
import '../model/get_cart_model.dart';
import '../../../l10n/app_localizations.dart';
import 'addon_edit_bottom_sheet.dart';
import 'package:path/path.dart' as path;
import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/utils/store_name_display.dart';
import 'package:aasyou/widgets/ds/ds.dart';


class CartItemAttachment {
  final String id;
  final String fileName;
  final String filePath;
  final String fileType;
  final int fileSize;

  CartItemAttachment({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.fileType,
    required this.fileSize,
  });
}

class StoreGroup {
  final String name;
  final String? slug;
  final String? logo;
  final bool? storeStatus;
  final List<CartItem> items;

  StoreGroup({
    required this.name,
    required this.slug,
    required this.logo,
    this.storeStatus = false,
    required this.items,
  });
}

List<StoreGroup> groupCartItemsByStore(List<CartItem> items) {
  Map<String, StoreGroup> groupedItems = {};

  for (var item in items) {
    String storeKey = item.store?.name ?? AppLocales.current.shopUnknownStore;
    if (!groupedItems.containsKey(storeKey)) {
      groupedItems[storeKey] = StoreGroup(
        name: storeKey,
        slug: item.store?.slug,
        logo: item.product!.image,
        storeStatus: item.store!.status!.isOpen,
        items: [],
      );
    }
    groupedItems[storeKey]!.items.add(item);
  }

  return groupedItems.values.toList();
}

/// Recomputes the cartKey for a server-side [CartItem] so it matches.
String _cartKeyFor(CartItem item) {
  final String productId = (item.product?.id ?? 0).toString();
  final String variantId = (item.productVariantId ?? 0).toString();
  if (item.addons.isEmpty) return '${productId}_$variantId';
  final ids = item.addons
      .map((a) => a.addonItemId ?? 0)
      .where((id) => id > 0)
      .toList()
    ..sort();
  if (ids.isEmpty) return '${productId}_$variantId';
  return '${productId}_${variantId}_${ids.join('-')}';
}

class CartWidget extends StatelessWidget {
  final List<CartItem> items;
  final String deliveryTime;
  final Function(String itemId, int newQuantity) onQuantityChanged;
  final Function(String itemId) onRemoveItem;
  final VoidCallback? onAddMoreItems;
  final EdgeInsets? padding;
  final Color? backgroundColor;
  final TextStyle? headerTextStyle;
  final TextStyle? deliveryTextStyle;
  final Color? quantityButtonColor;
  final Color? priceColor;
  final Color? originalPriceColor;
  final BorderRadius? borderRadius;
  final int? totalItem;

  final int? addressId;
  final String? promoCode;
  final bool? rushDelivery;
  final bool? useWallet;

  const CartWidget({
    super.key,
    required this.items,
    required this.deliveryTime,
    required this.onQuantityChanged,
    required this.onRemoveItem,
    this.onAddMoreItems,
    this.padding,
    this.backgroundColor,
    this.headerTextStyle,
    this.deliveryTextStyle,
    this.quantityButtonColor,
    this.priceColor,
    this.originalPriceColor,
    this.borderRadius,
    this.totalItem,
    this.addressId,
    this.promoCode,
    this.rushDelivery,
    this.useWallet,
  });

  @override
  Widget build(BuildContext context) {
    // Group items by store
    final groupedStores = groupCartItemsByStore(items);
    return Column(
      children: groupedStores.map((storeGroup) {
        final ds = context.ds;
        return Container(
          margin: const EdgeInsets.only(bottom: DsSpace.md),
          decoration: BoxDecoration(
            color: backgroundColor ?? ds.surface,
            borderRadius: DsRadius.cardAll,
            boxShadow: DsShadow.card(ds),
            border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
          ),
          child: Column(
            children: [
              StoreCartSection(
                storeName: storeGroup.name,
                items: storeGroup.items,
                storeStatus: storeGroup.storeStatus ?? false,
                deliveryTime: deliveryTime,
                onQuantityChanged: onQuantityChanged,
                onRemoveItem: onRemoveItem,
                onAddMoreItems: onAddMoreItems,
                padding: padding,
                backgroundColor: backgroundColor,
                headerTextStyle: headerTextStyle,
                deliveryTextStyle: deliveryTextStyle,
                quantityButtonColor: quantityButtonColor,
                priceColor: priceColor,
                originalPriceColor: originalPriceColor,
                borderRadius: borderRadius,
                totalItems: totalItem,
                addressId: addressId,
                promoCode: promoCode,
                useWallet: useWallet,
                rushDelivery: rushDelivery,
              ),
              buildDottedLine(context),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () {
                    if(AppHelpers.systemVendorTypeIsSingle){
                      GoRouter.of(context).pushReplacement(AppRoutes.home);
                    } else {
                      GoRouter.of(context).push(
                        AppRoutes.nearbyStoreDetails,
                        extra: {
                          'store-slug': storeGroup.slug,
                          'store-name': storeGroup.name,
                        },
                      );
                    }

                  },
                  borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(DsRadius.card),
                      bottomRight: Radius.circular(DsRadius.card)
                  ),
                  child: Ink(
                    child: Opacity(
                      opacity: (storeGroup.storeStatus == false) ? 0.3 : 1,
                      child: SizedBox(
                        height: 55,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              TablerIcons.circle_plus,
                              size: 20,
                              color: (storeGroup.storeStatus == false) ? ds.textMuted : ds.brandText,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              AppLocalizations.of(context)!.cartAddMoreItems,
                              style: TextStyle(
                                  color: (storeGroup.storeStatus == false) ? ds.textMuted : ds.brandText,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// Store-specific cart section widget
class StoreCartSection extends StatefulWidget {
  final String storeName;
  final List<CartItem> items;
  final bool storeStatus;
  final String deliveryTime;
  final Function(String itemId, int newQuantity) onQuantityChanged;
  final Function(String itemId) onRemoveItem;
  final VoidCallback? onAddMoreItems;
  final EdgeInsets? padding;
  final Color? backgroundColor;
  final TextStyle? headerTextStyle;
  final TextStyle? deliveryTextStyle;
  final Color? quantityButtonColor;
  final Color? priceColor;
  final Color? originalPriceColor;
  final BorderRadius? borderRadius;
  final int? totalItems;

  final int? addressId;
  final String? promoCode;
  final bool? rushDelivery;
  final bool? useWallet;

  const StoreCartSection({
    super.key,
    required this.storeName,
    required this.items,
    required this.storeStatus,
    required this.deliveryTime,
    required this.onQuantityChanged,
    required this.onRemoveItem,
    this.onAddMoreItems,
    this.padding,
    this.backgroundColor,
    this.headerTextStyle,
    this.deliveryTextStyle,
    this.quantityButtonColor,
    this.priceColor,
    this.originalPriceColor,
    this.borderRadius,
    this.totalItems,
    this.addressId,
    this.promoCode,
    this.rushDelivery,
    this.useWallet,
  });

  @override
  State<StoreCartSection> createState() => _StoreCartSectionState();
}

class _StoreCartSectionState extends State<StoreCartSection> {
  final Debounce _debounce = Debounce(delay: const Duration(milliseconds: 500));
  Timer? _apiThrottleTimer;

  @override
  void dispose() {
    _apiThrottleTimer?.cancel();
    _debounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStoreHeader(context),
        ...widget.items.map((item) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: _buildCartItem(context, item),
        )),
      ],
    );
  }

  Widget _buildStoreHeader(BuildContext context) {
    return Container(
      // Customer redesign: the shop card carries the fill.
      padding: widget.padding ?? const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              AppHelpers.systemVendorTypeIsSingle ? AppLocalizations.of(context)!.items : widget.storeName.toStoreDisplayName(),
              overflow: TextOverflow.ellipsis,
              maxLines: 3,
              style: widget.headerTextStyle ??
                  TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                    color: context.ds.textStrong,
                    fontFamily: AppTheme.fontFamily,
                  ),
            ),
          ),
          const SizedBox(width: 10,),
          if(!widget.storeStatus)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(TablerIcons.x, color: AppTheme.errorColor, size: 16,),
                const SizedBox(width: 5,),
                Text(
                  AppLocalizations.of(context)?.shopCurrentlyClosed ?? 'Currently closed',
                  style: const TextStyle(color: AppTheme.errorColor),
                ),
              ],
            )
          else
            Text(
            AppLocalizations.of(context)?.shopProductCount(widget.items.length) ?? '${widget.items.length} Product${widget.items.length != 1 ? 's' : ''}',
            style: widget.deliveryTextStyle ??
                TextStyle(
                  fontSize: 12.5,
                  color: context.ds.textMuted,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppTheme.fontFamily,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, CartItem item) {
    return Dismissible(
      key: Key(item.id.toString()),
      direction: DismissDirection.horizontal,

      // Backgrounds (same as before)
      background: Container(
        color: context.ds.brand,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            const Icon(Icons.bookmark_add, color: Colors.white, size: 28),
            const SizedBox(width: 10),
            Text(
              AppLocalizations.of(context)?.saveForLater ?? "Save for Later",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        color: AppTheme.errorColor,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              AppLocalizations.of(context)?.delete ?? "Delete",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.delete, color: Colors.white, size: 28),
          ],
        ),
      ),

      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {

          // Save for Later → trigger API, but don't dismiss yet
          context.read<SaveForLaterBloc>().add(SaveForLaterRequest(
            cartItemId: item.id!,
            cartItemName: item.product!.name!,
          ));
          return false; // Don't dismiss
        }

        if (direction == DismissDirection.endToStart) {
          // Show confirmation dialog
          final bool? shouldDelete = await showDialog<bool>(
            context: context,
            builder: (context) {
              final l10n = AppLocalizations.of(context);
              return AlertDialog(
                title: Text(l10n?.removeItem ?? "Remove item"),
                content: Text(
                  l10n?.areYouSureYouWantToRemoveItemFromCart(item.product!.name!) ??
                      "Are you sure you want to remove ${item.product!.name} from cart?",
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(l10n?.cancel ?? "Cancel"),
                  ),
                  CustomButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(l10n?.delete ?? "Delete"),
                  ),
                ],
              );
            },
          );

          if (shouldDelete == true) {
            if(context.mounted) {
              context.read<CartBloc>().add(RemoveFromCart(
                  cartKey: _cartKeyFor(item), context: context,
                addressId: widget.addressId,
                promoCode: widget.promoCode,
                useWallet: widget.useWallet,
                rushDelivery: widget.rushDelivery,
                isFromCartPage: true
              ));
            }
            // Trigger remove API
            widget.onRemoveItem(item.id.toString());
            return false; // Don't dismiss yet — wait for Bloc success
          }
        }

        return false;
      },

      // REMOVE onDismissed completely → we control dismissal manually

      child: Opacity(
        opacity: (widget.storeStatus == false) ? 0.3 : 1,
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.ds.divider, width: 0.5)),
          ),
          padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: (){
                        GoRouter.of(context).push(
                          AppRoutes.productDetailPage,
                          extra: {'productSlug': item.product!.slug},
                        );
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProductImage(item.product!.image!, item.product?.name ?? ''),
                          SizedBox(width: 10.w),
                          Expanded(child: _buildProductInfo(item)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Customer redesign: stepper with the line total under it (Instamart cart row).
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildQuantityControl(item),
                      _buildPriceSection(item),
                    ],
                  ),
                ],
              ),

              if (item.product!.isAttachmentRequired!) ...[
                const SizedBox(height: 12),
                _buildAttachmentsSection(item),
              ],


            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(String imageUrl, String name) {
    return SizedBox(
      width: 60,
      height: 60,
      child: DsNetImage(
        path: imageUrl,
        fallbackText: name,
        padding: const EdgeInsets.all(4),
        memCacheWidth: 180,
      ),
    );
  }

  Widget _buildProductInfo(CartItem item) {
    final l10n = AppLocalizations.of(context);

    final String variantTitle = item.variant?.title ?? '';
    final String addonsText = item.addons
        .map((a) => a.item?.title ?? '')
        .where((t) => t.isNotEmpty)
        .join(', ');
    final String description = addonsText.isEmpty
        ? variantTitle
        : (variantTitle.isEmpty ? addonsText : '$variantTitle, $addonsText');

    return SizedBox(
      width: 125.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item.product!.name!,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.3,
                color: context.ds.textStrong,
                fontFamily: AppTheme.fontFamily),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (description.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  fontFamily: AppTheme.fontFamily,
                  color: context.ds.textMuted,
                  height: 1.3,
                ),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (item.addons.isNotEmpty || item.variant!.isAddons == true) ...[
            SizedBox(height: 6.h),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  showAddonEditBottomSheet(
                    context: context,
                    cartItem: item,
                    addressId: widget.addressId,
                    promoCode: widget.promoCode,
                    rushDelivery: widget.rushDelivery,
                    useWallet: widget.useWallet,
                  );
                },
                borderRadius: BorderRadius.circular(4.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: 2.w, vertical: 2.h),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n?.edit ?? 'Edit',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: context.ds.brandText,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Icon(
                        Icons.arrow_right,
                        size: 16,
                        color: context.ds.brandText,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuantityControl(CartItem item) {
    final String cartKey = _cartKeyFor(item);

    return BlocSelector<CartBloc, CartState, int?>(
      selector: (state) {
        if (state is CartLoaded) {
          final localItem = state.items.firstWhereOrNull(
                (i) => i.cartKey == cartKey,
          );
          return localItem?.quantity;
        }
        return null; // will fallback to item.quantity
      },
      builder: (context, localQty) {
        // Fallback to server/API quantity if local not found yet
        final   displayQty = localQty ?? item.quantity ?? 1;

        if (item.variant!.stock! <= 0) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: context.ds.errorSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              AppLocalizations.of(context)!.outOfStock,
              style: DsText.pill(context.ds.error),
            ),
          );
        }

        return SizedBox(
          width: 108,
          child: DsCartStepper(
            quantity: displayQty,
            productName: item.product?.name,
            onAdd: null,
              // Minus / Remove
              onDecrement: () {
                  HapticFeedback.lightImpact();
                  if (displayQty <= item.product!.quantityStepSize!) {
                    // Remove from local
                    context.read<CartBloc>().add(RemoveFromCart(
                        cartKey: cartKey,
                        context: context,
                      addressId: widget.addressId,
                      promoCode: widget.promoCode,
                      useWallet: widget.useWallet,
                      rushDelivery: widget.rushDelivery,
                        isFromCartPage: true
                    ));
                    // Trigger server remove
                  } else {
                    final newQty = displayQty - item.product!.quantityStepSize!;
                    log('Quantity Change $newQty');
                    // Update local
                    context.read<CartBloc>().add(UpdateCartQty(
                        cartKey: cartKey,
                        quantity: newQty,
                        cartItemId: item.id,
                        context: context,
                      addressId: widget.addressId,
                      promoCode: widget.promoCode,
                      useWallet: widget.useWallet,
                      rushDelivery: widget.rushDelivery,
                        isFromCartPage: true
                    ));
                  }
                },

              // Plus
              onIncrement: () {
                  HapticFeedback.lightImpact();
                  final newQty = displayQty + item.product!.quantityStepSize!;
                  // Update local
                  final error =
                  CartValidation.validateProductAddToCart(
                    context: context,
                    requestedQuantity: displayQty + item.product!.quantityStepSize!,
                    minQty: item.product!.minimumOrderQuantity!,
                    maxQty: item.product!.totalAllowedQuantity!,
                    stock: item.variant!.stock!,
                    isStoreOpen: item.product!.storeStatus!.isOpen!,
                  );

                  if (error != null) {
                    ToastManager.show(
                        context: context,
                        message: error,
                        type: ToastType.error);
                    return;
                  }

                  // Plain quantity bump in every case — the customize sheet
                  context.read<CartBloc>().add(UpdateCartQty(
                      cartKey: cartKey,
                      quantity: newQty,
                      cartItemId: item.id,
                      context: context,
                    addressId: widget.addressId,
                    promoCode: widget.promoCode,
                    useWallet: widget.useWallet,
                    rushDelivery: widget.rushDelivery,
                      isFromCartPage: true
                  ));
                  // Trigger server update
                },
          ),
        );
      },
    );
  }

  double calculateTotalAddonPrice(CartItem item) {
    if (item.addons.isEmpty) {
      return 0.0;
    }

    return item.addons.fold<double>(
      0.0, (total, addon) => total + (addon.price ?? 0.0),
    );
  }

  Widget _buildPriceSection(CartItem item) {
    final String cartKey = _cartKeyFor(item);

    return BlocSelector<CartBloc, CartState, int?>(
      selector: (state) {
        if (state is CartLoaded) {
          final localItem = state.items.firstWhereOrNull(
                (i) => i.cartKey == cartKey,
          );
          return localItem?.quantity;
        }
        return null;
      },
      builder: (context, localQty) {
        // Use local quantity if available, fallback to server quantity
        final displayQty = localQty ?? item.quantity ?? 1;

        // Parse prices safely
        final double regularPrice = item.variant!.price ?? 0.0;
        final double salePrice = item.variant!.specialPrice ?? 0.0;

        final double localTotalAddon = calculateTotalAddonPrice(item);

       // final double totalRegular = (item.totalItemPrice != null && item.totalItemPrice!

        final double totalRegular = (regularPrice * displayQty) + (localTotalAddon * displayQty);

        // final double totalSale = (item.totalItemSpecialPrice != null && item.totalItemSpecialPrice!

        final double totalSale = (salePrice > 0 ? salePrice * displayQty : regularPrice * displayQty) + (localTotalAddon * displayQty);

        // What price to show as main (bold) price
        final bool hasRealDiscount = salePrice > 0 &&
            salePrice < regularPrice &&
            (regularPrice - salePrice).abs() > 0.01;

        final double mainTotal = hasRealDiscount ? totalSale : totalRegular;

        final String formattedMain = PriceUtils.formatPrice(mainTotal);
        final String formattedRegular = PriceUtils.formatPrice(totalRegular);

        return SizedBox(
          width: 70,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Show struck-through original price ONLY when there's real discount
              if (hasRealDiscount) ...[
                Text(
                  formattedRegular,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: AppTheme.fontFamily,
                    color: context.ds.textMuted,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: context.ds.textMuted,
                  ),
                ),
                SizedBox(height: 2.h),
              ],

              // Main price (bold) – use sale price when discounted, regular otherwise
              Text(
                formattedMain,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.ds.textStrong,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<CartItemAttachment> _getAttachmentsForItem(CartItem item, AttachmentState state) {
    // Use the same key logic everywhere
    final key = item.productId ?? item.id;

    if (key == null) {
      log('Warning: Both productId and id are null');
      return [];
    }

    final attachmentsList = state.attachments[key] ?? [];

    // Better debug logs
    log('Looking for key: $key | Found ${attachmentsList.length} attachment(s)');

    if (attachmentsList.isNotEmpty) {
      log('Attachment names: ${attachmentsList.map((a) => a.fileName).toList()}');
    }

    return attachmentsList;
  }

  bool _hasAttachments(CartItem item, AttachmentState state) {
    return _getAttachmentsForItem(item, state).isNotEmpty;
  }

  Widget _buildAttachmentsSection(CartItem item) {
    return BlocBuilder<AttachmentBloc, AttachmentState>(
      builder: (context, state) {
        final attachments = _getAttachmentsForItem(item, state);
        if (attachments.isEmpty) {
          return _buildAddAttachmentButton(item, state);
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: isDarkMode(context)
                ? Colors.grey.shade800.withValues(alpha: 0.4)
                : Colors.blueGrey.shade50,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    TablerIcons.paperclip,
                    size: 16,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    AppLocalizations.of(context)?.shopAttachments ?? 'Attachments',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  )
                ],
              ),
              ...attachments
                  .map((attachment) => _buildSingleAttachment(item, attachment)),
              InkWell(
                onTap: () => _showAttachmentOptions(item),
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      const Icon(TablerIcons.plus,
                          size: 16, color: AppTheme.primaryColor),
                      const SizedBox(width: 5),
                      Text(
                        AppLocalizations.of(context)?.shopAddMoreAttachments ?? 'Add more attachments',
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSingleAttachment(CartItem item, CartItemAttachment attachment) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _openAttachment(attachment),
              child: Row(
                children: [
                  _buildFileIcon(attachment.fileType, attachment.filePath),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          attachment.fileName,
                          style: TextStyle(
                              fontSize: 13.sp, fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          _formatFileSize(attachment.fileSize),
                          style: TextStyle(
                              fontSize: 11.sp, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: () => _removeSingleAttachment(item, attachment),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(TablerIcons.x, size: 18, color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileIcon(String fileType, String filePath) {
    switch (fileType.toLowerCase()) {
      case 'pdf':
        return const Icon(TablerIcons.file_type_pdf, color: Colors.red, size: 28);
      case 'doc':
      case 'docx':
        return const Icon(TablerIcons.file_type_docx,
            color: Colors.blue, size: 28);
      case 'image':
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.file(
              File(filePath),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(TablerIcons.photo, color: Colors.green, size: 28),
            ),
          ),
        );
      default:
        return const Icon(TablerIcons.file, color: Colors.grey, size: 28);
    }
  }

  Widget _buildAddAttachmentButton(CartItem item, AttachmentState state) {
    final hasAttachment = _hasAttachments(item, state);

    return Align(
      alignment: AlignmentGeometry.topLeft,
      child: InkWell(
        onTap: () {
          if (hasAttachment) {
            final attachments = _getAttachmentsForItem(item, state);
            _openAttachment(attachments.first);
          } else {
            _showAttachmentOptions(item);
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 0),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.transparent),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasAttachment ? TablerIcons.eye : TablerIcons.paperclip,
                size: 16,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                hasAttachment
                    ? (AppLocalizations.of(context)?.shopViewAttachment ?? 'View Attachment')
                    : (AppLocalizations.of(context)?.shopAddAttachment ?? 'Add Attachment'),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAttachmentOptions(CartItem item) {
    if (dsSheetAsDialog(context)) {
      showDsDialogSheet(
      context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)?.shopAddAttachment ?? 'Add Attachment',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)?.shopChooseFileType ?? 'Choose file type to upload',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 20),
                _buildAttachmentOption(
                  icon: TablerIcons.photo,
                  label: AppLocalizations.of(context)!.imagesLabel,
                  subtitle: AppLocalizations.of(context)!.imagesSubtitle,
                  color: Colors.green,
                  onTap: () {
                    Navigator.pop(context);
                    _pickFile(item, 'image');
                  },
                ),
                const SizedBox(height: 12),
                _buildAttachmentOption(
                  icon: TablerIcons.file_type_pdf,
                  label: AppLocalizations.of(context)!.pdfDocumentLabel,
                  subtitle: AppLocalizations.of(context)!.pdfDocumentSubtitle,
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    _pickFile(item, 'pdf');
                  },
                ),
                const SizedBox(height: 12),
                _buildAttachmentOption(
                  icon: TablerIcons.file_type_docx,
                  label: AppLocalizations.of(context)!.wordDocumentLabel,
                  subtitle: AppLocalizations.of(context)!.wordDocumentSubtitle,
                  color: Colors.blue,
                  onTap: () {
                    Navigator.pop(context);
                    _pickFile(item, 'docx');
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
      return;
    }
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)?.shopAddAttachment ?? 'Add Attachment',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)?.shopChooseFileType ?? 'Choose file type to upload',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 20),
                _buildAttachmentOption(
                  icon: TablerIcons.photo,
                  label: AppLocalizations.of(context)!.imagesLabel,
                  subtitle: AppLocalizations.of(context)!.imagesSubtitle,
                  color: Colors.green,
                  onTap: () {
                    Navigator.pop(context);
                    _pickFile(item, 'image');
                  },
                ),
                const SizedBox(height: 12),
                _buildAttachmentOption(
                  icon: TablerIcons.file_type_pdf,
                  label: AppLocalizations.of(context)!.pdfDocumentLabel,
                  subtitle: AppLocalizations.of(context)!.pdfDocumentSubtitle,
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    _pickFile(item, 'pdf');
                  },
                ),
                const SizedBox(height: 12),
                _buildAttachmentOption(
                  icon: TablerIcons.file_type_docx,
                  label: AppLocalizations.of(context)!.wordDocumentLabel,
                  subtitle: AppLocalizations.of(context)!.wordDocumentSubtitle,
                  color: Colors.blue,
                  onTap: () {
                    Navigator.pop(context);
                    _pickFile(item, 'docx');
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFile(CartItem item, String fileType) async {
    FilePickerResult? result;

    if (fileType == 'image') {
      result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
      );
    } else if (fileType == 'pdf') {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
      );
    } else if (fileType == 'docx') {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['doc', 'docx'],
        allowMultiple: true,
      );
    }

    if (result == null || result.files.isEmpty) {
      // User canceled
      return;
    }

    final newAttachments = <CartItemAttachment>[];

    final platformFile = result.files.first;

    for (final platformFile in result.files) {
      if (platformFile.path == null) continue;

      final extension = path.extension(platformFile.name).toLowerCase().replaceAll('.', '');

      String detectedType = 'other';
      if (['jpg', 'jpeg', 'png', 'gif'].contains(extension)) {
        detectedType = 'image';
      }
      else if (extension == 'pdf') {
        detectedType = 'pdf';
      }
      else if (['doc', 'docx'].contains(extension)) {
        detectedType = 'docx';
      }

      final attachment = CartItemAttachment(
        id: DateTime.now().millisecondsSinceEpoch.toString() + platformFile.name,
        fileName: platformFile.name,
        filePath: platformFile.path!,
        fileType: detectedType,
        fileSize: platformFile.size,
      );

      newAttachments.add(attachment);
    }

    if (platformFile.path == null) {
      if(mounted) {
        ToastManager.show(
          context: context,
          message: AppLocalizations.of(context)?.shopCouldNotGetFilePath ?? 'Could not get file path',
          type: ToastType.error,
        );
      }
      return;
    }

    log('New Attachments 2 $newAttachments');


    if (newAttachments.isNotEmpty && mounted) {
      context.read<AttachmentBloc>().add(AddAttachments(
            productId: item.productId ?? item.id!,
            attachment: newAttachments,
          ));
    }
  }

  Future<void> _openAttachment(CartItemAttachment attachment) async {
    try {
      final result = await OpenFilex.open(
          attachment.filePath,
      );

      if (result.type != ResultType.done) {
        if(mounted) {
          ToastManager.show(
            context: context,
            message: AppLocalizations.of(context)?.cannotOpenFile(result.message) ?? 'Cannot open file: ${result.message}',
            type: ToastType.error,
          );
        }
      }
    } catch (e) {
      if(mounted){
        ToastManager.show(
          context: context,
          message: AppLocalizations.of(context)?.errorOpeningAttachment('$e') ?? 'Error opening file: $e',
          type: ToastType.error,
        );
      }
    }
  }

  void _removeSingleAttachment(CartItem item, CartItemAttachment attachment) {
    context.read<AttachmentBloc>().add(
      RemoveAttachment(
        productId: item.productId ?? item.id!,
        attachment: attachment,
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
