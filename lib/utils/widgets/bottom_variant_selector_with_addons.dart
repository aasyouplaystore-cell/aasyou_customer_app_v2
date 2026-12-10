import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_event.dart';
import 'package:aasyou/config/helper.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/model/user_cart_model/cart_addon.dart';
import 'package:aasyou/model/user_cart_model/cart_sync_action.dart';
import 'package:aasyou/model/user_cart_model/user_cart.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/services/user_cart/cart_validation.dart';
import 'package:aasyou/utils/widgets/custom_button.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/quantity_stepper_inner.dart';
import 'package:spring_bottom_sheet/spring_bottom_sheet.dart';
import 'custom_addon_section.dart';

void showVariantBottomSheetWithAddons({
  required List<ProductVariants> variantsList,
  required ProductData productData,
  required String productImage,
  required int quantityStepSize,
  required BuildContext context,
  int? addressId,
  String? promoCode,
  bool? rushDelivery,
  bool? useWallet,
  bool? isFromCartPage,
}) {
  final storeId = variantsList.isNotEmpty ? variantsList.first.storeId : null;


  final BuildContext parentContext = context;
  final CartBloc parentCartBloc = context.read<CartBloc>();

  Widget sheet(BuildContext bottomSheetContext) => VariantSelectionBottomSheet(
        variants: variantsList,
        productData: productData,
        productTitle: productData.title,
        productImage: productImage,
        width: MediaQuery.of(bottomSheetContext).size.width,
        height: MediaQuery.of(bottomSheetContext).size.height,
        storeId: storeId,
        onVariantSelected: (ProductVariants selectedVariant) {},
        onClose: () {
          GoRouter.of(context).pop();
        },
        addressId: addressId,
        promoCode: promoCode,
        rushDelivery: rushDelivery,
        useWallet: useWallet,
        isFromCartPage: isFromCartPage,
        parentContext: parentContext,
        parentCartBloc: parentCartBloc,
      );

  // Tablet: a centred dialog (its MediaQuery is the dialog's size, so width/height above stay sheet-sized).
  if (dsSheetAsDialog(context)) {
    showDsDialogSheet<void>(
      context,
      useRootNavigator: true,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: sheet,
    );
    return;
  }

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
      ),
    ),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.85,
    ),
    useRootNavigator: true,
    builder: (BuildContext bottomSheetContext) {
      return SpringBottomSheet(
        child: sheet(bottomSheetContext),
      );
    },
  );
}

/// Photo for a row of the variant list: the variant's own picture, else the
/// product's main image (client report 2026-11-14, "photo nahi aa rahi").
String variantThumbPath(ProductVariants variant, String mainImage) =>
    variant.image.trim().isNotEmpty ? variant.image : mainImage;

/// 44x44 thumbnail in front of each variant. This slot used to hold a
/// hard-coded green "veg" mark, shown on phones and every other product.
class VariantThumb extends StatelessWidget {
  final String imagePath;
  final double size;

  const VariantThumb({super.key, required this.imagePath, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      key: const ValueKey('variant-thumb'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: DsRadius.tileAll,
        color: ds.isDark ? ds.surfaceMuted : ds.bg,
      ),
      clipBehavior: Clip.antiAlias,
      child: imagePath.trim().isNotEmpty
          ? CustomImageContainer(
              imagePath: imagePath,
              width: size,
              height: size,
              fit: BoxFit.contain,
              memCacheWidth: 132,
              placeholder:
                  const Center(child: CustomCircularProgressIndicator()),
            )
          : Icon(Icons.image_outlined, color: ds.textMuted, size: 22),
    );
  }
}

class VariantSelectionBottomSheet extends StatefulWidget {
  final List<ProductVariants> variants;
  final ProductData productData;
  final String productImage;
  final String productTitle;
  final Function(ProductVariants)? onVariantSelected;
  final double? width;
  final double? height;
  final int? storeId;
  final VoidCallback? onClose;
  final int? addressId;
  final String? promoCode;
  final bool? rushDelivery;
  final bool? useWallet;
  final bool? isFromCartPage;

  /// Caller's BuildContext.
  final BuildContext parentContext;

  /// Caller's [CartBloc] instance.
  final CartBloc parentCartBloc;

  const VariantSelectionBottomSheet({
    super.key,
    required this.variants,
    required this.productData,
    required this.productImage,
    required this.productTitle,
    this.onVariantSelected,
    this.width,
    this.height,
    this.storeId,
    this.onClose,
    this.addressId,
    this.promoCode,
    this.rushDelivery,
    this.useWallet,
    this.isFromCartPage,
    required this.parentContext,
    required this.parentCartBloc,
  });

