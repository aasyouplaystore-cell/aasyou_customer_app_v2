// Shopping atoms of the customer redesign (docs/CUSTOMER-APP-REDESIGN-2026-12.md, "New components"):
// price block, discount tag, add / quantity stepper, rating, ETA chip and the product / store picture with a
// monogram fallback. They only draw; callers keep the cart logic (blocs, repos) exactly as before and pass
// already formatted money strings (PriceUtils.formatPrice / AppHelpers.currency).
import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:flutter/material.dart';

/// Size of a [DsPriceBlock].
enum DsPriceSize {
  /// Product cards and rows: price 15, MRP 12.
  sm,

  /// Cart rows, sheets: price 16, MRP 13.
  md,

  /// Product details: price 24, MRP 15.
  lg,
}

/// Price · struck-through MRP · "% off" (Blinkit / Zepto price row). Read by screen readers as one line,
/// "Price ₹265, MRP ₹285, 7% off".
///
/// ```dart
/// DsPriceBlock(price: '₹265', mrp: '₹285', percentOff: 7)
/// DsPriceBlock(price: '₹56')                                  // no discount: price only
/// DsPriceBlock(price: '₹265', mrp: '₹285', percentOff: 7, size: DsPriceSize.lg, stacked: false)
/// ```
/// [mrp] and [percentOff] are shown only when [percentOff] > 0 (pass `PriceUtils.calculateDiscountPercentage`).
class DsPriceBlock extends StatelessWidget {
  const DsPriceBlock({
    super.key,
    required this.price,
    this.mrp,
    this.percentOff = 0,
    this.size = DsPriceSize.sm,
    this.stacked = false,
    this.showPercent = true,
  });

  final String price;
  final String? mrp;
  final int percentOff;
  final DsPriceSize size;

  /// MRP under the price (narrow cards) instead of beside it.
  final bool stacked;

  /// Hide the "% off" text when a [DsDiscountTag] already shows it on the card.
  final bool showPercent;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    final hasMrp = mrp != null && mrp!.isNotEmpty && percentOff > 0;
    final (priceSize, mrpSize) = switch (size) {
      DsPriceSize.sm => (15.0, 12.0),
      DsPriceSize.md => (16.0, 13.0),
      DsPriceSize.lg => (24.0, 15.0),
    };
    final priceText = Text(
      price,
      maxLines: 1,
      style: TextStyle(fontSize: priceSize, fontWeight: FontWeight.w700, color: ds.textStrong, height: 1.2),
    );
    final mrpText = hasMrp
        ? Text(
            mrp!,
            maxLines: 1,
            style: TextStyle(
              fontSize: mrpSize,
              color: ds.textMuted,
              height: 1.2,
              decoration: TextDecoration.lineThrough,
              decorationColor: ds.textMuted,
            ),
          )
        : null;
    final offText = hasMrp && showPercent
        ? Text(
            l10n.dsPercentOff(percentOff),
            maxLines: 1,
            style: TextStyle(fontSize: mrpSize, fontWeight: FontWeight.w700, color: ds.success, height: 1.2),
          )
        : null;

    final label = [
      hasMrp ? l10n.dsPriceA11y(price, mrp!) : price,
      if (hasMrp) l10n.dsPercentOff(percentOff),
    ].join(', ');

    final Widget body;
    if (stacked) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          priceText,
          if (mrpText != null) Wrap(spacing: DsSpace.xs, children: [mrpText, if (offText != null) offText]),
        ],
      );
    } else {
      body = Wrap(
        spacing: DsSpace.sm - 2,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [priceText, if (mrpText != null) mrpText, if (offText != null) offText],
      );
    }
    return Semantics(label: label, excludeSemantics: true, child: body);
  }
}

/// Small corner tag "7% off" on a product picture (white on the success fill, 5:1).
class DsDiscountTag extends StatelessWidget {
  const DsDiscountTag({super.key, required this.percentOff});

  final int percentOff;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    if (percentOff <= 0) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(color: ds.successFill, borderRadius: BorderRadius.circular(6)),
        child: Text(
          context.l10n.dsPercentOff(percentOff),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white, height: 1.1),
        ),
      ),
    );
  }
}

