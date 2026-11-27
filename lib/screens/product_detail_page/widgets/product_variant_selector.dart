import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/utils/widgets/price_utils.dart';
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet(context) ? 20 : 14.sp,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.8),
          ),
        ),
        SizedBox(height: 10.h),
        isColor ? _buildColorSwatches(context) : _buildTextVariantCards(context),
        SizedBox(height: 5.h),
      ],
    );
  }

  /// Colour options as photo cards (owner ask, 2026-08-10, from the client's
  /// Amazon screenshots): each colour shows ITS VARIANT'S photo with the
  /// colour name and price under it, instead of a bare 35px colour circle.
  ///
  /// The card art, in order: the matched variant's own image, else the
  /// attribute's swatch when it is an image URL (master-catalog swatches are),
  /// else a block of the swatch colour — so products whose sellers never
  /// uploaded variant photos still get a sensible card.
  Widget _buildColorSwatches(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final double cardW = isTablet(context) ? 120 : 92.w;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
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
          final String displayPrice = salePrice != null && salePrice > 0
              ? PriceUtils.formatPrice(salePrice)
              : (price != null && price > 0
                  ? PriceUtils.formatPrice(price)
                  : '');

          return GestureDetector(
            onTap: isOutOfStock ? null : () => onSelected(currentValue),
            child: Container(
              width: cardW,
              margin: EdgeInsets.only(right: 10.w),
              padding: EdgeInsets.all(6.w),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primaryColor.withValues(alpha: 0.06)
                    : theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.primaryColor
                      : theme.colorScheme.outline.withValues(alpha: 0.5),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Opacity(
                opacity: isOutOfStock ? 0.45 : 1.0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: SizedBox(
                        width: cardW,
                        height: cardW,
                        child: art.isNotEmpty
                            ? CustomImageContainer(
                                imagePath: art,
                                fit: BoxFit.contain,
                                memCacheWidth: 300,
                              )
                            : Container(
                                color: color ??
                                    theme.colorScheme.surfaceContainerHighest,
                                child: color == null
                                    ? Icon(
                                        Icons.image_outlined,
                                        size: 24.sp,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.4),
                                      )
                                    : null,
                              ),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      currentValue.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isTablet(context) ? 14 : 12.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? AppTheme.primaryColor
                            : theme.colorScheme.tertiary,
                      ),
                    ),
                    if (displayPrice.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        displayPrice,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isTablet(context) ? 13 : 11.sp,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? AppTheme.primaryColor
                              : theme.colorScheme.tertiary,
                        ),
                      ),
                      if (hasDiscount)
                        Text(
                          PriceUtils.formatPrice(price),
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: isTablet(context) ? 11 : 9.sp,
                            color: theme.colorScheme.onSurfaceVariant,
                            decoration: TextDecoration.lineThrough,
                            decorationColor:
                                theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                    if (isOutOfStock) ...[
                      SizedBox(height: 2.h),
                      Text(
                        l10n.outOfStock,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w500,
                          color:
                              theme.colorScheme.error.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTextVariantCards(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      children: productAttributes.map((currentValue) {
        final isSelected = selectedValue == currentValue;
        final matchedVariant = variantForSwatch(currentValue);
        final isOutOfStock =
            matchedVariant != null && matchedVariant.stock <= 0;

        final double? price = matchedVariant?.price.toDouble();
        final double? salePrice = matchedVariant?.specialPrice.toDouble();
        final bool hasDiscount =
            price != null && salePrice != null && PriceUtils.hasDiscount(price, salePrice);
        final int discountPct = hasDiscount
            ? PriceUtils.calculateDiscountPercentage(price, salePrice)
            : 0;
        final String displayPrice = salePrice != null && salePrice > 0
            ? PriceUtils.formatPrice(salePrice)
            : (price != null ? PriceUtils.formatPrice(price) : '');


        return GestureDetector(
          onTap: isOutOfStock ? null : () => onSelected(currentValue),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            constraints: BoxConstraints(minWidth: 80.w),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: isOutOfStock
                  ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
                  : isSelected
                      ? AppTheme.primaryColor.withValues(alpha: 0.08)
                      : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: isOutOfStock
                    ? theme.colorScheme.outline.withValues(alpha: 0.3)
                    : isSelected
                        ? AppTheme.primaryColor
                        : theme.colorScheme.outline.withValues(alpha: 0.6),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Opacity(
              opacity: isOutOfStock ? 0.5 : 1.0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    currentValue.value,
                    style: TextStyle(
                      fontSize: isTablet(context) ? 16 : 13.sp,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? AppTheme.primaryColor
                          : theme.colorScheme.tertiary,
                    ),
                  ),
                  if (displayPrice.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      displayPrice,
                      style: TextStyle(
                        fontSize: isTablet(context) ? 14 : 12.sp,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? AppTheme.primaryColor
                            : theme.colorScheme.tertiary,
                      ),
                    ),
                    if (hasDiscount) ...[
                      SizedBox(height: 2.h),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            PriceUtils.formatPrice(price),
                            style: TextStyle(
                              fontSize: isTablet(context) ? 11 : 9.sp,
                              color: theme.colorScheme.onSurfaceVariant,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            l10n.shopPercentOff('$discountPct'),
                            style: TextStyle(
                              fontSize: isTablet(context) ? 11 : 9.sp,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                  if (isOutOfStock) ...[
                    SizedBox(height: 4.h),
                    Text(
                      l10n.outOfStock,
                      style: TextStyle(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.error.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
