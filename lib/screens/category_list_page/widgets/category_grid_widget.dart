import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../../router/app_routes.dart';
import '../../home_page/model/category_model.dart';
import '../../product_listing_page/model/product_listing_type.dart';

class CategoryGridWidget extends StatelessWidget {
  final List<CategoryData> categories;
  final EdgeInsets padding;
  final double spacing;

  const CategoryGridWidget({
    super.key,
    required this.categories,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    this.spacing = 12.0,
  });

  /// Phone = 4 cols (per user spec — denser grid).
  /// Tablet = 5, large tablet = 6.
  int _crossAxisCount(BuildContext context) {
    // Tablets: 5 (portrait) / 6 (landscape).
    if (context.isTablet) return DsLayout.columns(context, phone: 4, tablet: 5, wide: 6);
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth >= 1200) return 6;
    if (screenWidth >= 800) return 5;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = _crossAxisCount(context);
          final tileWidth = (constraints.maxWidth - (columns - 1) * spacing) / columns;
          return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: spacing,
          mainAxisSpacing: DsSpace.lg,
          // Square picture + gap + two label lines.
          mainAxisExtent: tileWidth + 40,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return _CategoryListTile(
            category: category,
            onTap: () {
              GoRouter.of(context).push(AppRoutes.productListing, extra: {
                'isTheirMoreCategory':
                    (category.subcategoryCount ?? 0) > 0 ? true : false,
                'title': category.title,
                'logo': category.image,
                'totalProduct': category.productCount,
                'type': ProductListingType.category,
                'identifier': category.slug,
              });
            },
          );
        },
          );
        },
      ),
    );
  }
}

/// Tile used on the Categories list page (`/categories`) and the sub-category page: the category picture on a
/// soft square with its name (two lines) under it - the kit's [DsCategoryTile].
class _CategoryListTile extends StatelessWidget {
  final CategoryData category;
  final VoidCallback onTap;

  const _CategoryListTile({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DsCategoryTile(
      label: category.title ?? '',
      onTap: onTap,
      image: CustomImageContainer(
        imagePath: category.image ?? '',
        fit: BoxFit.contain,
      ),
    );
  }
}

class CategoryCardWithFixedColor extends StatelessWidget {
  final String name;
  final String imagePath;
  final Color backgroundColor;
  final VoidCallback? onTap;
  final bool isNetworkImage;

  const CategoryCardWithFixedColor({
    super.key,
    required this.name,
    required this.imagePath,
    required this.backgroundColor,
    this.onTap,
    this.isNetworkImage = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: CustomImageContainer(
                        imagePath: imagePath,
                        fit: BoxFit.contain,
                      )
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