/// The add-to-cart control: an outlined "Add" pill while the item is not in the cart, a filled brand
/// "− 2 +" stepper once it is. Visual pill 36dp tall; every tap area is 48 x 48dp.
///
/// ```dart
/// DsCartStepper(
///   quantity: qtyInCart,
///   productName: product.title,
///   onAdd: () => addToCart(product),          // same handlers the old card called
///   onIncrement: () => updateQty(qty + 1),
///   onDecrement: () => qty == 1 ? remove() : updateQty(qty - 1),
/// )
/// ```
/// [enabled] false (out of stock, store closed) shows a disabled "Add". [loading] keeps the current look
/// but ignores taps (a cart request is in flight). [optionsLabel] ("2 options") goes under "Add" (inside the pill) for
/// products that open a variant sheet.
class DsCartStepper extends StatelessWidget {
  const DsCartStepper({
    super.key,
    required this.quantity,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
    this.productName,
    this.enabled = true,
    this.loading = false,
    this.canIncrement = true,
    this.optionsLabel,
    this.addLabel,
  });

  final int quantity;
  final VoidCallback? onAdd;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  /// Names the buttons for screen readers ("Add Tata Salt to cart").
  final String? productName;
  final bool enabled;
  final bool loading;

  /// False at the max quantity / stock limit: "+" is disabled.
  final bool canIncrement;
  final String? optionsLabel;

  /// Replaces "Add" (e.g. "Notify").
  final String? addLabel;

  /// Width of the "Add" state and of the stepper (incl. the 48dp tap areas).
  static const double addWidth = 84;
  static const double stepperWidth = 120;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    if (quantity <= 0) {
      final active = enabled && onAdd != null;
      // Narrow places (3-column grids) get a narrower pill.
      return LayoutBuilder(builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite ? (constraints.maxWidth * 0.72).clamp(64.0, addWidth) : addWidth;
        return Semantics(
          container: true,
          button: true,
          enabled: active,
          label: [
            productName != null ? l10n.dsAddToCart(productName!) : (addLabel ?? l10n.add),
            if (optionsLabel != null) optionsLabel!,
          ].join(', '),
          onTap: active && !loading ? onAdd : null,
          excludeSemantics: true,
          child: SizedBox(
            width: w,
            height: DsSize.tapTarget,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: active && !loading ? onAdd : null,
                borderRadius: DsRadius.pillAll,
                child: Center(
                  child: Container(
                    width: w - 8,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ds.surface,
                      borderRadius: DsRadius.pillAll,
                      border: Border.all(color: active ? ds.brandText : ds.divider, width: 1.5),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          addLabel ?? l10n.add,
                          style: TextStyle(
                            fontSize: optionsLabel == null ? 14 : 13,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                            color: active ? ds.brandText : ds.textMuted,
                          ),
                        ),
                        // "2 options" inside the pill, so the control keeps one 48dp footprint on a card corner.
                        if (optionsLabel != null)
                          Text(
                            optionsLabel!,
                            style: TextStyle(fontSize: 9.5, height: 1.1, color: active ? ds.brandText : ds.textMuted),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      });
    }

    Widget button(IconData icon, String tooltip, VoidCallback? onTap, double width) => Tooltip(
          message: tooltip,
          excludeFromSemantics: true,
          child: Semantics(
            container: true,
            button: true,
            enabled: onTap != null && !loading,
            label: productName == null ? tooltip : '$tooltip, $productName',
            onTap: onTap != null && !loading ? onTap : null,
            excludeSemantics: true,
            child: SizedBox(
              width: width,
              height: DsSize.tapTarget,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: loading ? null : onTap,
                  customBorder: const CircleBorder(),
                  child: Icon(icon, size: 18, color: ds.onBrand.withValues(alpha: onTap == null ? 0.6 : 1)),
                ),
              ),
            ),
          ),
        );

    // Narrow places (3-column grids) get a narrower stepper: the buttons shrink to fit, never below 36dp
    // wide (still 48dp tall; WCAG 2.5.8 asks 24).
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth.isFinite ? constraints.maxWidth.clamp(80.0, stepperWidth) : stepperWidth;
      final buttonWidth = ((width - 20) / 2).clamp(30.0, 48.0);
      return SizedBox(
        width: width,
        height: DsSize.tapTarget,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The visual pill (36dp) under the 48dp tap areas.
            Container(
              width: width - 12,
              height: 36,
              decoration: BoxDecoration(color: ds.brand, borderRadius: DsRadius.pillAll),
            ),
            Row(
              children: [
                button(Icons.remove_rounded, l10n.a11yDecreaseQuantity, enabled ? onDecrement : null, buttonWidth),
                Expanded(
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    label: l10n.dsInCart(quantity),
                    excludeSemantics: true,
                    child: loading
                        ? Center(
                            child: SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: ds.onBrand),
                            ),
                          )
                        : Text(
                            '$quantity',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ds.onBrand),
                          ),
                  ),
                ),
                button(Icons.add_rounded, l10n.a11yIncreaseQuantity, enabled && canIncrement ? onIncrement : null,
                    buttonWidth),
              ],
            ),
          ],
        ),
      );
    });
  }
}

