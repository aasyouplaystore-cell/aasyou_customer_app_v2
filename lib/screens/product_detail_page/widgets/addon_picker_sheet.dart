import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_event.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/model/user_cart_model/cart_addon.dart';
import 'package:aasyou/model/user_cart_model/cart_sync_action.dart';
import 'package:aasyou/model/user_cart_model/user_cart.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_detail_page/widgets/price_row_widget.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_addons_section.dart';
import 'package:aasyou/services/user_cart/cart_validation.dart';
import 'package:aasyou/utils/widgets/custom_button.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';


Future<void> showAddonPickerSheet({
  required BuildContext context,
  required ProductData product,
  required ProductVariants selectedVariant,
}) {
  // Capture the parent's CartBloc + context so the sheet (which lives in
  final CartBloc parentCartBloc = context.read<CartBloc>();
  final BuildContext parentContext = context;

  if (dsSheetAsDialog(context)) {
    return showDsDialogSheet<void>(
    context,
    builder: (_) => _AddonPickerSheetBody(
      product: product,
      selectedVariant: selectedVariant,
      parentCartBloc: parentCartBloc,
      parentContext: parentContext,
      onClose: () {
        GoRouter.of(context).pop();
      },
    ),
    useRootNavigator: true,
  );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    useRootNavigator: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.85,
    ),
    builder: (_) => _AddonPickerSheetBody(
      product: product,
      selectedVariant: selectedVariant,
      parentCartBloc: parentCartBloc,
      parentContext: parentContext,
      onClose: () {
        GoRouter.of(context).pop();
      },
    ),
  );
}

class _AddonPickerSheetBody extends StatefulWidget {
  final ProductData product;
  final ProductVariants selectedVariant;
  final CartBloc parentCartBloc;
  final BuildContext parentContext;
  final VoidCallback? onClose;

  const _AddonPickerSheetBody({
    required this.product,
    required this.selectedVariant,
    required this.parentCartBloc,
    required this.parentContext,
    this.onClose,
  });

  @override
  State<_AddonPickerSheetBody> createState() => _AddonPickerSheetBodyState();
}

class _AddonPickerSheetBodyState extends State<_AddonPickerSheetBody> {
  late final Map<int, Set<int>> _selections;

  late final Map<int, bool> _errors;
  int _shakeSeed = 0;

  @override
  void initState() {
    super.initState();
    _selections = {
      for (final group in widget.selectedVariant.addonGroups)
        group.id: <int>{},
    };
    _errors = {
      for (final group in widget.selectedVariant.addonGroups)
        group.id: false,
    };
  }

  // ─── Selection handler ──────────────────────────────────────────────────
  void _onChanged(AddonGroup group, Set<int> next) {
    setState(() {
      _selections[group.id] = next;
      if (_errors[group.id] == true && next.isNotEmpty) {
        _errors[group.id] = false;
      }
    });
  }

  // ─── Validation ─────────────────────────────────────────────────────────

  bool _validateRequired() {
    bool ok = true;
    final newErrors = <int, bool>{};
    for (final group in widget.selectedVariant.addonGroups) {
      final selected = _selections[group.id] ?? const <int>{};
      final isInvalid = group.isRequired && selected.isEmpty;
      newErrors[group.id] = isInvalid;
      if (isInvalid) ok = false;
    }
    if (!ok) HapticFeedback.mediumImpact();
    setState(() {
      _errors
        ..clear()
        ..addAll(newErrors);
      if (!ok) _shakeSeed++;
    });
    return ok;
  }

