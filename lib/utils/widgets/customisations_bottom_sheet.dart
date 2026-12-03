import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_event.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_state.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/model/user_cart_model/user_cart.dart';
import 'package:aasyou/screens/cart_page/bloc/get_user_cart/get_user_cart_bloc.dart';
import 'package:aasyou/screens/cart_page/model/get_cart_model.dart';
import 'package:aasyou/screens/cart_page/widgets/addon_edit_bottom_sheet.dart';
import 'package:aasyou/services/user_cart/cart_validation.dart';
import 'package:aasyou/utils/widgets/custom_button.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/product_indicator.dart';


Future<void> showCustomisationsBottomSheet({
  required BuildContext context,
  required int productId,
  required int storeId,
  required String productName,
  required String productSlug,
  required String productImage,
  required int quantityStepSize,
  required int minQty,
  required int totalAllowedQuantity,
  required bool isStoreOpen,
  String? indicator,
  required VoidCallback onAddNewCustomisation,
  int? addressId,
  String? promoCode,
  bool? rushDelivery,
  bool? useWallet,
}) {

  final BuildContext parentContext = context;
  final CartBloc parentCartBloc = context.read<CartBloc>();

  // Tablet: the same body in a centred dialog (lib/widgets/ds/ds_sheet.dart); phones keep the sheet.
  if (dsSheetAsDialog(context)) {
    return showDsDialogSheet<void>(
      context,
      useRootNavigator: true,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (_) => _CustomisationsSheetBody(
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
        parentContext: parentContext,
        parentCartBloc: parentCartBloc,
        onAddNewCustomisation: onAddNewCustomisation,
        addressId: addressId,
        promoCode: promoCode,
        rushDelivery: rushDelivery,
        useWallet: useWallet,
      ),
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
    builder: (_) {
      return _CustomisationsSheetBody(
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
        parentContext: parentContext,
        parentCartBloc: parentCartBloc,
        onAddNewCustomisation: onAddNewCustomisation,
        addressId: addressId,
        promoCode: promoCode,
        rushDelivery: rushDelivery,
        useWallet: useWallet,
      );
    },
  );
}

class _CustomisationsSheetBody extends StatefulWidget {
  final int productId;
  final int storeId;
  final String productName;
  final String productSlug;
  final String productImage;
  final int quantityStepSize;
  final int minQty;
  final int totalAllowedQuantity;
  final bool isStoreOpen;
  final String? indicator;
  final BuildContext parentContext;
  final CartBloc parentCartBloc;
  final VoidCallback onAddNewCustomisation;
  final int? addressId;
  final String? promoCode;
  final bool? rushDelivery;
  final bool? useWallet;

  const _CustomisationsSheetBody({
    required this.productId,
    required this.storeId,
    required this.productName,
    required this.productSlug,
    required this.productImage,
    required this.quantityStepSize,
    required this.minQty,
    required this.totalAllowedQuantity,
    required this.isStoreOpen,
    required this.indicator,
    required this.parentContext,
    required this.parentCartBloc,
    required this.onAddNewCustomisation,
    required this.addressId,
    required this.promoCode,
    required this.rushDelivery,
    required this.useWallet,
  });

  @override
  State<_CustomisationsSheetBody> createState() =>
      _CustomisationsSheetBodyState();
}

class _CustomisationsSheetBodyState extends State<_CustomisationsSheetBody> {
  final Map<String, int> _drafts = <String, int>{};
  final Map<String, int> _originals = <String, int>{};
  final Map<String, UserCart> _originalRows = <String, UserCart>{};

  void _seedMissing(List<UserCart> rows) {
    for (final r in rows) {
      _originals.putIfAbsent(r.cartKey, () => r.quantity);
      _originalRows.putIfAbsent(r.cartKey, () => r);
    }
  }

  int _displayedQty(UserCart row) => _drafts[row.cartKey] ?? row.quantity;

  bool get _hasChanges {
    if (_drafts.isEmpty) return false;
    for (final e in _drafts.entries) {
      final orig = _originals[e.key];
      if (orig == null) continue;
      if (e.value != orig) return true;
    }
    return false;
  }

  List<UserCart> _rowsForProduct(CartState state) {
    if (state is! CartLoaded) return const <UserCart>[];
    final rows = state.items.where((row) {
      return int.tryParse(row.productId) == widget.productId &&
          int.tryParse(row.vendorId) == widget.storeId;
    }).toList();
    rows.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return rows;
  }

  // ---- Row actions (draft-only, no Bloc dispatch yet) --------------------

  /// Running total quantity across every seen row for this product.
  int _totalQtyAcrossRows() {
    int total = 0;
    for (final cartKey in _originals.keys) {
      final int effective =
          _drafts[cartKey] ?? _originals[cartKey] ?? 0;
      total += effective;
    }
    return total;
  }

  void _onIncrement(UserCart row) {
    HapticFeedback.lightImpact();
    final int current = _displayedQty(row);
    final int next = current + widget.quantityStepSize;

    // Product-wide cap check first: sum of effective qtys across all
    if (widget.totalAllowedQuantity > 0 &&
        _totalQtyAcrossRows() + widget.quantityStepSize >
            widget.totalAllowedQuantity) {
      ToastManager.show(
        context: context,
        message: AppLocalizations.of(context)!
            .maximumQuantityAllowed(widget.totalAllowedQuantity),
        type: ToastType.error,
      );
      return;
    }

    // Per-row validation (min order qty, stock, store-open) on the
    final error = CartValidation.validateProductAddToCart(
      context: context,
      requestedQuantity: next,
      minQty: widget.minQty,
      maxQty: widget.totalAllowedQuantity,
      stock: row.isOutOfStock ? 0 : widget.totalAllowedQuantity,
      isStoreOpen: widget.isStoreOpen,
    );
    if (error != null) {
      ToastManager.show(
        context: context,
        message: error,
        type: ToastType.error,
      );
      return;
    }

    setState(() => _drafts[row.cartKey] = next);
  }

  void _onDecrement(UserCart row) {
    HapticFeedback.lightImpact();
    final int current = _displayedQty(row);
    if (current <= 0) return;
    final int candidateNext = current - widget.quantityStepSize;

    // Minimum-order-qty guard: decrementing below the product's
    final int next;
    if (candidateNext <= 0) {
      next = 0;
    } else if (widget.minQty > 0 && candidateNext < widget.minQty) {
      next = 0;
    } else {
      next = candidateNext;
    }

    setState(() => _drafts[row.cartKey] = next);
  }


  void _onConfirm() {
    for (final e in _drafts.entries) {
      final orig = _originals[e.key];
      if (orig == null || e.value == orig) continue;
      final row = _originalRows[e.key];
      if (row == null) continue;

      if (e.value <= 0) {
        widget.parentCartBloc.add(RemoveFromCart(
          cartKey: e.key,
          context: widget.parentContext,
          addressId: widget.addressId,
          promoCode: widget.promoCode,
          rushDelivery: widget.rushDelivery,
          useWallet: widget.useWallet,
          isFromCartPage: false,
        ));
      } else {
        widget.parentCartBloc.add(UpdateCartQty(
          cartKey: e.key,
          quantity: e.value,
          cartItemId: row.serverCartItemId,
          context: widget.parentContext,
          addressId: widget.addressId,
          promoCode: widget.promoCode,
          rushDelivery: widget.rushDelivery,
          useWallet: widget.useWallet,
          isFromCartPage: false,
        ));
      }
    }
    Navigator.of(context).pop();
  }

  void _onEditRow(UserCart row) {

    final CartItem? serverItem = _lookupServerCartItem(row);
    if (serverItem == null) {
      ToastManager.show(
        context: context,
        message: AppLocalizations.of(context)?.addOnsLoadError ??
            'Could not load add-ons',
        type: ToastType.error,
      );
      return;
    }

    // If the user has pending qty drafts, commit them first so they
    if (_hasChanges) {
      _onConfirm();
    } else {
      Navigator.of(context).pop();
    }

    showAddonEditBottomSheet(
      context: widget.parentContext,
      cartItem: serverItem,
      addressId: widget.addressId,
      promoCode: widget.promoCode,
      rushDelivery: widget.rushDelivery,
      useWallet: widget.useWallet,
    );
  }

  /// Finds the server-side [CartItem] whose derived cartKey matches.
  CartItem? _lookupServerCartItem(UserCart row) {
    final state = context.read<GetUserCartBloc>().state;
    List<CartItem> allItems = const [];
    if (state is GetUserCartLoaded) {
      allItems = state.cartData
          .expand((m) => m.data?.items ?? const <CartItem>[])
          .toList();
    } else if (state is GetUserCartUpdating) {
      allItems = state.cartData
          .expand((m) => m.data?.items ?? const <CartItem>[])
          .toList();
    }
    if (allItems.isEmpty) return null;

    for (final item in allItems) {
      if (_cartKeyForServerItem(item) == row.cartKey) return item;
    }
    return null;
  }

  /// Mirrors [UserCart.cartKey] for a server [CartItem].
  String _cartKeyForServerItem(CartItem item) {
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

  // ---- Build -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.sheetTop,
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: DsSpace.sm),
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: ds.divider, borderRadius: DsRadius.pillAll),
            ),
          ),
          _buildHeader(context, l10n, ds),
          Divider(height: 1, color: ds.divider),
          Flexible(
            child: BlocBuilder<CartBloc, CartState>(
              builder: (blocContext, state) {
                final rows = _rowsForProduct(state);
                // Safe to call inside builder: putIfAbsent is
                _seedMissing(rows);
                if (rows.isEmpty) {
                  return const SizedBox.shrink();
                }
                return _buildCustomisationsCard(context, l10n, ds, rows);
              },
            ),
          ),
          _buildStickyConfirm(context, l10n, ds),
          SafeArea(top: false, child: SizedBox(height: _hasChanges ? 0 : DsSpace.sm)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations? l10n, DsPalette ds) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(DsSpace.lg, DsSpace.sm, DsSpace.xs, DsSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DsText.caption(ds),
                ),
                const SizedBox(height: 2),
                Semantics(
                  header: true,
                  child: Text(
                    l10n?.yourCustomisations ?? 'Your Customisations',
                    style: DsText.sectionTitle(ds),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n?.close ?? 'Close',
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.close_rounded, color: ds.textStrong),
            constraints: const BoxConstraints(minWidth: DsSize.tapTarget, minHeight: DsSize.tapTarget),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomisationsCard(
    BuildContext context,
    AppLocalizations? l10n,
    DsPalette ds,
    List<UserCart> rows,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.sm),
      child: Container(
        decoration: BoxDecoration(
          color: ds.surface,
          borderRadius: DsRadius.cardAll,
          border: Border.all(color: ds.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: ds.divider,
                    indent: DsSpace.lg,
                    endIndent: DsSpace.lg,
                  ),
                _buildCustomisationRow(context, l10n, ds, rows[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomisationRow(
    BuildContext context,
    AppLocalizations? l10n,
    DsPalette ds,
    UserCart row,
  ) {
    // Per-row unit price includes addon subtotal so the number shown
    final double unitPrice = row.price + row.addonsTotal;
    final String formattedPrice =
        '${AppHelpers.currency}${formatPrice(unitPrice, locale: AppHelpers.defaultLocalCurrency)}';
    final int displayedQty = _displayedQty(row);
    final bool willRemove = displayedQty <= 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.indicator == 'veg' || widget.indicator == 'non_veg')
                Padding(
                  padding: const EdgeInsets.only(top: 2, right: DsSpace.sm),
                  child: productIndicator(widget.indicator!),
                ),
              Expanded(
                child: Text(
                  row.variantName.isNotEmpty ? row.variantName : row.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: willRemove ? ds.textMuted : ds.textStrong,
                    height: 1.3,
                    decoration: willRemove ? TextDecoration.lineThrough : null,
                    decorationColor: ds.textMuted,
                  ),
                ),
              ),
              _buildEditButton(context, l10n, ds, row),
            ],
          ),
          const SizedBox(height: DsSpace.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                formattedPrice,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: willRemove ? ds.textMuted : ds.textStrong,
                  decoration: willRemove ? TextDecoration.lineThrough : null,
                  decorationColor: ds.textMuted,
                ),
              ),
              const Spacer(),
              _buildRowStepper(context, ds, row, displayedQty),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEditButton(
    BuildContext context,
    AppLocalizations? l10n,
    DsPalette ds,
    UserCart row,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _onEditRow(row),
        borderRadius: DsRadius.pillAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.tapTarget - 8, minWidth: DsSize.tapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(l10n?.edit ?? 'Edit', style: DsText.link(ds)),
                Icon(Icons.chevron_right_rounded, size: 18, color: ds.brandText),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRowStepper(
      BuildContext context, DsPalette ds, UserCart row, int displayedQty) {
    final bool canDecrement = displayedQty > 0;
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: ds.brand,
        borderRadius: DsRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperIconButton(
            icon: Icons.remove_rounded,
            enabled: canDecrement,
            onTap: () => _onDecrement(row),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: Text(
              displayedQty.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ds.onBrand,
              ),
            ),
          ),
          _StepperIconButton(
            icon: Icons.add_rounded,
            enabled: true,
            onTap: () => _onIncrement(row),
          ),
        ],
      ),
    );
  }

  /// Sticky Confirm CTA at the bottom of the sheet.
  Widget _buildStickyConfirm(
      BuildContext context, AppLocalizations? l10n, DsPalette ds) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: _hasChanges
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.md),
              decoration: BoxDecoration(
                color: ds.surface,
                border: Border(top: BorderSide(color: ds.divider)),
              ),
              child: SafeArea(
                top: false,
                child: CustomButton(
                  onPressed: _onConfirm,
                  child: Text(
                    l10n?.confirm ?? 'Confirm',
                    // CROSS-REVIEW-2 #1: inherit CustomButton's white label.
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            )
          : const SizedBox(width: double.infinity, height: 0),
    );
  }
}

class _StepperIconButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepperIconButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    // customer-app-06: give the +/- stepper an accessible name and role.
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: icon == Icons.add_rounded
          ? l10n?.a11yIncreaseQuantity
          : l10n?.a11yDecreaseQuantity,
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: InkWell(
        onTap: enabled ? onTap : null,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: DsSize.tapTarget - 4,
          height: DsSize.tapTarget - 8,
          child: Icon(
            icon,
            size: 20,
            color: ds.onBrand.withValues(alpha: enabled ? 1 : 0.55),
          ),
        ),
      ),
    );
  }
}
