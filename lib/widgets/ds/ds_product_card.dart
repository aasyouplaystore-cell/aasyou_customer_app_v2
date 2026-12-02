// Product card of the customer redesign (docs/CUSTOMER-APP-REDESIGN-2026-12.md): Blinkit / Zepto style
// white card - picture on a soft tile with the add button on its corner, ETA, 2-line name, unit, rating,
// price row. Grid ([DsProductCard]) and list ([DsProductTile]) forms take the same slots, so a screen can switch
// layouts without touching its cart logic.
import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_commerce.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:flutter/material.dart';

/// Grid product card.
///
/// ```dart
/// DsProductCard(
///   image: DsNetImage(path: product.image, fallbackText: product.title),
///   title: product.title,
///   unit: '5 kg',
///   price: DsPriceBlock(price: '₹265', mrp: '₹285', percentOff: 7, showPercent: false),
///   percentOff: 7,                              // corner tag
///   eta: '12 min',
///   rating: 4.6, ratingCount: '1,284',
///   action: DsCartStepper(quantity: qty, productName: product.title, onAdd: add, onIncrement: inc, onDecrement: dec),
///   topEnd: wishlistButton,                     // 48dp, labelled
///   onTap: openDetails,
/// )
/// ```
/// [outOfStock] dims the picture and shows the "Out of stock" label (pass a disabled [action] or none).
/// [badge] sits above the name (sponsored / recommended / veg mark row).
class DsProductCard extends StatelessWidget {
  const DsProductCard({
    super.key,
    required this.image,
    required this.title,
    required this.price,
    this.unit,
    this.percentOff = 0,
    this.eta,
    this.rating,
    this.ratingCount,
    this.action,
    this.topEnd,
    this.badge,
    this.storeName,
    this.outOfStock = false,
    this.onTap,
    this.semanticLabel,
  });

  final Widget image;
  final String title;

  /// Usually a [DsPriceBlock] (with `showPercent: false` when [percentOff] shows the corner tag).
  final Widget price;
  final String? unit;
  final int percentOff;
  final String? eta;
  final double? rating;
  final String? ratingCount;

  /// Usually a [DsCartStepper]; drawn on the picture's bottom-right corner.
  final Widget? action;

  /// Top-right of the picture (wishlist toggle). Must bring its own 48dp tap area and label.
  final Widget? topEnd;

  /// A row above the name (veg mark, "Ad", "Recommended").
  final Widget? badge;

  /// Shop name (already in capitals, see toStoreDisplayName) under the unit, for multi-store lists.
  final String? storeName;
  final bool outOfStock;
  final VoidCallback? onTap;

