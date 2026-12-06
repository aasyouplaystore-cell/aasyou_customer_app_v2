import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/screens/home_page/bloc/banner/banner_bloc.dart';
import 'package:aasyou/screens/home_page/bloc/banner/banner_state.dart';
import 'package:aasyou/screens/home_page/bloc/brands/brands_bloc.dart';
import 'package:aasyou/screens/home_page/bloc/feature_section_product/feature_section_product_bloc.dart';
import 'package:aasyou/screens/home_page/bloc/feature_section_product/feature_section_product_event.dart';
import 'package:aasyou/screens/home_page/bloc/feature_section_product/feature_section_product_state.dart';
import 'package:aasyou/screens/home_page/bloc/sub_category/sub_category_bloc.dart';
import 'package:aasyou/screens/home_page/bloc/sub_category/sub_category_state.dart';
import 'package:aasyou/screens/home_page/model/featured_section_product_model.dart';
import 'package:aasyou/screens/home_page/widgets/banner_slider.dart';
import 'package:aasyou/screens/home_page/widgets/brands_widget.dart';
import 'package:aasyou/screens/home_page/widgets/sub_category_feature_section_widget.dart';
import 'package:aasyou/screens/settings/web_settings/model/web_settings_model.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';
import 'package:aasyou/utils/widgets/header_location_gate.dart';
import 'package:aasyou/utils/widgets/web_settings_gate.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import 'home_featured_products_section.dart';
import 'home_featured_stores_section.dart';
import 'home_mango_mania_section.dart';
import 'home_market_categories_section.dart';
import 'home_middle_banner_section.dart';
import 'home_popular_markets_section.dart';
import 'home_popular_shops_section.dart';
import 'home_top_rated_section.dart';

class HomeTabContentSection extends StatelessWidget {
  final String brandsSectionTitle;
  final String categorySlug;
  final Widget loadingPlaceholder;
  final Widget Function(FeaturedSectionData section) buildFeatureSection;
  final VoidCallback onRetry;