  @override
  State<VariantSelectionBottomSheet> createState() =>
      _VariantSelectionBottomSheetState();
}

class _VariantSelectionBottomSheetState
    extends State<VariantSelectionBottomSheet> {
  late String selectedVariant = '';
  int _qty = 1;

  /// Per-group selection state, keyed by [AddonGroup.id].
  final Map<int, Set<int>> _groupSelections = {};

  /// Per-group error flags.
  final Map<int, bool> _groupErrors = {};

  /// Increments every time [_validateRequiredGroups] flags at least one.
  int _shakeSeed = 0;

  @override
  void initState() {
    super.initState();
    final defaultVariant = widget.productData.variants
        .where((data) => data.isDefault == true)
        .toList();
    selectedVariant = defaultVariant.isNotEmpty
        ? defaultVariant.first.id.toString()
        : (widget.variants.isNotEmpty
            ? widget.variants.first.id.toString()
            : '');

    // Seed the stepper to the smallest value that satisfies both the
    final int stepSize = widget.productData.quantityStepSize > 0
        ? widget.productData.quantityStepSize
        : 1;
    final int minQty = widget.productData.minimumOrderQuantity > 0
        ? widget.productData.minimumOrderQuantity
        : 1;
    _qty = minQty > stepSize ? minQty : stepSize;

    _initSelectionsForCurrentVariant();
  }

  // ---- Selected variant helpers -------------------------------------------

  ProductVariants? get _currentVariant {
    if (widget.variants.isEmpty) return null;
    return widget.variants.firstWhere(
      (v) => v.id.toString() == selectedVariant,
      orElse: () => widget.variants.first,
    );
  }

  List<AddonGroup> get _currentAddonGroups =>
      _currentVariant?.addonGroups ?? const [];

  /// Pre-populates [_groupSelections] for the current variant with an empty.
  void _initSelectionsForCurrentVariant() {
    _groupSelections.clear();
    _groupErrors.clear();
    for (final group in _currentAddonGroups) {
      _groupSelections[group.id] = <int>{};
      _groupErrors[group.id] = false;
    }
  }

  // ---- Selection / validation handlers ------------------------------------

  void _onGroupSelectionChanged(AddonGroup group, Set<int> next) {
    setState(() {
      _groupSelections[group.id] = next;
      // Clear any prior error for this group once the user interacts.
      if (_groupErrors[group.id] == true && next.isNotEmpty) {
        _groupErrors[group.id] = false;
      }
    });
  }

  /// Returns true when every required group has at least one selection.
  bool _validateRequiredGroups() {
    bool allValid = true;
    final newErrors = <int, bool>{};
    for (final group in _currentAddonGroups) {
      final selected = _groupSelections[group.id] ?? const <int>{};
      final isInvalid = group.isRequired && selected.isEmpty;
      newErrors[group.id] = isInvalid;
      if (isInvalid) allValid = false;
    }
    setState(() {
      HapticFeedback.mediumImpact();
      _groupErrors
        ..clear()
        ..addAll(newErrors);
      // Bump the seed so any currently-visible error messages re-shake,
      if (!allValid) _shakeSeed++;
    });
    return allValid;
  }

  /// Sum of prices of every currently-selected addon item across all groups.
  double _addonsTotal() {
    double total = 0;
    for (final group in _currentAddonGroups) {
      final selected = _groupSelections[group.id] ?? const <int>{};
      if (selected.isEmpty) continue;
      for (final item in group.items) {
        if (selected.contains(item.id)) total += item.price;
      }
    }
    return total;
  }

  /// Snapshot of the currently-selected addon items for the active.
  List<CartAddon> _buildSelectedAddonsForCart() {
    if (_currentAddonGroups.isEmpty) return const <CartAddon>[];
    final List<CartAddon> result = [];
    for (final group in _currentAddonGroups) {
      final selectedIds = _groupSelections[group.id] ?? const <int>{};
      if (selectedIds.isEmpty) continue;
      for (final item in group.items) {
        if (!selectedIds.contains(item.id)) continue;
        result.add(CartAddon(
          addonGroupId: group.id,
          addonItemId: item.id,
          title: item.title,
          price: item.price,
        ));
      }
    }
    return result;
  }

  /// Handles the bottom-bar "Add" tap: validates required addon groups.
  void _onAddPressed() {
    if (!_validateRequiredGroups()) return;

    final variant = _currentVariant;
    if (variant == null) return;

    final product = widget.productData;
    final isStoreOpen = product.storeStatus?.isOpen ?? true;

    final productError = CartValidation.validateProductAddToCart(
      context: context,
      requestedQuantity: _qty,
      minQty: product.minimumOrderQuantity,
      maxQty: product.totalAllowedQuantity,
      stock: variant.stock,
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

    final List<CartAddon> selectedAddons = _buildSelectedAddonsForCart();

    final item = UserCart(
      productId: product.id.toString(),
      variantId: variant.id.toString(),
      variantName: variant.title,
      vendorId: variant.storeId.toString(),
      name: product.title,
      image: product.mainImage,
      price: _resolvedPrice(),
      originalPrice: variant.price.toDouble(),
      quantity: _qty,
      minQty: product.minimumOrderQuantity > 0
          ? product.minimumOrderQuantity
          : 1,
      maxQty: product.totalAllowedQuantity > 0
          ? product.totalAllowedQuantity
          : 100,
      isOutOfStock: variant.stock <= 0,
      isSynced: false,
      serverCartItemId: null,
      syncAction: CartSyncAction.add,
      updatedAt: DateTime.now(),
      addons: selectedAddons,
    );

    widget.parentCartBloc.add(AddToCart(
      item: item,
      context: widget.parentContext,
      addressId: widget.addressId,
      promoCode: widget.promoCode,
      rushDelivery: widget.rushDelivery,
      useWallet: widget.useWallet,
      isFromCartPage: widget.isFromCartPage,
    ));

    widget.onClose?.call();
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    log('Addon List $_currentAddonGroups');
    return Container(
      constraints: BoxConstraints(
        maxHeight: widget.height! * 0.85,
      ),
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.sheetTop,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: DsSpace.sm),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: ds.divider,
              borderRadius: DsRadius.pillAll,
            ),
          ),
          _buildHeader(),
          Divider(height: 1, color: ds.divider),

          // Body
          Flexible(
            child: ListView(
              clipBehavior: Clip.antiAlias,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: DsSpace.lg),
              children: [
                _buildVariantSection(),
                _buildAddonsList(_currentAddonGroups),
              ],
            ),
          ),

          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(DsSpace.lg, DsSpace.sm, DsSpace.xs, DsSpace.sm),
      child: Row(
        children: [
          VariantThumb(imagePath: widget.productImage, size: 52),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Text(
              widget.productTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: DsText.cardTitle(ds),
            ),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context)!.close,
            onPressed: widget.onClose,
            icon: Icon(Icons.close_rounded, color: ds.textStrong),
            constraints: const BoxConstraints(minWidth: DsSize.tapTarget, minHeight: DsSize.tapTarget),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantSection() {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.lg, DsSpace.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: DsSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    AppLocalizations.of(context)!.selectVariant,
                    style: DsText.cardTitle(ds),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppLocalizations.of(context)?.addonHintSelectOne ??
                      'Select any 1',
                  style: DsText.caption(ds),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: ds.surface,
              borderRadius: DsRadius.cardAll,
              border: Border.all(color: ds.divider),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < widget.variants.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: ds.divider,
                      indent: DsSpace.lg,
                      endIndent: DsSpace.lg,
                    ),
                  _buildVariantItem(
                    widget.variants[i],
                    widget.productData.mainImage,
                    widget.productData,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final ds = context.ds;
    // Stepper bounds sourced from the live product/variant instead of
    final ProductVariants? activeVariant = _currentVariant;
    final int stepSize = widget.productData.quantityStepSize > 0
        ? widget.productData.quantityStepSize
        : 1;
    final int minQty = widget.productData.minimumOrderQuantity > 0
        ? widget.productData.minimumOrderQuantity
        : 1;
    final int maxQty = widget.productData.totalAllowedQuantity > 0
        ? widget.productData.totalAllowedQuantity
        : 100;
    final int stock = activeVariant?.stock ?? 0;
    final bool isStoreOpen =
        widget.productData.storeStatus?.isOpen ?? true;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.md),
      decoration: BoxDecoration(
        color: ds.surface,
        border: Border(top: BorderSide(color: ds.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Quantity stepper
            Container(
              width: 120,
              height: DsSize.tapTarget,
              decoration: BoxDecoration(
                color: ds.brand,
                borderRadius: DsRadius.pillAll,
              ),
              child: QuantityStepperInner(
                color: ds.onBrand,
                key: const ValueKey('stepper_inner'),
                quantity: _qty,
                currentLocalQty: _qty,
                stepSize: stepSize,
                isStoreOpen: isStoreOpen,
                stock: stock,
                minQty: minQty,
                totalAllowedQuantity: maxQty,
                onIncrement: () {
                  setState(() {
                    if (_qty + stepSize <= maxQty) _qty += stepSize;
                  });
                },
                onDecrement: () {
                  setState(() {
                    if (_qty - stepSize >= minQty) _qty -= stepSize;
                  });
                },
              ),
            ),
            const SizedBox(width: DsSpace.md),
            Expanded(
              child: CustomButton(
                onPressed: _onAddPressed,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.add,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      height: 18,
                      width: 1,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        '${AppHelpers.currency}${formatPrice(_displayTotal(), locale: AppHelpers.defaultLocalCurrency)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVariantItem(
      ProductVariants variant, String mainImage, ProductData product) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    final double regular = double.tryParse(variant.price.toString()) ?? 0.0;
    final double special =
        double.tryParse(variant.specialPrice.toString()) ?? 0.0;
    final bool hasDiscount = special > 0 && special < regular;
    final String displayPrice =
        hasDiscount ? special.toStringAsFixed(2) : regular.toStringAsFixed(2);
    final formattedDisplay =
        formatPrice(double.parse(displayPrice),
            locale: AppHelpers.defaultLocalCurrency);
    final String formattedRegular = formatPrice(regular, locale: AppHelpers.defaultLocalCurrency);
    final bool selected = variant.id.toString() == selectedVariant;

    void select() {
      setState(() {
        selectedVariant = variant.id.toString();
        // Each variant ships its own addon groups — reset selections.
        _initSelectionsForCurrentVariant();
      });
    }

    return RadioGroup<String>(
      groupValue: selectedVariant,
      onChanged: (value) {
        if (value != null) {
          setState(() {
            selectedVariant = value;
            // Each variant ships its own addon groups — reset selections.
            _initSelectionsForCurrentVariant();
          });
        }
      },
      child: Semantics(
        container: true,
        button: true,
        selected: selected,
        label: [
          variant.title,
          '${AppHelpers.currency}$formattedDisplay',
          if (hasDiscount)
            l10n.dsPriceA11y('${AppHelpers.currency}$formattedDisplay', '${AppHelpers.currency}$formattedRegular'),
        ].join(', '),
        excludeSemantics: true,
        onTap: select,
        child: Material(
          color: selected ? ds.brandSoft : ds.surface,
          child: InkWell(
            onTap: select,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: DsSize.tapTarget + 12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.md),
                child: Row(
                  children: [
                    // The variant's own photo, else the product's (client report
                    // 2026-11-14 "photo nahi aa rahi"). This slot used to hold a
                    // hard-coded green "veg" mark, shown on every product.
                    VariantThumb(imagePath: variantThumbPath(variant, mainImage)),
                    const SizedBox(width: DsSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            variant.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: selected ? ds.onBrandSoft : ds.textStrong,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                '${AppHelpers.currency}$formattedDisplay',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: ds.textStrong,
                                ),
                              ),
                              if (hasDiscount)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(start: DsSpace.sm),
                                  child: Text(
                                    '${AppHelpers.currency}$formattedRegular',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: ds.textMuted,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: ds.textMuted,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: DsSpace.sm),
                    ExcludeSemantics(
                      child: Radio<String>(
                        value: variant.id.toString(),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        activeColor: ds.brand,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddonsList(List<AddonGroup> addonList) {
    if (addonList.isEmpty) return const SizedBox.shrink();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: addonList.length,
      itemBuilder: (context, index) {
        final group = addonList[index];
        return CustomAddonSection(
          group: group,
          selectedItemIds: _groupSelections[group.id] ?? const <int>{},
          showError: _groupErrors[group.id] ?? false,
          shakeSeed: _shakeSeed,
          onChanged: (next) => _onGroupSelectionChanged(group, next),
        );
      },
    );
  }

  double _resolvedPrice() {
    if (widget.variants.isEmpty) return 0.0;
    final selected = widget.variants.firstWhere(
      (v) => v.id.toString() == selectedVariant,
      orElse: () => widget.variants.first,
    );
    final regular = double.tryParse(selected.price.toString()) ?? 0.0;
    final special = double.tryParse(selected.specialPrice.toString()) ?? 0.0;
    return (special > 0 && special < regular) ? special : regular;
  }

  /// Total displayed in the Add button.
  double _displayTotal() {
    final perUnit = _resolvedPrice() + _addonsTotal();
    return perUnit * _qty;
  }
}