  /// Screen-reader name of the card's tap target; defaults to the title.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    const pad = DsSpace.sm;
    final info = Padding(
      padding: const EdgeInsets.all(pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              children: [
                Positioned.fill(child: Opacity(opacity: outOfStock ? 0.45 : 1, child: ExcludeSemantics(child: image))),
                if (percentOff > 0 && !outOfStock)
                  Positioned(top: 6, left: 6, child: DsDiscountTag(percentOff: percentOff)),
                if (outOfStock) Positioned(top: 6, left: 6, child: _StockLabel(label: l10n.outOfStock)),
              ],
            ),
          ),
          const SizedBox(height: DsSpace.sm),
          if (eta != null) ...[
            DsEtaChip(label: eta!),
            const SizedBox(height: DsSpace.xs + 2),
          ],
          if (badge != null) ...[badge!, const SizedBox(height: DsSpace.xs)],
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: ds.textStrong, height: 1.3),
          ),
          if (unit != null && unit!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(unit!, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.caption(ds)),
          ],
          if (storeName != null && storeName!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              storeName!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DsText.caption(ds).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
          if (rating != null && rating! > 0) ...[
            const SizedBox(height: DsSpace.xs),
            DsRating(rating: rating!, count: ratingCount),
          ],
          const SizedBox(height: DsSpace.sm - 2),
          price,
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.cardAll,
        boxShadow: DsShadow.card(ds),
        border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The picture is a square (card width - 2 x pad); controls sit on its corners, outside the merged
          // card node so they stay their own buttons.
          final picture = constraints.maxWidth - pad * 2;
          return Stack(
            children: [
              MergeSemantics(
                child: Semantics(
                  button: onTap != null,
                  label: semanticLabel,
                  onTap: onTap,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: onTap,
                      excludeFromSemantics: true,
                      borderRadius: DsRadius.cardAll,
                      child: info,
                    ),
                  ),
                ),
              ),
              if (topEnd != null) Positioned(top: 2, right: 2, child: Semantics(container: true, child: topEnd!)),
              if (action != null)
                Positioned(
                  top: pad + picture - DsSize.tapTarget + 4,
                  right: 2,
                  child: Semantics(container: true, child: action!),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// List form of a product (search results, "you might also like" rows, shopping lists): picture left,
/// name / unit / price in the middle, the add button right.
class DsProductTile extends StatelessWidget {
  const DsProductTile({
    super.key,
    required this.image,
    required this.title,
    required this.price,
    this.unit,
    this.percentOff = 0,
    this.eta,
    this.rating,
    this.ratingCount,
    this.action,
    this.badge,
    this.storeName,
    this.outOfStock = false,
    this.onTap,
    this.inCard = true,
    this.imageSize = 76,
  });

  final Widget image;
  final String title;
  final Widget price;
  final String? unit;
  final int percentOff;
  final String? eta;
  final double? rating;
  final String? ratingCount;
  final Widget? action;
  final Widget? badge;
  final String? storeName;
  final bool outOfStock;
  final VoidCallback? onTap;

  /// White card around the row; false inside an existing card (rows separated by dividers).
  final bool inCard;
  final double imageSize;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    final row = Padding(
      padding: EdgeInsets.all(inCard ? DsSpace.md : 0).add(EdgeInsets.symmetric(vertical: inCard ? 0 : DsSpace.sm)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                button: onTap != null,
                onTap: onTap,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: imageSize,
                      height: imageSize,
                      child: Stack(
                        children: [
                          Positioned.fill(
                              child: Opacity(opacity: outOfStock ? 0.45 : 1, child: ExcludeSemantics(child: image))),
                          if (percentOff > 0 && !outOfStock)
                            Positioned(top: 4, left: 4, child: DsDiscountTag(percentOff: percentOff)),
                        ],
                      ),
                    ),
                    const SizedBox(width: DsSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (eta != null) ...[DsEtaChip(label: eta!), const SizedBox(height: DsSpace.xs)],
                          if (badge != null) ...[badge!, const SizedBox(height: DsSpace.xs)],
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style:
                                TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: ds.textStrong, height: 1.3),
                          ),
                          if (unit != null && unit!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(unit!, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.caption(ds)),
                          ],
                          if (storeName != null && storeName!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(storeName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DsText.caption(ds).copyWith(fontSize: 11, fontWeight: FontWeight.w600)),
                          ],
                          if (rating != null && rating! > 0) ...[
                            const SizedBox(height: DsSpace.xs),
                            DsRating(rating: rating!, count: ratingCount),
                          ],
                          const SizedBox(height: DsSpace.xs + 2),
                          price,
                          if (outOfStock) ...[
                            const SizedBox(height: DsSpace.xs),
                            Text(l10n.outOfStock,
                                style: DsText.caption(ds).copyWith(color: ds.error, fontWeight: FontWeight.w600)),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: DsSpace.sm),
            Align(alignment: Alignment.bottomRight, child: Semantics(container: true, child: action!)),
          ],
        ],
      ),
    );
    final tappable = Material(
      type: MaterialType.transparency,
      child:
          InkWell(onTap: onTap, excludeFromSemantics: true, borderRadius: inCard ? DsRadius.cardAll : null, child: row),
    );
    if (!inCard) return tappable;
    return Container(
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.cardAll,
        boxShadow: DsShadow.card(ds),
        border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
      ),
      child: tappable,
    );
  }
}

class _StockLabel extends StatelessWidget {
  const _StockLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(color: ds.textStrong, borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ds.surface, height: 1.1),
      ),
    );
  }
}