  const HomeTabContentSection({
    super.key,
    required this.brandsSectionTitle,
    required this.categorySlug,
    required this.loadingPlaceholder,
    required this.buildFeatureSection,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    // #196: no delivery location chosen yet = "choose your location" (not "We're not here yet", and never
    // another place's data). The home page refetches every section itself when the header location changes;
    // until then the sections show their loading look, not the previous place's answer.
    return HeaderLocationGate(
      onLocationChanged: (location) {
        final featured = context.read<FeatureSectionProductBloc>();
        if (location != null && !featured.isClosed) featured.add(ClearFeatureSectionProducts());
      },
      builder: (context, _) => _sections(context),
    );
  }

  Widget _sections(BuildContext context) {
    return BlocBuilder<BannerBloc, BannerState>(
      builder: (context, bannerState) {
        return BlocBuilder<SubCategoryBloc, SubCategoryState>(
          builder: (context, subCategoryState) {
            return BlocBuilder<FeatureSectionProductBloc, FeatureSectionProductState>(
              builder: (context, featureSectionState) {
                return BlocBuilder<BrandsBloc, BrandsState>(
                  builder: (context, brandsState) {
                    // /featured-sections is the only home endpoint that returns
                    // an explicit "Delivery not available at location" failure
                    // when the user's coords are outside any delivery zone.
                    // The other endpoints (categories, brands, banners) are
                    // global and return success even outside zones, so they
                    // cannot be trusted as zone indicators.
                    final zoneUnavailable = featureSectionState is FeatureSectionProductFailed;
                    if (zoneUnavailable) {
                      // The same "We're not here yet" as Markets, Stores and search (#196).
                      return const NotServedHerePage();
                    }
                    // success=true but the chosen category has no shops in
                    // the user's zone → show a category-specific empty
                    // state, NOT the global "we're not here yet" zone screen.
                    final categoryHasNoStores = featureSectionState is FeatureSectionProductLoaded &&
                        featureSectionState.featureSectionProductData.isEmpty;
                    if (categoryHasNoStores) {
                      return NoStorePage(onRetry: onRetry);
                    }
                    // Customer redesign (Dec 2026, Blinkit-like hierarchy): banner, market categories
                    // grid, then rails. Every section brings its own top gap (kHomeSectionGap) and a
                    // hidden section draws nothing, so empty sections never leave white bands.
                    final slivers = <Widget>[
                      // 1. Top banner, 12dp under the search pill.
                      SliverToBoxAdapter(
                        child: _buildTopBanner(bannerState),
                      ),
                      // 2. Market Categories: 2-column grid.
                      const SliverToBoxAdapter(
                        child: HomeMarketCategoriesSection(),
                      ),
                      // 3. Popular Markets: local markets rail (most shops first).
                      const SliverToBoxAdapter(
                        child: HomePopularMarketsSection(),
                      ),
                      // 4. Featured Stores: recommended / open shops rail.
                      const SliverToBoxAdapter(
                        child: HomeFeaturedStoresSection(),
                      ),
                      // 5. Followed Shops - only stores the signed-in user
                      //    follows (owner decision 2026-09-08). Hidden when
                      //    nothing is followed.
                      const SliverToBoxAdapter(
                        child: HomePopularShopsSection(),
                      ),
                      // 6. Middle Banner (same AutoPlayCarouselSlider as #1).
                      const SliverToBoxAdapter(
                        child: HomeMiddleBannerSection(),
                      ),
                      // 8. Featured Brands - gated by
                      //    `homeFeaturedBrandsSection`.
                      SliverToBoxAdapter(
                        child: WebSettingsGate(
                          flagKey: WebSettings.kHomeFeaturedBrandsSection,
                          child: BrandsSection(
                            brandsSectionTitle: brandsSectionTitle,
                            categorySlug: categorySlug,
                          ),
                        ),
                      ),
                      // 9. Shop By Category - gated by
                      //    `homeShopByCategorySection`.
                      const SliverToBoxAdapter(
                        child: WebSettingsGate(
                          flagKey: WebSettings.kHomeShopByCategorySection,
                          child: SubCategoryFeatureSectionWidget(),
                        ),
                      ),
                      // 10. Newly added (Mango Mania) - gated by `homeFeaturedSection`.
                      const SliverToBoxAdapter(
                        child: WebSettingsGate(
                          flagKey: WebSettings.kHomeFeaturedSection,
                          child: HomeMangoManiaSection(),
                        ),
                      ),
                      // 11. Featured Products - gated by
                      //     `homeFeaturedProductsSection`.
                      const SliverToBoxAdapter(
                        child: WebSettingsGate(
                          flagKey: WebSettings.kHomeFeaturedProductsSection,
                          child: HomeFeaturedProductsSection(),
                        ),
                      ),
                      // 12. Top Rated - gated by `homeTopRatedSection`.
                      const SliverToBoxAdapter(
                        child: WebSettingsGate(
                          flagKey: WebSettings.kHomeTopRatedSection,
                          child: HomeTopRatedSection(),
                        ),
                      ),
                      // Room for the sticky "View cart" bar under the last section.
                      const SliverToBoxAdapter(
                        child: SizedBox(height: DsCartBar.reservedHeight),
                      ),
                    ];
                    // Phones: today's scroll view. Tablets: the sections sit in a centred column of at
                    // most DsSize.maxPageWidth.
                    if (!context.isTablet) {
                      return CustomScrollView(
                        clipBehavior: Clip.antiAlias,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: slivers,
                      );
                    }
                    return LayoutBuilder(builder: (context, constraints) {
                      final side = constraints.maxWidth > DsSize.maxPageWidth
                          ? (constraints.maxWidth - DsSize.maxPageWidth) / 2
                          : 0.0;
                      return CustomScrollView(
                        clipBehavior: Clip.antiAlias,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: side),
                            sliver: SliverMainAxisGroup(slivers: slivers),
                          ),
                        ],
                      );
                    });
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildTopBanner(BannerState state) {
    if (state is BannerLoaded && state.topBannerData.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: DsSpace.md),
        child: AutoPlayCarouselSlider(banners: state.topBannerData),
      );
    }

    if (state is BannerLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: DsSpace.md),
        child: BannerSliderSkeleton(),
      );
    }

    return const SizedBox.shrink();
  }
}
