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
/// [outOfStock] dims the picture and shows the "Out of stock" (or [unavailableLabel]) label. In a fixed-height
/// grid cell the picture takes the height left after [infoReserve] and the price sits at the bottom.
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
    this.showUnrated = false,
    this.action,
    this.topEnd,
    this.badge,
    this.storeName,
    this.outOfStock = false,
    this.fadePicture,
    this.unavailableLabel,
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

  /// Show a localized label in the rating line when this item has no reviews.
  final bool showUnrated;

  /// Usually a [DsCartStepper]; drawn on the picture's bottom-right corner (48dp box, 36dp pill).
  final Widget? action;

  /// Top-right of the picture (wishlist toggle). Must bring its own 48dp tap area and label.
  final Widget? topEnd;

  /// A row above the name (veg mark, "Ad", a server badge).
  final Widget? badge;

  /// Shop name (already in capitals, see toStoreDisplayName) under the unit, for multi-store lists.
  final String? storeName;

  /// Dims the picture and shows [unavailableLabel] (default "Out of stock") instead of the discount tag.
  final bool outOfStock;

  /// Fade the picture; defaults to [outOfStock]. False keeps a closed shop's photo in full colour (#176).
  final bool? fadePicture;

  /// "Closed" for a closed shop's product.
  final String? unavailableLabel;
  final VoidCallback? onTap;

  /// Screen-reader name of the card; defaults to the visible texts.
  final String? semanticLabel;

  /// Height the text block needs below the picture in a fixed-height grid cell (ETA + 2-line name + rating +
  /// price + padding). Cells shorter than picture + this shrink the picture, never the text.
  static const double infoReserve = 122 + actionRowHeight;

  /// Height of the text block for a grid whose cards may show an ETA / badge line ([etaLine]) and a rating
  /// ([rating]). Measured: 2-line name + price + padding 76, ETA or badge line 23, rating 21; scaled with the
  /// text size. Grids size their cells with this so a card without ETA / rating has no empty band (owner,
  /// 3 Dec 2026: "product ke beech ka gap kam karo").
  static double infoExtent(BuildContext context, {bool etaLine = false, bool rating = false, int extraLines = 0, bool action = true}) {
    final scale = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.0);
    final text = 60 + (etaLine ? 23 : 0) + (rating ? 21 : 0) + extraLines * 18;
    return 16 + text * scale + 2 + (action ? actionRowHeight : 0);
  }

  /// The Add / stepper row under the price (client, 3 Dec 2026 #166: the add button must not cover the photo).
  static const double actionRowHeight = DsSize.tapTarget + 2;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    final hasRating = rating != null && rating! > 0;
    const pad = DsSpace.sm;
    // The picture runs to the card's edges (owner's reference, 3 Dec 2026); only its top corners are rounded.
    const pictureRadius = BorderRadius.vertical(top: Radius.circular(DsRadius.card));

    final picture = Stack(
      children: [
        Positioned.fill(
          child: InkWell(
            onTap: onTap,
            excludeFromSemantics: true,
            borderRadius: pictureRadius,
            child: ExcludeSemantics(child: Opacity(opacity: (fadePicture ?? outOfStock) ? 0.45 : 1, child: image)),
          ),
        ),
        if (percentOff > 0 && !outOfStock) Positioned(top: pad, left: pad, child: DsDiscountTag(percentOff: percentOff)),
        if (outOfStock) Positioned(top: pad, left: pad, child: _StockLabel(label: unavailableLabel ?? l10n.outOfStock)),
        if (topEnd != null) Positioned(top: 0, right: 0, child: topEnd!),
      ],
    );

    List<Widget> texts(bool fill) => [
          const SizedBox(height: DsSpace.sm),
          // ETA and the badge row (veg mark, "Ad", server badge) share one line.
          if (eta != null || badge != null) ...[
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [if (eta != null) DsEtaChip(label: eta!), if (badge != null) badge!],
            ),
            const SizedBox(height: DsSpace.xs + 2),
          ],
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
          if (hasRating || showUnrated) ...[
            const SizedBox(height: DsSpace.xs),
            if (hasRating) DsRating(rating: rating!, count: ratingCount) else const DsUnrated(),
          ],
        ];

    // The text block is one button (name, unit, rating, price read together); the picture's Add / wishlist stay
    // their own buttons on top of the picture.
    Widget info(bool fill) => MergeSemantics(
          child: Semantics(
            button: onTap != null,
            label: semanticLabel,
            onTap: onTap,
            child: InkWell(
              onTap: onTap,
              excludeFromSemantics: true,
              borderRadius: DsRadius.tileAll,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(pad, 0, pad, pad),
                // The price follows the name / rating directly: no gap in the middle of the card. Any spare
                // height of a fixed cell stays below the price.
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [...texts(fill), const SizedBox(height: DsSpace.xs + 2), price],
                ),
              ),
            ),
          ),
        );

    // Add / stepper on its own row under the price, right-aligned; never over the photo (#166).
    final Widget? actionRow = action == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(pad, 0, pad - 4, 2),
            child: SizedBox(
              height: DsSize.tapTarget,
              child: Align(alignment: AlignmentDirectional.centerEnd, child: action!),
            ),
          );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.cardAll,
        boxShadow: DsShadow.card(ds),
        border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          if (!constraints.hasBoundedHeight) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(borderRadius: pictureRadius, child: AspectRatio(aspectRatio: 1, child: picture)),
                info(false),
                if (actionRow != null) actionRow,
              ],
            );
          }
          // Fixed-height grid cell: the text block gets exactly what this card's lines need and the picture the
          // rest (up to 1.25 x its width), so the height is never spent on an empty band under the price.
          // Narrow cells (3-column phone grids such as Similar Products) wrap the struck MRP under the price: keep
          // room for that line, or the Add pill is pushed past the cell's bottom and clipped (owner, 7 Dec 2026).
          final mrpWraps = width < 136;
          final ownInfo = infoExtent(
            context,
            etaLine: eta != null || badge != null,
            rating: hasRating || showUnrated,
            extraLines: (unit?.isNotEmpty == true ? 1 : 0) +
                (storeName?.isNotEmpty == true ? 1 : 0) +
                (mrpWraps ? 1 : 0),
            action: action != null,
          );
          final side = (constraints.maxHeight - ownInfo).clamp(48.0, width * 1.25);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(borderRadius: pictureRadius, child: SizedBox(height: side, width: width, child: picture)),
              // Spare height goes above the Add / stepper so every card in a grid row has its button on the same
              // line, whether the name takes one line or two (owner, 7 Dec 2026: Similar Products buttons uneven).
              info(true),
              const Spacer(),
              if (actionRow != null) actionRow,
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
    this.fadePicture,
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

  /// Fade the picture; defaults to [outOfStock] (#176).
  final bool? fadePicture;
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
                              child: Opacity(opacity: (fadePicture ?? outOfStock) ? 0.45 : 1, child: ExcludeSemantics(child: image))),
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
