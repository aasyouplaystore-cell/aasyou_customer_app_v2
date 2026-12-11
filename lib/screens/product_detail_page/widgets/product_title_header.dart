import 'package:flutter/material.dart';
import 'package:aasyou/config/settings_data_instance.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_detail_page/widgets/price_row_widget.dart';
import 'package:aasyou/utils/widgets/custom_delivery_time_widget.dart';
import 'package:aasyou/utils/widgets/sponsored_badge.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../../../l10n/app_localizations.dart';

/// The top card of the product detail page: title, rating, delivery time, price and stock hints.
class ProductTitleHeader extends StatelessWidget {
  final ProductData product;
  final ProductVariants activeVariant;
  final ProductVariants currentVariant;

  const ProductTitleHeader({
    super.key,
    required this.product,
    required this.activeVariant,
    required this.currentVariant,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    final lowStockLimit = int.tryParse(SettingsData.instance.system?.lowStockLimit ?? '') ?? 0;
    final hasRating = product.ratings > 0 || product.ratingCount > 0;
    final hasEta = isValidDeliveryTime(product.estimatedDeliveryTime.toString());
    final inCart = int.tryParse(product.itemCountInCart) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.isSponsored)
          const Padding(
            padding: EdgeInsets.only(bottom: DsSpace.xs),
            child: SponsoredBadge(style: SponsoredBadgeStyle.chip),
          ),
        Semantics(
          header: true,
          child: Text(
            product.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: ds.textStrong,
              height: 1.3,
            ),
          ),
        ),
        if (hasRating || hasEta) ...[
          const SizedBox(height: DsSpace.sm),
          Wrap(
            spacing: DsSpace.sm,
            runSpacing: DsSpace.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (hasRating) DsRating(rating: double.parse(product.ratings.toString()), pill: true),
              if (hasRating)
                Text(
                  l10n.pdpRatingCount(product.ratingCount),
                  style: DsText.caption(ds),
                ),
              if (hasEta) DsEtaChip(label: l10n.cmnMinutesValue(product.estimatedDeliveryTime.toString())),
            ],
          ),
        ],
        const SizedBox(height: DsSpace.md),
        PriceRowWidget(
          originalPrice: activeVariant.price.toDouble(),
          salePrice: activeVariant.specialPrice.toDouble(),
          size: DsPriceSize.lg,
        ),
        if (currentVariant.stock <= lowStockLimit && currentVariant.stock > 0) ...[
          const SizedBox(height: DsSpace.sm),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_fire_department_rounded, size: 16, color: ds.error),
              const SizedBox(width: DsSpace.xs),
              Flexible(
                child: Text(
                  l10n.hurryOnlyLeft(currentVariant.stock),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ds.error),
                ),
              ),
            ],
          ),
        ],
        if (inCart > 0) ...[
          const SizedBox(height: DsSpace.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: ds.brandSoft, borderRadius: DsRadius.pillAll),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(child: Icon(Icons.shopping_bag_outlined, size: 14, color: ds.onBrandSoft)),
                const SizedBox(width: DsSpace.xs),
                Text(
                  '${product.itemCountInCart} ${l10n.inCart}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ds.onBrandSoft),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
