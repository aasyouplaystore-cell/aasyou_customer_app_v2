import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:aasyou/screens/home_page/bloc/feature_section_product/feature_section_product_bloc.dart';
import 'package:aasyou/screens/home_page/bloc/feature_section_product/feature_section_product_state.dart';

import 'featured_section_filter.dart';
import 'home_featured_products_section.dart';
import 'home_section_frame.dart';

/// Phase C+D section widget that surfaces every `section_type == "top_rated"`
/// entry from the existing `FeatureSectionProductBloc`.
///
/// Mirrors [HomeFeaturedProductsSection] but pins the filter to the
/// "top_rated" bucket. The grid body and per-product tile are shared
/// (`FeaturedProductsGridBody`, `HomeFeaturedProductTile`) so the two
/// sections stay visually identical and behave identically for cart /
/// variant / ad-tracking interactions.
///
/// Visibility rules:
///   - Hidden until the bloc reaches the loaded state.
///   - Hidden when there are no top-rated products to show.
///
/// Will be wrapped by a `WebSettingsGate(flagKey: WebSettings.kHomeTopRatedSection)`
/// in the D-phase task; this widget itself does not consult `WebSettingsBloc`
/// so it can be reused/tested in isolation.
class HomeTopRatedSection extends StatelessWidget {
  const HomeTopRatedSection({super.key});

  /// `section_type` value emitted by the API for the "top rated" bucket.
  static const String _sectionType = 'top_rated';

  /// Hard cap on rendered products - matches the web Top Rated strip.
  static const int _maxProducts = 8;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeatureSectionProductBloc, FeatureSectionProductState>(
      builder: (context, state) {
        if (state is! FeatureSectionProductLoaded) {
          return const SizedBox.shrink();
        }

        final filter = FeaturedSectionTypeFilter.filter(
          sections: state.featureSectionProductData,
          sectionType: _sectionType,
          maxProducts: _maxProducts,
        );

        if (filter.products.isEmpty) {
          return const SizedBox.shrink();
        }

        return HomeSection(
          title: filter.title,
          onViewAll: filter.slug.isEmpty
              ? null
              : () => openFeaturedSectionListing(
                    context,
                    title: filter.title,
                    slug: filter.slug,
                    totalCount: filter.totalCount,
                  ),
          child: FeaturedProductsGridBody(products: filter.products),
        );
      },
    );
  }
}
