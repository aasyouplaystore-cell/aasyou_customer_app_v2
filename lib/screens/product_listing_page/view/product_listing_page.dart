import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/screens/ad_campaign/bloc/ad_click_bloc/ad_click_bloc.dart';
import 'package:aasyou/screens/ad_campaign/widgets/ad_visibility_observer.dart';
import 'package:aasyou/utils/widgets/bottom_variant_selector_with_addons.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/utils/widgets/custom_product_card.dart';
import 'package:aasyou/utils/widgets/custom_refresh_indicator.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';
import 'package:remixicon/remixicon.dart';
import '../../../bloc/user_cart_bloc/user_cart_bloc.dart';
import '../../../bloc/user_cart_bloc/user_cart_event.dart';
import '../../../model/sorting_model/sorting_model.dart';
import '../../../model/user_cart_model/cart_sync_action.dart';
import '../../../model/user_cart_model/user_cart.dart';
import '../../../router/app_routes.dart';
import '../../../utils/widgets/custom_filter_bottom_sheet.dart';
import '../../../utils/widgets/custom_scaffold/custom_scaffold.dart';
import '../../../utils/widgets/custom_sorting_bottom_sheet.dart';
import '../../home_page/bloc/sub_category/sub_category_bloc.dart';
import '../../home_page/bloc/sub_category/sub_category_state.dart';
import '../../home_page/model/category_model.dart';
import '../../product_detail_page/model/product_detail_model.dart';
import '../bloc/filter/filter_bloc.dart';
import '../bloc/filter/filter_event.dart';
import '../bloc/nested_category/nested_category_bloc.dart';
import '../bloc/product_listing/product_listing_bloc.dart';
import '../model/product_listing_type.dart';
import '../../../model/user_location/user_location_model.dart';
import '../../../services/location/service_area.dart';
import '../../../utils/widgets/header_location_gate.dart';
import '../widgets/custom_filter_sort_btn_widget.dart';
import 'package:aasyou/l10n/app_localizations.dart';

class ProductListingPage extends StatefulWidget {
  final bool isTheirMoreCategory;
  final String title;
  final String totalProduct;
  final String logo;

  // New generic listing inputs
  final ProductListingType type;
  final String identifier;
  const ProductListingPage({
    super.key,
    required this.isTheirMoreCategory,
    required this.title,
    required this.totalProduct,
    required this.logo,
    this.type = ProductListingType.category,
    required this.identifier,
  });

  @override
  State<ProductListingPage> createState() => _ProductListingPageState();
}

class _ProductListingPageState extends State<ProductListingPage> {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ProductListingBloc(),),
        BlocProvider(create: (context) => NestedCategoryBloc(),),
        BlocProvider(create: (context) => FilterBloc(),),
        BlocProvider(create: (context) => SubCategoryBloc(),),
      ],
      child: _ProductListingView(
        isTheirMoreCategory: widget.isTheirMoreCategory,
        title: widget.title,
        totalProduct: widget.totalProduct,
        logo: widget.logo,
        type: widget.type,
        identifier: widget.identifier,
      ),
    );
  }
}


class _ProductListingView extends StatefulWidget {
  final bool isTheirMoreCategory;
  final String title;
  final String totalProduct;
  final String logo;

  // New generic listing inputs
  final ProductListingType type;
  final String identifier;
  const _ProductListingView({
    required this.isTheirMoreCategory,
    required this.title,
    required this.totalProduct,
    required this.logo,
    this.type = ProductListingType.category,
    required this.identifier,
  });

  @override
  State<_ProductListingView> createState() => _ProductListingViewState();
}

class _ProductListingViewState extends State<_ProductListingView> {
  bool isDataFirstTime = false;
  CategoryData selectedSubcategory = CategoryData();
  Map<String, bool> selectedFilters = {};
  int selectedCategoryIndex = 0;
  int _currentSelectedIndex = 0;
  int totalProductsCount = 0;
  int? parentCategoryTotalCount;