/// Shop pages distinguish an unrated shop or product from a zero-star score.
class DsUnrated extends StatelessWidget {
  const DsUnrated({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_outline_rounded, size: 15, color: ds.textMuted),
          const SizedBox(width: 3),
          Text(context.l10n.noRatingsYet, style: DsText.caption(ds)),
        ],
      ),
    );
  }
}

/// Rating: amber star + "4.6" (+ "(1,284)") inline, or a green "4.6 ★" pill for stores (Swiggy style).
class DsRating extends StatelessWidget {
  const DsRating({super.key, required this.rating, this.count, this.pill = false});

  final double rating;

  /// Number of ratings, shown as "(1,284)" when given.
  final String? count;

  /// Green filled pill (stores) instead of the inline star (products).
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final value = rating.toStringAsFixed(1);
    final label = context.l10n.dsRatingA11y(value);
    if (pill) {
      return Semantics(
        label: label,
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: ds.successFill, borderRadius: BorderRadius.circular(6)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(width: 2),
              const Icon(Icons.star_rounded, size: 12, color: Colors.white),
            ],
          ),
        ),
      );
    }
    return Semantics(
      label: count == null ? label : '$label, $count',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 14, color: ds.isDark ? ds.warning : const Color(0xFFF59E0B)),
          const SizedBox(width: 2),
          Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ds.text)),
          if (count != null) ...[
            const SizedBox(width: 3),
            Text('($count)', style: DsText.caption(ds)),
          ],
        ],
      ),
    );
  }
}

/// Small "⚡ 12 min" delivery-time chip (quiet fill, strong text).
class DsEtaChip extends StatelessWidget {
  const DsEtaChip({super.key, required this.label, this.icon = Icons.bolt_rounded});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: ds.surfaceMuted, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(child: Icon(icon, size: 12, color: ds.textStrong)),
          const SizedBox(width: 2),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ds.textStrong, height: 1.2)),
        ],
      ),
    );
  }
}

/// True for the stock "no photo" pictures the server hands out (e.g. `/assets/images/product-placeholder.jpg`)
/// when an item has no image of its own.
bool isServerPlaceholderImage(String url) {
  final u = url.toLowerCase();
  return u.contains('/assets/images/') && u.contains('placeholder');
}

/// Product / store / category picture on a soft tile. Network or asset path through the app's
/// CustomImageContainer (cached, never edge-cropped by default); an empty path or a failed load shows a
/// monogram in a stable tint (DsTileTints) instead of a broken-image icon.
class DsNetImage extends StatelessWidget {
  const DsNetImage({
    super.key,
    required this.path,
    required this.fallbackText,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.borderRadius = DsRadius.tileAll,
    this.background,
    this.padding = EdgeInsets.zero,
    this.memCacheWidth,
  });

  final String? path;

  /// Name the monogram is taken from (first letter) and its tint is picked by.
  final String fallbackText;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;

  /// Tile colour behind a transparent picture; defaults to the quiet neutral fill.
  final Color? background;
  final EdgeInsetsGeometry padding;
  final int? memCacheWidth;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final monogram = _Monogram(text: fallbackText);
    final raw = path?.trim() ?? '';
    // #208: a product without a photo comes back as the server's grey stock picture
    // (assets/images/product-placeholder.jpg); draw the name tile instead of that big grey landscape.
    final p = isServerPlaceholderImage(raw) ? '' : raw;
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: width,
        height: height,
        color: background ?? (ds.isDark ? ds.surfaceMuted : ds.bg),
        padding: padding,
        child: p.isEmpty
            ? monogram
            : CustomImageContainer(
                imagePath: p,
                width: width,
                height: height,
                fit: fit,
                memCacheWidth: memCacheWidth,
                placeholder: const SizedBox.shrink(),
                errorWidget: monogram,
              ),
      ),
    );
  }
}

class _Monogram extends StatelessWidget {
  const _Monogram({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final (bg, ink) = DsTileTints.forTitle(ds, text);
    final letter = text.trim().isEmpty ? '?' : text.trim().characters.first.toUpperCase();
    return ExcludeSemantics(
      child: Container(
        color: bg,
        alignment: Alignment.center,
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(letter, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: ink)),
          ),
        ),
      ),
    );
  }
}
