import 'package:flutter/material.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/utils/widgets/price_utils.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../../utils/widgets/custom_image_container.dart';
import '../../../utils/widgets/dominant_colors.dart';

class ProductVariantSelector extends StatelessWidget {
  final String label;
  final String attributeSlug;
  final String variantType;
  final SwatchValues? selectedValue;
  final ValueChanged<SwatchValues> onSelected;
  final List<SwatchValues> productAttributes;
  final List<ProductVariants> variants;

  const ProductVariantSelector({
    super.key,
    required this.label,
    required this.attributeSlug,
    required this.variantType,
    required this.selectedValue,
    required this.onSelected,
    required this.productAttributes,
    required this.variants,
    this.selectedBySlug = const {},
  });

  /// What the customer has picked on EVERY axis, keyed by attribute slug.
  /// Needed because a price belongs to a full combination, not to one value.
  final Map<String, String> selectedBySlug;

  /// The variant this option's price and photo should come from.
  /// Public so the cross-axis pricing rule can be pinned in a unit test.
  ///
  /// Matching on this axis alone returns whichever variant happens to be first
  /// in the list, so on a colour+storage product every Storage chip showed the
  /// FIRST colour's price — the customer read one number and was charged
  /// another. Honour the other axes' current selections first, and only fall
  /// back to a same-axis match when the customer has not chosen there yet (or
  /// that combination does not exist).
  ProductVariants? variantForSwatch(SwatchValues swatch) {
    final String wanted = swatch.value.toString().toLowerCase().trim();

    bool matchesThisAxis(ProductVariants v) =>
        v.attributes[attributeSlug]?.toString().toLowerCase().trim() == wanted;

    bool matchesOtherAxes(ProductVariants v) {
      for (final entry in selectedBySlug.entries) {
        if (entry.key == attributeSlug) continue;
        final actual = v.attributes[entry.key]?.toString().toLowerCase().trim();
        if (actual != entry.value.toLowerCase().trim()) return false;
      }
      return true;
    }

    for (final v in variants) {
      if (matchesThisAxis(v) && matchesOtherAxes(v)) return v;
    }
    for (final v in variants) {
      if (matchesThisAxis(v)) return v;
    }
    return null;
  }

  /// Whether an option can show art on its card: the matched variant's own
  /// photo, or an image-URL swatch.
  bool _hasArt(SwatchValues sw) =>
      (variantForSwatch(sw)?.image.isNotEmpty ?? false) ||
      sw.swatch.startsWith('http');

  /// True when this attribute is the product's only option (every variant is
  /// keyed on it alone), e.g. a "Type" with Type_1 / Type_2. Each option is then
  /// exactly one variant, so its photo is the right card art whatever the
  /// attribute is called (client, 23 Nov: "Type" chips showed no photos).
  bool get isOnlyAxis =>
      variants.isNotEmpty &&
      variants.every((v) =>
          v.attributes.isNotEmpty &&
          v.attributes.keys.every((k) => k == attributeSlug));

