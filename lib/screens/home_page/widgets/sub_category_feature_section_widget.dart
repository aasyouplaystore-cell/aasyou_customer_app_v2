import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import '../../../router/app_routes.dart';
import '../../../utils/widgets/custom_shimmer.dart';
import '../../../utils/widgets/custom_sub_category_card.dart';
import '../../product_listing_page/model/product_listing_type.dart';
import '../bloc/sub_category/sub_category_bloc.dart';
import '../bloc/sub_category/sub_category_state.dart';
import 'sections/home_section_frame.dart';

import 'package:aasyou/widgets/ds/ds.dart';

class SubCategoryFeatureSectionWidget extends StatefulWidget {
  const SubCategoryFeatureSectionWidget({super.key});

  @override
  State<SubCategoryFeatureSectionWidget> createState() => _SubCategoryFeatureSectionWidgetState();
}

class _SubCategoryFeatureSectionWidgetState extends State<SubCategoryFeatureSectionWidget> {
  /// Tablet tile height: 8dp padding + 48dp icon + 6dp + a two-line name + 8dp, with room for a larger
  /// system text size.
  static const double _tabletTileHeight = 112;

  int _getCrossAxisCount(BuildContext context) {
    // Tablets: 5 (portrait) / 6 (landscape) phone-sized tiles.
    if (context.isTablet) return DsLayout.columns(context, phone: 4, tablet: 5, wide: 6);
    final screenWidth = MediaQuery.of(context).size.width;
    // Phase C1: 4 on phone (<600w), 6 on tablet/desktop (>=600w)
    if (screenWidth >= 600) return 6;
    return 4;
  }

  // Calculate responsive spacing
  double _getSpacing(BuildContext context) {
    if (context.isTablet) return DsSpace.md;
    final screenWidth = MediaQuery.of(context).size.width;
    return screenWidth * 0.04;
  }

  // Calculate responsive padding
  EdgeInsets _getPadding(BuildContext context) {
    if (context.isTablet) return const EdgeInsets.symmetric(horizontal: kHomeGutter);
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth * 0.04;
    return EdgeInsets.symmetric(horizontal: horizontalPadding);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubCategoryBloc, SubCategoryState>(
      builder: (BuildContext context, SubCategoryState state) {
        if (state is SubCategoryLoaded) {
          return state.subCategoryData.isNotEmpty
              ? Padding(
            padding: const EdgeInsets.only(top: kHomeSectionGap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeSectionHeader(
                  title: AppLocalizations.of(context)?.shopByCategories ?? 'Shop by categories',
                  onViewAll: () {
                    // Forward the exact tab context the home page
                    final subCategoryBloc = context.read<SubCategoryBloc>();
                    GoRouter.of(context).push(
                      AppRoutes.subCategoryListPage,
                      extra: {
                        'slug': subCategoryBloc.selectedSlug,
                        'isForAllCategory':
                            subCategoryBloc.selectedIsForAllCategory,
                      },
                    );
                  },
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: kHomeGutter),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _getCrossAxisCount(context),
                    crossAxisSpacing: DsSpace.md,
                    mainAxisSpacing: DsSpace.md,
                    childAspectRatio: 0.85,
                    // Tablets: the tile's content is fixed (48dp icon + two-line name), so a 140-190dp wide
                    // cell at 0.85 left ~100dp of empty space under every row; fixed height instead.
                    mainAxisExtent: context.isTablet ? _tabletTileHeight : null,
                  ),
                  // Phase C1: cap visible items at 12
                  // Tablets: two full rows.
                  itemCount: context.isTablet
                      ? state.subCategoryData.length.clamp(0, _getCrossAxisCount(context) * 2)
                      : state.subCategoryData.length >= 12 ? 12 : state.subCategoryData.length,
                  itemBuilder: (context, index) {
                    final subCategoryData = state.subCategoryData[index];
                    return CustomSubCategoryCard(
                      categoryImage: subCategoryData.image!,
                      categoryName: subCategoryData.title!,
                      onTap: () {
                        GoRouter.of(context).push(
                          AppRoutes.productListing,
                          extra: {
                            'isTheirMoreCategory': subCategoryData.subcategoryCount! > 0 ? true : false,
                            'title': subCategoryData.title,
                            'logo': subCategoryData.image,
                            'totalProduct': subCategoryData.productCount,
                            'type': ProductListingType.category,
                            'identifier': subCategoryData.slug,
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          )
              : const SizedBox.shrink();
        }
        else if (state is SubCategoryLoading) {
          return Padding(
            padding: const EdgeInsets.only(top: kHomeSectionGap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HomeSectionHeaderSkeleton(),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: _getPadding(context),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _getCrossAxisCount(context),
                    crossAxisSpacing: _getSpacing(context),
                    mainAxisSpacing: _getSpacing(context),
                    childAspectRatio: 0.65,
                    mainAxisExtent: context.isTablet ? _tabletTileHeight : null,
                  ),
                  itemCount: 8,
                  itemBuilder: (context, index) {
                    return const ResponsiveSubCategoryCardShimmer();
                  },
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

class ResponsiveSubCategoryCardShimmer extends StatelessWidget {
  const ResponsiveSubCategoryCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        final cardHeight = constraints.maxHeight;
        final borderRadius = cardWidth * 0.12;

        return SizedBox(
          width: cardWidth,
          height: cardHeight,
          child: Column(
            children: [
              Expanded(
                flex: 7,
                child: Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(bottom: cardHeight * 0.05),
                  child: ShimmerWidget.rectangular(
                    isBorder: true,
                    height: double.infinity,
                    width: double.infinity,
                    borderRadius: borderRadius,
                  ),
                ),
              ),
              // Text Shimmer
              Expanded(
                flex: 3,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: cardWidth * 0.1),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ShimmerWidget.rectangular(
                        isBorder: true,
                        height: 8,
                        width: double.infinity,
                        borderRadius: 4,
                      ),
                      SizedBox(height: cardHeight * 0.02),
                      ShimmerWidget.rectangular(
                        isBorder: true,
                        height: 8,
                        width: cardWidth * 0.6,
                        borderRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}