  /// Filters last applied from the sheet (shown on the Filter pill).
  int _appliedFilterCount = 0;

  @override
  void initState() {
    super.initState();
    isDataFirstTime = false;

    final currentState = context.read<ProductListingBloc>().state;
    // Always fetch if state is initial OR if type is not search
    if (currentState is ProductListingInitial || widget.type != ProductListingType.search) {
      context.read<ProductListingBloc>().add(
        FetchListingProducts(
            type: widget.type,
            identifier: widget.identifier,
            sortType: 'default'),
      );
    }

    if (widget.isTheirMoreCategory &&
        widget.type == ProductListingType.category) {
      context
          .read<NestedCategoryBloc>()
          .add(FetchNestedCategory(slug: widget.identifier));
    }
    _currentSelectedIndex = 0;

    context.read<FilterBloc>().add(ClearAllFilters());
  }

  int get selectedFilterCount {
    return selectedFilters.values.where((selected) => selected).length;
  }

  void _showSortBottomSheet() {
    final currentState = context.read<ProductListingBloc>().state;
    final currentSortType = currentState is ProductListingLoaded
        ? currentState.currentSortType
        : SortType.relevance;

    CustomSortBottomSheet.show(
      context: context,
      currentSortType: currentSortType,
      onSortSelected: (SortOption selectedSort) {
        _applySorting(selectedSort);
      },
    );
  }

  void _applySorting(SortOption sortOption) {
    context.read<ProductListingBloc>().add(
      FetchSortedListingProducts(
        type: widget.type,
        identifier: widget.isTheirMoreCategory &&
            widget.type == ProductListingType.category &&
            selectedSubcategory.slug != null
            ? selectedSubcategory.slug!
            : widget.identifier,
        sortType: sortOption.apiValue,
      ),
    );
  }

  void _showFilterBottomSheet({
    required List<int> categoryIds,
    required List<int> brandsIds
  }) {

    CustomFilterBottomSheet.show(
      context: context,
      listingType: widget.type,
      categoryIds: categoryIds,
      brandsIds: brandsIds,
      value: widget.identifier,
      onApplyFilters: (category, brands, attribute) {
        final categorySlugs = category.map((e) => e.slug ?? '').toList();
        final brandSlugs = brands.map((e) => e.slug ?? '').toList();
        final attributeIds = attribute.map((e) => e.id!).toList();
        setState(() => _appliedFilterCount = categorySlugs.length + brandSlugs.length + attributeIds.length);
        context.read<ProductListingBloc>().add(FetchFilteredListingProducts(
          type: widget.type,
          identifier: widget.isTheirMoreCategory &&
              widget.type == ProductListingType.category &&
              selectedSubcategory.slug != null
              ? selectedSubcategory.slug!
              : widget.identifier,
          categorySlugs: categorySlugs,
          brandSlugs: brandSlugs,
          attributeIds: attributeIds,
        ));
      },
    );
  }