  @override
  Widget build(BuildContext context) {
    // Photo cards when the attribute is colour-typed, OR when it is merely
    // NAMED colour and at least one option has art. Sellers routinely create
    // "Colour" as a plain text attribute (the type dropdown means nothing to
    // them), and with the old strict check their uploaded variant photos never
    // reached the selector — the exact complaint behind this redesign. The
    // name guard keeps Size/RAM chips as chips on colour+size products.
    final looksLikeColour = variantType == 'color' ||
        label.toLowerCase().contains('color') ||
        label.toLowerCase().contains('colour') ||
        attributeSlug.toLowerCase().contains('color') ||
        attributeSlug.toLowerCase().contains('colour') ||
        label.contains('रंग');
    final isColor = (looksLikeColour &&
            (variantType == 'color' || productAttributes.any(_hasArt))) ||
        (isOnlyAxis &&
            productAttributes
                .any((sw) => variantForSwatch(sw)?.image.isNotEmpty ?? false));

    final ds = context.ds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(label, style: DsText.cardTitle(ds)),
        ),
        const SizedBox(height: DsSpace.md),
        isColor ? _buildColorSwatches(context) : _buildTextVariantCards(context),
      ],
    );
  }

  /// One spoken line per option: "5 kg, ₹265, 7% off, Out of stock".
  String _optionLabel(
    AppLocalizations l10n,
    String name,
    String displayPrice,
    int discountPct,
    bool isOutOfStock,
  ) =>
      [
        name,
        if (displayPrice.isNotEmpty) displayPrice,
        if (discountPct > 0) l10n.dsPercentOff(discountPct),
        if (isOutOfStock) l10n.outOfStock,
      ].join(', ');

  /// Colour options as photo cards (owner ask, 2026-08-10, from the client's
  /// Amazon screenshots): each colour shows ITS VARIANT'S photo with the
  /// colour name and price under it, instead of a bare 35px colour circle.
  ///
  /// The card art, in order: the matched variant's own image, else the
  /// attribute's swatch when it is an image URL (master-catalog swatches are),
  /// else a block of the swatch colour — so products whose sellers never
  /// uploaded variant photos still get a sensible card.
  Widget _buildColorSwatches(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    final double cardW = isTablet(context) ? 120 : 92;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: productAttributes.map((currentValue) {
          final isSelected = selectedValue == currentValue;
          final color = getColorFromHex(currentValue.swatch);
          final matchedVariant = variantForSwatch(currentValue);
          final isOutOfStock =
              matchedVariant != null && matchedVariant.stock <= 0;

          final String art = (matchedVariant?.image.isNotEmpty ?? false)
              ? matchedVariant!.image
              : (currentValue.swatch.startsWith('http')
                  ? currentValue.swatch
                  : '');

          final double? price = matchedVariant?.price.toDouble();
          final double? salePrice = matchedVariant?.specialPrice.toDouble();
          final bool hasDiscount = price != null &&
              salePrice != null &&
              PriceUtils.hasDiscount(price, salePrice);
          final int discountPct = hasDiscount
              ? PriceUtils.calculateDiscountPercentage(price, salePrice)
              : 0;
          final String displayPrice = salePrice != null && salePrice > 0
              ? PriceUtils.formatPrice(salePrice)
              : (price != null && price > 0
                  ? PriceUtils.formatPrice(price)
                  : '');

          return Padding(
            padding: const EdgeInsetsDirectional.only(end: DsSpace.md),
            child: Semantics(
              button: true,
              selected: isSelected,
              enabled: !isOutOfStock,
              label: _optionLabel(l10n, currentValue.value, displayPrice,
                  discountPct, isOutOfStock),
              excludeSemantics: true,
              onTap: isOutOfStock ? null : () => onSelected(currentValue),
              child: GestureDetector(
                onTap: isOutOfStock ? null : () => onSelected(currentValue),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: cardW,
                  padding: const EdgeInsets.all(DsSpace.sm - 2),
                  decoration: BoxDecoration(
                    color: isSelected ? ds.brandSoft : ds.surface,
                    borderRadius: DsRadius.cardAll,
                    border: Border.all(
                      color: isSelected ? ds.brandText : ds.divider,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Opacity(
                    opacity: isOutOfStock ? 0.5 : 1.0,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: DsRadius.tileAll,
                          child: SizedBox(
                            width: cardW,
                            height: cardW - 14,
                            child: art.isNotEmpty
                                ? ColoredBox(
                                    color: ds.isDark ? ds.surfaceMuted : ds.bg,
                                    child: CustomImageContainer(
                                      imagePath: art,
                                      fit: BoxFit.contain,
                                      memCacheWidth: 300,
                                    ),
                                  )
                                : Container(
                                    color: color ?? ds.surfaceMuted,
                                    child: color == null
                                        ? Icon(Icons.image_outlined,
                                            size: 24, color: ds.textMuted)
                                        : null,
                                  ),
                          ),
                        ),
                        const SizedBox(height: DsSpace.sm - 2),
                        Text(
                          currentValue.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w600,
                            color: isSelected ? ds.onBrandSoft : ds.textStrong,
                          ),
                        ),
                        if (displayPrice.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            displayPrice,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ds.textStrong,
                            ),
                          ),
                          if (hasDiscount)
                            Text(
                              PriceUtils.formatPrice(price),
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 11,
                                color: ds.textMuted,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: ds.textMuted,
                              ),
                            ),
                        ],
                        if (isOutOfStock) ...[
                          const SizedBox(height: 2),
                          Text(
                            l10n.outOfStock,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: ds.error,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTextVariantCards(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;

    return Wrap(
      spacing: DsSpace.sm + 2,
      runSpacing: DsSpace.sm + 2,
      children: productAttributes.map((currentValue) {
        final isSelected = selectedValue == currentValue;
        final matchedVariant = variantForSwatch(currentValue);
        final isOutOfStock =
            matchedVariant != null && matchedVariant.stock <= 0;

        final double? price = matchedVariant?.price.toDouble();
        final double? salePrice = matchedVariant?.specialPrice.toDouble();
        final bool hasDiscount = price != null &&
            salePrice != null &&
            PriceUtils.hasDiscount(price, salePrice);
        final int discountPct = hasDiscount
            ? PriceUtils.calculateDiscountPercentage(price, salePrice)
            : 0;
        final String displayPrice = salePrice != null && salePrice > 0
            ? PriceUtils.formatPrice(salePrice)
            : (price != null ? PriceUtils.formatPrice(price) : '');
        final bool active = isSelected && !isOutOfStock;

        return Semantics(
          button: true,
          selected: isSelected,
          enabled: !isOutOfStock,
          label: _optionLabel(
              l10n, currentValue.value, displayPrice, discountPct, isOutOfStock),
          excludeSemantics: true,
          onTap: isOutOfStock ? null : () => onSelected(currentValue),
          child: GestureDetector(
            onTap: isOutOfStock ? null : () => onSelected(currentValue),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              constraints: const BoxConstraints(
                  minWidth: 88, minHeight: DsSize.tapTarget),
              padding: const EdgeInsets.symmetric(
                  horizontal: DsSpace.md, vertical: DsSpace.sm),
              decoration: BoxDecoration(
                color: isOutOfStock
                    ? ds.surfaceMuted
                    : isSelected
                        ? ds.brandSoft
                        : ds.surface,
                borderRadius: DsRadius.inputAll,
                border: Border.all(
                  color: active ? ds.brandText : ds.divider,
                  width: active ? 2 : 1,
                ),
              ),
              child: Opacity(
                opacity: isOutOfStock ? 0.6 : 1.0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      currentValue.value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: active ? ds.onBrandSoft : ds.textStrong,
                      ),
                    ),
                    if (displayPrice.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        displayPrice,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: ds.textStrong,
                        ),
                      ),
                      if (hasDiscount) ...[
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              PriceUtils.formatPrice(price),
                              style: TextStyle(
                                fontSize: 11,
                                color: ds.textMuted,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: ds.textMuted,
                              ),
                            ),
                            const SizedBox(width: DsSpace.xs),
                            Text(
                              l10n.dsPercentOff(discountPct),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: ds.success,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                    if (isOutOfStock) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.outOfStock,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: ds.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
