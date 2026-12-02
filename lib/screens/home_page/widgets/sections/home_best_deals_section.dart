import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../utils/widgets/custom_product_card.dart';
import '../../../product_detail_page/model/product_detail_model.dart';
import '../../bloc/feature_section_product/feature_section_product_bloc.dart';
import '../../bloc/feature_section_product/feature_section_product_state.dart';
import 'home_featured_products_section.dart';
import 'home_picks.dart';
import 'home_section_frame.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Home "Best Deals" (customer redesign, Dec 2026): a horizontal rail of the products with the biggest
/// "% off", on the shared product card (Add → − qty + stepper, same cart / variant-sheet / ad handlers as
/// every home product card).
///
/// Data: the products of the featured sections the home page already loads ([FeatureSectionProductBloc],
/// `GET featured-sections`) — see [homeBestDeals]. No new request. Hidden while loading and when no loaded
/// product has a discount.
class HomeBestDealsSection extends StatelessWidget {
  const HomeBestDealsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeatureSectionProductBloc, FeatureSectionProductState>(
      builder: (context, state) {
        if (state is! FeatureSectionProductLoaded) return const SizedBox.shrink();
        return HomeBestDealsRail(products: homeBestDeals(state.featureSectionProductData));
      },
    );
  }
}

/// The rail itself; draws nothing for an empty list.
class HomeBestDealsRail extends StatelessWidget {
  const HomeBestDealsRail({super.key, required this.products});

  final List<ProductData> products;

  static const double _cardWidth = 150;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    // The grid card in a fixed-height cell: a square picture (card width - padding) above the text block it
    // reserves (DsProductCard.infoReserve), grown with the text size.
    final extraText = (MediaQuery.textScalerOf(context).scale(13.5) - 13.5) * 1.3 * 3;
    final height = (_cardWidth - DsSpace.sm * 2) + DsProductCard.infoReserve + DsSpace.sm * 2 + extraText;
    return HomeSection(
      title: AppLocalizations.of(context)?.homeBestDeals ?? 'Best Deals',
      child: SizedBox(
        height: height + 4,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(kHomeGutter, 0, kHomeGutter, 4),
          itemCount: products.length,
          separatorBuilder: (_, __) => const SizedBox(width: DsSpace.sm + 2),
          itemBuilder: (context, index) => SizedBox(
            width: _cardWidth,
            child: HomeFeaturedProductTile(
              product: products[index],
              variant: ProductCardVariant.vertical,
            ),
          ),
        ),
      ),
    );
  }
}