  /// The header location changed (#196): load this list again for the new place.
  void _onHeaderLocationChanged(UserLocation? location) {
    if (location == null || !mounted) return;
    context.read<ProductListingBloc>().add(
          FetchListingProducts(
              type: widget.type,
              identifier: widget.identifier,
              sortType: 'default'),
        );
    setState(() {
      _currentSelectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return CustomScaffold(
      showViewCart: true,
      backgroundColor: ds.bg,
      appBar: AppBar(
        backgroundColor: ds.surface,
        centerTitle: false,
        title: BlocListener<SubCategoryBloc, SubCategoryState>(
          listener: (BuildContext context, SubCategoryState state) {
            if (state is SubCategoryLoaded) {
              selectedSubcategory = state.subCategoryData.first;
            }
          },
          child: BlocBuilder<ProductListingBloc, ProductListingState>(
            builder: (BuildContext context, ProductListingState state) {

              if (state is ProductListingLoaded) {
                final currentIdentifier = widget.isTheirMoreCategory &&
                    selectedSubcategory.slug != null
                    ? selectedSubcategory.slug
                    : widget.identifier;

                if (currentIdentifier == widget.identifier &&
                    parentCategoryTotalCount == null) {
                  parentCategoryTotalCount = state.totalProducts;
                }

                totalProductsCount = totalProductsCount != state.totalProducts
                    ? state.totalProducts
                    : totalProductsCount;
                return _titleRow(
                  context,
                  count: AppLocalizations.of(context)?.itemsCount(totalProductsCount) ?? '$totalProductsCount items',
                );
              } else if (state is ProductListingFailed) {
                if (widget.type == ProductListingType.search) {
                  return _titleRow(
                    context,
                    count: AppLocalizations.of(context)?.shopItemsText(widget.totalProduct) ?? '${widget.totalProduct} items',
                  );
                }
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        titleSpacing: 0,
        actions: [
          if (widget.type != ProductListingType.search)
            IconButton(
              tooltip: MaterialLocalizations.of(context).searchFieldLabel,
              icon: const Icon(HeroiconsOutline.magnifyingGlass),
              onPressed: () {
                GoRouter.of(context).push(AppRoutes.search);
              },
            ),
        ],
      ),
      // #196: the products of the header location only: "choose your location" while none is chosen, a
      // new location loads the list again, and a search where nothing serves is "We're not here yet".
      body: HeaderLocationGate(
        onLocationChanged: _onHeaderLocationChanged,
        builder: (context, location) => widget.type == ProductListingType.search &&
                ServiceArea.cachedFor(location) == false
            ? const NotServedHerePage()
            : BlocConsumer<ProductListingBloc, ProductListingState>(
              listener: (BuildContext context, ProductListingState state) {
                if (state is ProductListingLoading) {
                  setState(() {
                    isDataFirstTime = true;
                  });
                }
              },
              builder: (BuildContext context, ProductListingState state) {
                if (state is ProductListingLoaded) {
                  final bool showSubcategorySidebar = widget.isTheirMoreCategory &&
                      context.read<NestedCategoryBloc>().state
                      is NestedCategoryLoaded &&
                      (context.read<NestedCategoryBloc>().state
                      as NestedCategoryLoaded)
                          .subCategoryData
                          .isNotEmpty;

                  return CustomRefreshIndicator(
                    onRefresh: () async {
                      context.read<ProductListingBloc>().add(
                        FetchListingProducts(
                            type: widget.type,
                            identifier: widget.identifier,
                            sortType: 'default'),
                      );
                      setState(() {
                        _currentSelectedIndex = 0;
                      });
                    },
                    child: NotificationListener<ScrollNotification>(
                        onNotification: (scrollInfo) {
                          if (scrollInfo is ScrollUpdateNotification &&
                              !state.hasReachedMax &&
                              scrollInfo.metrics.pixels >=
                                  scrollInfo.metrics.maxScrollExtent - 200) {
                            context.read<ProductListingBloc>().add(
                              FetchMoreListingProducts(
                                type: widget.type,
                                identifier: widget.identifier,
                              ),
                            );
                          }
                          return false;
                        },
                        // Tablets: a centred column of at most DsSize.maxPageWidth.
                        child: DsContent(
                          maxWidth: DsLayout.capFor(context, tablet: DsSize.maxPageWidth),
                          child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            children: [
                              // LEFT: Subcategory Sidebar (Conditional)
                              if (showSubcategorySidebar) ...[
                                categoryList(),
                                const SizedBox(width: 2),
                              ],

                              // RIGHT: Product Grid (Always present)
                              Expanded(
                                child: Container(
                                  color: ds.surface,
                                  child: Column(
                                    children: [
                                      // Filter / sort pills
                                      Align(
                                        alignment: AlignmentDirectional.centerStart,
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: DsSpace.lg, vertical: DsSpace.xs),
                                          child: Row(
                                            children: [
                                              CustomFilterSortBtnWidget(
                                                onTap: () => _showFilterBottomSheet(
                                                    categoryIds: state.categoryIds ?? [],
                                                    brandsIds: state.brandIds ?? []
                                                ),
                                                buttonName: _appliedFilterCount > 0
                                                    ? '${AppLocalizations.of(context)?.shopFilter ?? 'Filter'} · $_appliedFilterCount'
                                                    : AppLocalizations.of(context)?.shopFilter ?? 'Filter',
                                                iconData: RemixIcons.equalizer_3_line,
                                                selected: _appliedFilterCount > 0,
                                              ),
                                              const SizedBox(width: DsSpace.sm),
                                              CustomFilterSortBtnWidget(
                                                onTap: _showSortBottomSheet,
                                                buttonName: state.currentSortType == SortType.relevance
                                                    ? AppLocalizations.of(context)?.sort ?? 'Sort'
                                                    : SortOption.sortOptions
                                                        .firstWhere((o) => o.type == state.currentSortType,
                                                            orElse: () => SortOption.sortOptions.first)
                                                        .localizedName(AppLocalizations.of(context)),
                                                iconData: HeroiconsOutline.arrowsUpDown,
                                                selected: state.currentSortType != SortType.relevance,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      Divider(height: 1, thickness: 1, color: ds.divider),

                                      // Product List with dynamic grid columns
                                      productList(
                                        productData: state.productList,
                                        isFilterLoading: state.isFilterLoading,
                                        hasReachedMax: state.hasReachedMax,
                                        isLoading: state.isLoading,
                                        crossAxisCount: _columns(context, showSubcategorySidebar),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ))),
                  );
                }
                if (state is ProductListingLoading) {
                  return Container(
                    color: ds.surface,
                    child: DsContent(
                      maxWidth: DsLayout.capFor(context, tablet: DsSize.maxPageWidth),
                      child: productListShimmer(_columns(context, false)),
                    ),
                  );
                } else if (state is ProductListingFailed) {
                  if (widget.type == ProductListingType.search) {
                    return const NoSearchPage();
                  } else {
                    return NoProductPage(
                      onRetry: () {},
                    );
                  }
                }
                return const SizedBox.shrink();
              },
            ),
      ),
    );
  }

  /// App bar title: the category picture tile (not for store / search / featured lists), the name and
  /// the item count under it.
  /// Product columns: 2 on phones; tablets 3 (portrait) / 5 (landscape; 4 beside the sub-category rail),
  /// so the cards stay about as wide as on the store page (~200-230dp).
  int _columns(BuildContext context, bool withSidebar) =>
      DsLayout.columns(context, phone: 2, tablet: 3, wide: withSidebar ? 4 : 5);

  Widget _titleRow(BuildContext context, {required String count}) {
    final ds = context.ds;
    final showLogo = widget.type != ProductListingType.store &&
        widget.type != ProductListingType.search &&
        widget.type != ProductListingType.featuredSection &&
        // #224: no header logo when the server sent only its grey "LOGO" placeholder.
        !isServerPlaceholderImage(widget.logo);
    return Row(
      children: [
        if (!(ModalRoute.of(context)?.canPop ?? false)) const SizedBox(width: DsSpace.lg),
        if (showLogo)
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(color: ds.bg, borderRadius: DsRadius.tileAll),
            alignment: Alignment.center,
            child: CustomImageContainer(
              imagePath: widget.logo,
              height: 30,
              fit: BoxFit.contain,
            ),
          ),
        if (widget.type != ProductListingType.store && widget.type != ProductListingType.search)
          const SizedBox(width: DsSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: ds.textStrong,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
              Text(
                count,
                style: TextStyle(
                  fontSize: 12,
                  color: ds.textMuted,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget productList({
    required List<ProductData> productData,
    required bool isFilterLoading,
    required bool hasReachedMax,
    required bool isLoading,
    required int crossAxisCount,
  }) {
    return Expanded(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildContent(
            productData, isFilterLoading, hasReachedMax, crossAxisCount),
      ),
    );
  }

  Widget _buildContent(
      List<ProductData> productData,
      bool isFilterLoading,
      bool hasReachedMax,
      int crossAxisCount,
      ) {
    if (isFilterLoading) {
      return productListShimmer(
        crossAxisCount,
        key: const ValueKey('shimmer'),
      );
    }

    if (productData.isEmpty) {
      return const NoProductPage(
        key: ValueKey('no_product'),
      );
    }

    return _buildProductGrid(
      productData,
      hasReachedMax,
      crossAxisCount,
      key: widget.type == ProductListingType.search
          ? const ValueKey('product_grid_search')
          : const ValueKey('product_grid_normal'),
    );
  }

  static const double _gridPadding = DsSpace.md;
  static const double _gridSpacing = DsSpace.sm;

  /// Height of one grid cell: the edge-to-edge picture (0.8 of the card width) plus the text block the shared
  /// product card reserves under it.
  double _cellExtent(double gridWidth, int crossAxisCount, [List<ProductData>? products]) {
    final cardWidth = (gridWidth - 2 * _gridPadding - (crossAxisCount - 1) * _gridSpacing) / crossAxisCount;
    final info = products == null || products.isEmpty
        ? DsProductCard.infoReserve
        : productGridInfoExtent(context, products);
    return info + cardWidth * 0.8;
  }

  Widget _buildProductGrid(
      List<ProductData> productData,
      bool hasReachedMax,
      int crossAxisCount, {
        Key? key,
      }) {
    return LayoutBuilder(
      key: key,
      builder: (context, constraints) {
        // Rows, not a fixed-extent grid: each row is as tall as its own cards need, so a row without ETA /
        // rating has no empty band under the price (owner, 3 Dec 2026).
        final itemCount = hasReachedMax ? productData.length : productData.length + crossAxisCount;
        final rowCount = (itemCount / crossAxisCount).ceil();
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            _gridPadding,
            _gridPadding,
            _gridPadding,
            DsCartBar.reservedHeight,
          ),
          itemCount: rowCount,
          itemBuilder: (context, row) {
            final start = row * crossAxisCount;
            final end = (start + crossAxisCount).clamp(0, itemCount);
            final rowProducts =
                productData.sublist(start.clamp(0, productData.length), end.clamp(0, productData.length));
            return Padding(
              padding: EdgeInsets.only(bottom: row == rowCount - 1 ? 0 : _gridSpacing),
              child: SizedBox(
                height: _cellExtent(constraints.maxWidth, crossAxisCount, rowProducts),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int c = 0; c < crossAxisCount; c++) ...[
                      if (c > 0) const SizedBox(width: _gridSpacing),
                      Expanded(
                        child: start + c < itemCount
                            ? _buildGridItem(productData, start + c, crossAxisCount)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildGridItem(
      List<ProductData> productData,
      int index,
      int crossAxisCount,
      ) {
    if (index >= productData.length) {
      return productShimmer();
    }

    final product = productData[index];
    final card = CustomProductCard(
      productId: product.id,
      productImage: product.mainImage,
      productName: product.title,
      productSlug: product.slug,
      productPrice: product.variants.first.price.toString(),
      specialPrice: product.variants.first.specialPrice.toString(),
      estimatedDeliveryTime: product.estimatedDeliveryTime.toString(),
      assetImage: '',
      productTags: product.tags,
      ratings: double.parse(product.ratings.toString()),
      ratingCount: product.ratingCount,
      isSponsored: product.isSponsored,
      badge: product.badge,
      onCardTap: product.isSponsored
          ? () => context.read<AdClickBloc>().add(RecordClick(
                campaignId: product.campaignId,
                visitorKey: product.visitorKey,
              ))
          : null,
      onAddToCart: () {
        if (product.variants.length > 1 || product.variants.any((v) => v.addonGroups.isNotEmpty == true)) {
          showVariantBottomSheetWithAddons(
            variantsList: product.variants,
            productData: product,
            productImage: product.mainImage,
            quantityStepSize: product.quantityStepSize,
            context: context,
          );
        } else {
          final item = UserCart(
              productId: product.id.toString(),
              variantId: product.variants
                  .firstWhere((variant) => variant.isDefault)
                  .id
                  .toString(),
              variantName: product.variants
                  .firstWhere((variant) => variant.isDefault)
                  .title
                  .toString(),
              vendorId: product.variants
                  .firstWhere((variant) => variant.isDefault)
                  .storeId
                  .toString(),
              name: product.title,
              image: product.mainImage,
              price: product.variants
                  .firstWhere((variant) => variant.isDefault)
                  .specialPrice
                  .toDouble(),
              originalPrice: product.variants
                  .firstWhere((variant) => variant.isDefault)
                  .price
                  .toDouble(),
              quantity: product.quantityStepSize,
              serverCartItemId: null,
              syncAction: CartSyncAction.add,
              updatedAt: DateTime.now(),
              minQty: product.minimumOrderQuantity,
              maxQty: product.totalAllowedQuantity,
              isOutOfStock: product.variants
                  .firstWhere((variant) => variant.isDefault)
                  .stock <=
                  0,
              isSynced: false);
          context.read<CartBloc>().add(AddToCart(item: item, context:  context));
        }
      },
      variantCount: product.variants.length,
      onVariantSelectorRequested: product.variants.length > 1
          ? () => showVariantBottomSheetWithAddons(
        variantsList: product.variants,
        productData: product,
        productImage: product.mainImage,
        quantityStepSize: product.quantityStepSize,
        context: context,
      )
          : null,
      isStoreOpen: product.storeStatus?.isOpen ?? true,
      isWishListed: product.favorite.isNotEmpty,
      productVariantId:
      product.variants.firstWhere((variant) => variant.isDefault).id,
      storeId:
      product.variants.firstWhere((variant) => variant.isDefault).storeId,
      wishlistItemId: product.favorite.isNotEmpty ? product.favorite.first.id ?? 0 : 0,
      totalStocks:
      product.variants.firstWhere((variant) => variant.isDefault).stock,
      imageFit: product.imageFit,
      quantityStepSize: product.quantityStepSize,
      minQty: product.minimumOrderQuantity,
      totalAllowedQuantity: product.totalAllowedQuantity,
      indicator: product.indicator,
    );

    if (product.isSponsored && product.campaignId > 0) {
      return AdVisibilityObserver(
        campaignId: product.campaignId,
        visitorKey: product.visitorKey,
        child: card,
      );
    }

    return card;
  }

  Widget productListShimmer(int crossAxisCount, {Key? key}) {
    return LayoutBuilder(
      key: key,
      builder: (context, constraints) => GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(_gridPadding),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: _gridSpacing,
          mainAxisSpacing: _gridSpacing,
          mainAxisExtent: _cellExtent(constraints.maxWidth, crossAxisCount),
        ),
        itemCount: crossAxisCount * 4,
        itemBuilder: (context, index) => productShimmer(),
      ),
    );
  }

  /// Placeholder of one product card (picture, name, price) while the next page loads.
  Widget productShimmer() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DsSkeleton(
            width: double.infinity,
            height: double.infinity,
            borderRadius: DsRadius.cardAll,
          ),
        ),
        SizedBox(height: DsSpace.sm),
        DsSkeleton(width: double.infinity, height: 14),
        SizedBox(height: DsSpace.xs),
        DsSkeleton(width: 90, height: 14),
        SizedBox(height: DsSpace.sm),
        DsSkeleton(width: 70, height: 16),
      ],
    );
  }

  Widget categoryList() {
    final ds = context.ds;
    return BlocBuilder<NestedCategoryBloc, NestedCategoryState>(
      builder: (context, state) {
        if (state is NestedCategoryLoaded) {
          final subcategories = state.subCategoryData;
          // Ensure we have a selected category
          if (state.subCategoryData.isNotEmpty) {
            if (selectedSubcategory.id == null) {
              selectedSubcategory = state.subCategoryData.first;
              _currentSelectedIndex = 0;
            }
            return Container(
              width: 84,
              color: ds.surface,
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
                itemCount: subcategories.length + 1,
                itemBuilder: (context, index) {
                  // Index 0 = "All" button
                  if (index == 0) {
                    final bool isAllSelected = _currentSelectedIndex == 0;
                    return _buildAllCategoryItem(isAllSelected);
                  }

                  // Otherwise, normal subcategory
                  final subcategory = subcategories[index - 1];
                  final bool isSelected = _currentSelectedIndex == index;

                  return _buildSubcategoryItem(
                    subcategory: subcategory,
                    isSelected: isSelected,
                    index: index,
                  );
                },
              ),
            );
          } else {
            return const SizedBox.shrink();
          }
        }
        return const SizedBox.shrink();
      },
    );
  }

  /// One entry of the sub-category rail: picture on a soft square, 2-line name, a brand bar on the
  /// inner edge when selected.
  Widget _railItem({
    required Widget picture,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final ds = context.ds;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
              padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm, vertical: DsSpace.sm),
              color: isSelected ? ds.brandSoft : Colors.transparent,
              child: Column(
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: isSelected ? ds.surface : ds.bg,
                      borderRadius: DsRadius.tileAll,
                    ),
                    alignment: Alignment.center,
                    child: picture,
                  ),
                  const SizedBox(height: DsSpace.xs),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.2,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? ds.onBrandSoft : ds.text,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              PositionedDirectional(
                top: DsSpace.sm,
                end: 0,
                bottom: DsSpace.sm,
                child: Container(
                  width: 4,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadiusDirectional.horizontal(start: Radius.circular(4)),
                    color: ds.brand,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllCategoryItem(bool isSelected) {
    return _railItem(
      picture: const CustomImageContainer(
        imagePath: 'assets/images/icons/shopping-basket.png',
        height: 34,
      ),
      label: AppLocalizations.of(context)?.all ?? "All",
      isSelected: isSelected,
      onTap: () {
        setState(() {
          _currentSelectedIndex = 0;
        });

        // Fetch products for the main category (not a sub-slug)
        context.read<ProductListingBloc>().add(
          FetchSortedListingProducts(
            type: ProductListingType.category,
            identifier: widget.identifier, // Original parent slug
            sortType: 'default',
          ),
        );
      },
    );
  }

  Widget _buildSubcategoryItem({
    required CategoryData subcategory,
    required bool isSelected,
    required int index,
  }) {
    return _railItem(
      picture: CustomImageContainer(
        imagePath: subcategory.image!,
        height: 34,
      ),
      label: subcategory.title ?? '',
      isSelected: isSelected,
      onTap: () {
        if (subcategory.subcategoryCount! > 0) {
          GoRouter.of(context).push(AppRoutes.productListing, extra: {
            'isTheirMoreCategory': true,
            'title': subcategory.title,
            'logo': subcategory.image,
            'totalProduct': subcategory.productCount,
            'type': ProductListingType.category,
            'identifier': subcategory.slug,
          });
        } else {
          setState(() {
            selectedSubcategory = subcategory;
            _currentSelectedIndex = index;
          });

          context.read<ProductListingBloc>().add(
            FetchSortedListingProducts(
              type: ProductListingType.category,
              identifier: subcategory.slug ?? '',
              sortType: 'default',
            ),
          );
        }
      },
    );
  }
}

class FilterCategory {
  final String title;
  final List<String> options;

  FilterCategory({
    required this.title,
    required this.options,
  });
}