  // ─── Snapshot selected addons into CartAddon list ───────────────────────
  List<CartAddon> _buildSelectedAddons() {
    final List<CartAddon> result = [];
    for (final group in widget.selectedVariant.addonGroups) {
      final selectedIds = _selections[group.id] ?? const <int>{};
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

  double get _addonsTotal => _buildSelectedAddons()
      .fold<double>(0.0, (sum, addon) => sum + addon.price);

  // ─── Confirm / add to cart ─────────────────────────────────────────────
  void _onAddPressed() {
    if (!_validateRequired()) return;

    final isStoreOpen = widget.product.storeStatus?.isOpen ?? true;
    final qty = widget.product.quantityStepSize;

    final productError = CartValidation.validateProductAddToCart(
      context: widget.parentContext,
      requestedQuantity: qty,
      minQty: widget.product.minimumOrderQuantity,
      maxQty: widget.product.totalAllowedQuantity,
      stock: widget.selectedVariant.stock,
      isStoreOpen: isStoreOpen,
    );

    if (productError != null) {
      ToastManager.show(
        context: widget.parentContext,
        message: productError,
        type: ToastType.error,
      );
      return;
    }

    final item = UserCart(
      productId: widget.product.id.toString(),
      variantId: widget.selectedVariant.id.toString(),
      variantName: widget.selectedVariant.title,
      vendorId: widget.selectedVariant.storeId.toString(),
      name: widget.product.title,
      image: widget.product.mainImage,
      price: widget.selectedVariant.specialPrice.toDouble(),
      originalPrice: widget.selectedVariant.price.toDouble(),
      quantity: qty,
      serverCartItemId: null,
      syncAction: CartSyncAction.add,
      updatedAt: DateTime.now(),
      minQty: widget.product.minimumOrderQuantity,
      maxQty: widget.product.totalAllowedQuantity,
      isOutOfStock: widget.selectedVariant.stock <= 0,
      isSynced: false,
      addons: _buildSelectedAddons(),
    );

    widget.parentCartBloc.add(AddToCart(
      item: item,
      context: widget.parentContext,
    ));

    Navigator.of(context).pop();
  }

  // ─── Build ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    final variantSale = widget.selectedVariant.specialPrice.toDouble();
    final variantOrig = widget.selectedVariant.price.toDouble();

    return Container(
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.sheetTop,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DragHandle(color: ds.divider),
          _SheetHeader(
            product: widget.product,
            onClose: () => Navigator.of(context).pop(),
          ),
          Divider(height: 1, color: ds.divider),

          // Scrollable addon groups
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: DsSpace.lg),
              child: ProductAddonsSection(
                groups: widget.selectedVariant.addonGroups,
                selections: _selections,
                errors: _errors,
                shakeSeed: _shakeSeed,
                onChanged: _onChanged,
              ),
            ),
          ),

          // Footer: live total + Add button
          Container(
            decoration: BoxDecoration(
              color: ds.surface,
              border: Border(top: BorderSide(color: ds.divider)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.md),
                child: Row(
                  children: [
                    Expanded(
                      child: PriceRowWidget(
                        originalPrice: variantOrig + _addonsTotal,
                        salePrice: variantSale + _addonsTotal,
                      ),
                    ),
                    const SizedBox(width: DsSpace.md),
                    SizedBox(
                      width: 148,
                      child: CustomButton(
                        onPressed: _onAddPressed,
                        child: Text(
                          l10n.add,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  final Color color;
  const _DragHandle({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: DsSpace.sm, bottom: DsSpace.xs),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: color,
        borderRadius: DsRadius.pillAll,
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final ProductData product;
  final VoidCallback onClose;

  const _SheetHeader({
    required this.product,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(DsSpace.lg, DsSpace.xs, DsSpace.xs, DsSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: DsRadius.tileAll,
            child: Container(
              width: 52,
              height: 52,
              color: ds.isDark ? ds.surfaceMuted : ds.bg,
              child: CustomImageContainer(
                imagePath: product.mainImage,
                height: 52,
                width: 52,
              ),
            ),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DsText.cardTitle(ds),
                ),
                const SizedBox(height: 2),
                Text(l10n.customisable, style: DsText.caption(ds)),
              ],
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onClose,
            icon: Icon(Icons.close_rounded, color: ds.textStrong),
            constraints: const BoxConstraints(minWidth: DsSize.tapTarget, minHeight: DsSize.tapTarget),
          ),
        ],
      ),
    );
  }
}
