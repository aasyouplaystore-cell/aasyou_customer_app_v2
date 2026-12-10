import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/home_page/bloc/brands/brands_bloc.dart';
import 'package:aasyou/utils/widgets/custom_brands_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/widgets/custom_shimmer.dart';
import '../../product_listing_page/model/product_listing_type.dart';
import 'sections/home_section_frame.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Brands section — Phase C3 restyle.
///
/// Behaviour:
///  - Horizontal swipeable carousel (carousel_slider) of brand "pages"
///  - Each page shows a fixed grid of restyled [CustomBrandsCard]s:
///      • mobile (<600dp)     : 4 brands per page
///      • small tablet (<900) : 5 brands per page
///      • desktop  (>=900)    : 7 brands per page
///  - Pagination dots are rendered below the carousel (one dot per page,
///    capped at 2 dots minimum visual when there are >1 pages).
///  - Section header row: title + "See All" link.
class BrandsSection extends StatefulWidget {
  final String brandsSectionTitle;
  final String categorySlug;

  const BrandsSection({
    super.key,
    required this.brandsSectionTitle,
    required this.categorySlug,
  });

  @override
  State<BrandsSection> createState() => _BrandsSectionState();
}

class _BrandsSectionState extends State<BrandsSection> {
  int _currentPage = 0;
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  int _brandsPerPage(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    if (w >= 900) return 7; // desktop / large tablet
    if (w >= 600) return 5; // small tablet
    return 4;               // phone
  }

  List<List<T>> _chunk<T>(List<T> items, int size) {
    final List<List<T>> pages = [];
    for (int i = 0; i < items.length; i += size) {
      pages.add(items.sublist(i, (i + size > items.length) ? items.length : i + size));
    }
    return pages;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BrandsBloc, BrandsState>(
      builder: (context, state) {
        if (state is BrandsLoaded) {
          if (state.brandsData.isEmpty) {
            return const SizedBox.shrink();
          }

          final int perPage = _brandsPerPage(context);
          final pages = _chunk(state.brandsData, perPage);

          // Card size mirrors CustomBrandsCard (64 phone / 80 tablet).
          final double cardSize = isTablet(context) ? 80 : 64;
          // Height = card + a little vertical breathing room.
          final double carouselHeight = cardSize + 16;

          return Padding(
            padding: const EdgeInsets.only(top: kHomeSectionGap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // -------- Header row --------
                HomeSectionHeader(
                  title: widget.brandsSectionTitle,
                  onViewAll: () {
                    GoRouter.of(context).push(
                      AppRoutes.brandsListPage,
                      extra: {
                        'category-slug': widget.categorySlug,
                      },
                    );
                  },
                ),

                // -------- Carousel --------
                CarouselSlider.builder(
                  carouselController: _carouselController,
                  itemCount: pages.length,
                  itemBuilder: (context, pageIndex, _) {
                    final pageItems = pages[pageIndex];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: pageItems.map((brand) {
                          return CustomBrandsCard(
                            brandName: brand.title ?? (AppLocalizations.of(context)?.brand ?? 'Brand'),
                            brandImage: brand.logo ?? '',
                            onTap: () {
                              GoRouter.of(context).push(
                                AppRoutes.productListing,
                                extra: {
                                  'isTheirMoreCategory': false,
                                  'title': brand.title,
                                  'logo': brand.logo,
                                  'totalProduct': 10,
                                  'type': ProductListingType.brand,
                                  'identifier': brand.slug,
                                },
                              );
                            },
                          );
                        }).toList(),
                      ),
                    );
                  },
                  options: CarouselOptions(
                    height: carouselHeight,
                    viewportFraction: 1.0,
                    enableInfiniteScroll: false,
                    enlargeCenterPage: false,
                    onPageChanged: (index, _) {
                      setState(() => _currentPage = index);
                    },
                  ),
                ),

                // -------- Pagination dots --------
                if (pages.length > 1) ...[
                  const SizedBox(height: DsSpace.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(pages.length, (i) {
                      final bool active = i == _currentPage;
                      return GestureDetector(
                        onTap: () => _carouselController.animateToPage(i),
                        child: AnimatedContainer(
                          duration: DsMotion.fast,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          width: active ? 14 : 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: active ? context.ds.brandText : context.ds.fieldBorder,
                            borderRadius: DsRadius.pillAll,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ],
            ),
          );
        } else if (state is BrandsLoading) {
          return Padding(
            padding: const EdgeInsets.only(top: kHomeSectionGap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HomeSectionHeaderSkeleton(),
                SizedBox(
                  height: 80,
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(
                        _brandsPerPage(context),
                        (_) => ShimmerWidget.rectangular(
                          isBorder: true,
                          height: isTablet(context) ? 80 : 64,
                          width: isTablet(context) ? 80 : 64,
                          borderRadius: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
