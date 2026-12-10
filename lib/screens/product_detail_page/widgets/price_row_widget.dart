import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../../utils/widgets/price_utils.dart';

/// Price, struck-through MRP and "% off" of a product / variant (Blinkit-style price row, one screen-reader
/// line). The discount is shown only when the special price is a real reduction of [originalPrice].
class PriceRowWidget extends StatelessWidget {
  final double originalPrice;
  final double? salePrice;
  final DsPriceSize size;

  const PriceRowWidget({
    super.key,
    required this.originalPrice,
    this.salePrice,
    this.size = DsPriceSize.md,
  });

  @override
  Widget build(BuildContext context) {
    final displayPrice = salePrice != null && salePrice! > 0 ? salePrice! : originalPrice;

    // Only show discount UI if there's a meaningful discount
    final hasRealDiscount = salePrice != null &&
        salePrice! > 0 &&
        salePrice! < originalPrice &&
        (originalPrice - salePrice!).abs() > 0.01; // avoid floating-point noise

    final discountPercentage =
        hasRealDiscount ? PriceUtils.calculateDiscountPercentage(originalPrice, salePrice!) : 0;

    return DsPriceBlock(
      price: PriceUtils.formatPrice(displayPrice),
      mrp: hasRealDiscount ? PriceUtils.formatPrice(originalPrice) : null,
      percentOff: discountPercentage,
      size: size,
    );
  }
}
