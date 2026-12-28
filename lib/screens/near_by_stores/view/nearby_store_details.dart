import 'package:flutter/material.dart' as material show Badge;
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_top_address_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:aasyou/model/sorting_model/sorting_model.dart';
import 'package:aasyou/screens/near_by_stores/bloc/store_detail/store_detail_bloc.dart';
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:aasyou/screens/near_by_stores/utils/store_page_info.dart';
import 'package:aasyou/screens/near_by_stores/widgets/pickup_only_tag.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_category_tabs.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_header_parts.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_voice_search.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_listing_page/bloc/filter/filter_bloc.dart';
import 'package:aasyou/screens/product_listing_page/bloc/filter/filter_event.dart';
import 'package:aasyou/screens/product_listing_page/bloc/filter_product/filter_product_bloc.dart';
import 'package:aasyou/screens/product_listing_page/bloc/filter_product/filter_product_event.dart';
import 'package:aasyou/screens/product_listing_page/bloc/filter_product/filter_product_state.dart';
import 'package:aasyou/screens/product_listing_page/bloc/product_listing/product_listing_bloc.dart';
import 'package:aasyou/screens/product_listing_page/model/filter_product_model.dart';
import 'package:aasyou/screens/product_listing_page/model/product_listing_type.dart';
import 'package:aasyou/screens/product_listing_page/widgets/custom_filter_sort_btn_widget.dart';
import 'package:aasyou/utils/widgets/bottom_variant_selector_with_addons.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/utils/widgets/custom_product_card.dart';
import 'package:aasyou/utils/widgets/recommend_badge.dart';
import 'package:aasyou/utils/widgets/custom_refresh_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/screens/store_follow/bloc/store_follow_bloc.dart';
import 'package:aasyou/config/api_base_helper.dart';
import 'package:aasyou/config/global.dart';
import 'package:aasyou/config/settings_data_instance.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/utils/widgets/custom_shimmer.dart';
import 'package:aasyou/utils/widgets/custom_sorting_bottom_sheet.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';
import 'package:remixicon/remixicon.dart';
import '../../../bloc/user_cart_bloc/user_cart_bloc.dart';
import '../../../bloc/user_cart_bloc/user_cart_event.dart';
import '../../../bloc/user_cart_bloc/user_cart_state.dart';
import 'dart:math' as math;
import '../../../config/helper.dart';
import '../../../model/user_cart_model/cart_sync_action.dart';
import '../../../model/user_cart_model/user_cart.dart';
import '../../../utils/widgets/custom_filter_bottom_sheet.dart';
import '../../ad_campaign/bloc/ad_click_bloc/ad_click_bloc.dart';
import '../../ad_campaign/widgets/ad_visibility_observer.dart';
import '../widgets/store_reviews_sheet.dart';
import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/utils/store_name_display.dart';

/// The store (shop) page, laid out like the client's "dukan" mockup (Dec 2026): search-in-store top bar with
/// voice search and the cart, cover photo with the store card over it, Call / WhatsApp / Share / Follow, then
/// the shop's category tabs (pinned while the products scroll; a left / right swipe on the products moves
/// between them) and the product grid with the View cart bar.
class NearbyStoreDetails extends StatelessWidget {
  final String storeSlug;
  final String storeName;

  const NearbyStoreDetails({
    super.key,
    required this.storeSlug,
    required this.storeName,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => StoreDetailBloc()
            ..add(FetchStoreDetail(storeSlug: storeSlug)),
        ),
        BlocProvider(
          create: (_) => ProductListingBloc()
            ..add(
              FetchListingProducts(
                type: ProductListingType.store,
                storeSlug: storeSlug,
                identifier: storeSlug,
              ),
            ),
        ),
        // The shop's categories for the tabs: the same `products/sidebar-filters?type=store` answer the
        // filter sheet lists. Page-local, so the sheet's own (global) bloc is untouched.
        BlocProvider(
          create: (ctx) => FilterProductBloc()
            ..add(FetchFilterData(context: ctx, filterType: ProductListingType.store, value: storeSlug)),
        ),
      ],
      child: _NearbyStoreDetailsView(
        storeSlug: storeSlug,
        storeName: storeName,
      ),
    );
  }
}

class _NearbyStoreDetailsView extends StatefulWidget {
  final String storeSlug;
  final String storeName;

  const _NearbyStoreDetailsView({
    required this.storeSlug,
    required this.storeName,
  });

  @override
  State<_NearbyStoreDetailsView> createState() => _NearbyStoreDetailsState();
}

class _NearbyStoreDetailsState extends State<_NearbyStoreDetailsView> {
  /// How far the store card reaches up over the cover photo.
  // Client, 3 Dec 2026 (#165): the whole banner must show, so the store card sits under it, not over it.
  static const double _cardOverlap = 0;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _headerKey = GlobalKey();
  final GlobalKey _tabsKey = GlobalKey();

  /// Width of the scrolling column (header + products): the screen on phones; on tablets the page cap
  /// (DsSize.maxPageWidth) minus the category pane when it shows. Set by [_buildScrollableContent].
  double _mainWidth = 0;
  late final StoreVoiceSearch _voiceSearch = StoreVoiceSearch(onResult: _onVoiceResult);
  bool isSearchInStore = false;
  bool isSubmitted = false;

  /// Selected category tab: 0 = All products, i = the i-th store category, -1 = several categories picked in
  /// the filter sheet (no tab underlined).
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    context.read<FilterBloc>().add(ClearAllFilters());
  }

  void _showFilterBottomSheet({
    required List<int> categoryIds,
    required List<int> brandsIds
  }) {

    CustomFilterBottomSheet.show(
      context: context,
      listingType: ProductListingType.store,
      categoryIds: categoryIds,
      brandsIds: brandsIds,
      value: widget.storeSlug,
      onApplyFilters: (category, brands, attribute) {
        final categorySlugs = category.map((e) => e.slug ?? '').toList();
        final brandSlugs = brands.map((e) => e.slug ?? '').toList();
        final attributeIds = attribute.map((e) => e.id!).toList();
        _syncTabWithSheet(categorySlugs);
        _clearSearchField();
        context.read<ProductListingBloc>().add(FetchFilteredListingProducts(
          type: ProductListingType.store,
          identifier: widget.storeSlug,
          // Without the store the zone-wide product endpoint filtered every shop's products.
          storeSlug: widget.storeSlug,
          categorySlugs: categorySlugs,
          brandSlugs: brandSlugs,
          attributeIds: attributeIds,
        ));
      },
    );
  }

  @override
  void dispose() {
    _voiceSearch.dispose();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<ProductListingBloc>().state;
      if (state is ProductListingLoaded && !state.hasReachedMax) {
        context.read<ProductListingBloc>().add(
          FetchMoreListingProducts(
            type: ProductListingType.store,
            storeSlug: widget.storeSlug,
            identifier: _searchController.text.trim(),
            isSearchInStore: isSearchInStore,
          ),
        );
      }
    }
  }

  void _applySorting(SortOption sortOption) {
    context.read<ProductListingBloc>().add(
      FetchSortedListingProducts(
        type: ProductListingType.store,
        storeSlug: widget.storeSlug,
        identifier: _searchController.text.trim(),
        sortType: sortOption.apiValue,
        isSearchInStore: isSearchInStore,
      ),
    );
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    isSearchInStore = query.isNotEmpty;
    // A search starts from the whole shop (the listing bloc drops its filters for it).
    if (_selectedTab != 0) setState(() => _selectedTab = 0);
    context.read<FilterBloc>().add(ClearAllFilters());

    context.read<ProductListingBloc>().add(
      FetchListingProducts(
        type: ProductListingType.store,
        storeSlug: widget.storeSlug,
        identifier: query,
        isSearchInStore: isSearchInStore,
      ),
    );
  }

  void _onVoiceResult(String words) {
    if (!mounted) return;
    _searchController.text = words;
    setState(() {
      isSearchInStore = true;
      isSubmitted = true;
    });
    _performSearch();
  }

  /// Empties the search field without fetching (a tab or the filter sheet replaces the search results).
  void _clearSearchField() {
    if (_searchController.text.isEmpty && !isSubmitted && !isSearchInStore) return;
    setState(() {
      _searchController.clear();
      isSearchInStore = false;
      isSubmitted = false;
    });
  }

  // ── Category tabs ─────────────────────────────────────────────────────────

  /// The shop's categories from the page-local sidebar-filters answer (title + slug, server order).
  List<FilterCategories> _categoriesOf(FilterProductState state) {
    if (state is! FilterProductLoaded) return const [];
    return state.filterCategories
        .where((c) => c.enabled != false && (c.slug ?? '').isNotEmpty && (c.title ?? '').trim().isNotEmpty)
        .toList();
  }

  List<FilterCategories> get _categories => _categoriesOf(context.read<FilterProductBloc>().state);

  void _selectTab(int index) {
    final categories = _categories;
    if (index < 0 || index > categories.length || index == _selectedTab) return;
    final String? slug = index == 0 ? null : categories[index - 1].slug;
    setState(() => _selectedTab = index);
    _clearSearchField();
    _syncSheetWithTab(slug);
    final listing = context.read<ProductListingBloc>();
    listing.add(storeCategoryFilterEvent(
      storeSlug: widget.storeSlug,
      categorySlug: slug,
      brandSlugs: listing.appliedBrandSlugs,
      attributeIds: listing.appliedAttributeIds,
    ));
    _scrollProductsToTop();
  }

  void _onSwipe(int direction) {
    final count = _categories.length + 1;
    if (count < 2) return;
    final target = storeSwipeTarget(_selectedTab, count, next: direction > 0);
    if (target == _selectedTab) return;
    HapticFeedback.selectionClick();
    _selectTab(target);
  }

  /// The filter sheet ticks the tab's category (and only it), so the sheet and the tabs agree.
  void _syncSheetWithTab(String? slug) {
    final filter = context.read<FilterBloc>();
    final picked = Set<String>.of(filter.state.selectedCategorySlugs);
    for (final s in picked) {
      if (s != slug) filter.add(ToggleCategorySelection(s));
    }
    if (slug != null && !picked.contains(slug)) filter.add(ToggleCategorySelection(slug));
    filter.add(ApplyFilters());
  }

  /// After the filter sheet: underline the one category it picked, "All products" for none, no tab for several.
  void _syncTabWithSheet(List<String> categorySlugs) {
    final slugs = categorySlugs.where((s) => s.isNotEmpty).toList();
    int tab;
    if (slugs.isEmpty) {
      tab = 0;
    } else if (slugs.length == 1) {
      final i = _categories.indexWhere((c) => c.slug == slugs.first);
      tab = i < 0 ? -1 : i + 1;
    } else {
      tab = -1;
    }
    if (tab != _selectedTab) setState(() => _selectedTab = tab);
  }

  /// A new category starts at its first products: if the page is scrolled past the header, go back to where
  /// the tabs pin.
  void _scrollProductsToTop() {
    final header = _headerKey.currentContext?.findRenderObject() as RenderBox?;
    if (header == null || !header.hasSize || !_scrollController.hasClients) return;
    final pinAt = header.size.height;
    if (_scrollController.offset > pinAt) _scrollController.jumpTo(pinAt);
  }

  /// A swipe counts only when it starts on the products (below the tab row), not on the header.
  bool _startsOnProducts(Offset globalPosition) {
    final tabs = _tabsKey.currentContext?.findRenderObject() as RenderBox?;
    if (tabs == null || !tabs.attached || !tabs.hasSize) return false;
    return globalPosition.dy >= tabs.localToGlobal(Offset(0, tabs.size.height)).dy;
  }

  // ── Page ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return CustomScaffold(
      backgroundColor: ds.bg,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        leading: _buildBackButton(),
        leadingWidth: DsSize.tapTarget + DsSpace.xs,
        // Tablets: a form-width search field, not one across the whole bar.
        title: context.isTablet
            ? Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: DsSize.maxFormWidth),
                  child: _buildSearchBar(),
                ),
              )
            : _buildSearchBar(),
        titleSpacing: 0,
        backgroundColor: ds.surface,
        actions: [
          _buildCartAction(),
          const SizedBox(width: 6),
        ],
      ),
      body: _buildBody(),
    );
  }

  /// Back to the previous page; a store opened as the first page (nothing under it) goes home instead.
  Widget _buildBackButton() {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: DsSpace.xs),
      child: IconButton(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: ds.textStrong),
        onPressed: () {
          final router = GoRouter.of(context);
          if (router.canPop()) {
            router.pop();
          } else {
            router.go(AppRoutes.home);
          }
        },
      ),
    );
  }

  Widget _buildCartAction() {
    final ds = context.ds;
    return IconButton(
      tooltip: AppLocalizations.of(context)?.cart ?? 'Cart',
      onPressed: () => GoRouter.of(context).push(AppRoutes.cart),
      icon: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          int itemCount = 0;
          if (state is CartLoaded) {
            itemCount = state.totalItems;
          }
          return material.Badge(
            isLabelVisible: itemCount > 0,
            label: Text(
              itemCount > 9 ? '9+' : itemCount.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                height: 1.0,
              ),
            ),
            backgroundColor: ds.errorFill,
            textColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              HeroiconsOutline.shoppingCart,
              color: ds.textStrong,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    return BlocBuilder<StoreDetailBloc, StoreDetailState>(
      buildWhen: (a, b) => b is StoreDetailLoaded,
      builder: (context, storeState) {
        // Deep links and notifications open the page without a name; use the loaded store's.
        final loadedName = storeState is StoreDetailLoaded ? (storeState.storeData.name ?? '') : '';
        final name = (widget.storeName.trim().isNotEmpty ? widget.storeName : loadedName).toStoreDisplayName();
        final hint = name.isEmpty
            ? (l10n?.search ?? 'Search')
            : (l10n?.searchInStore(name) ?? 'Search in $name');
        return Container(
          margin: const EdgeInsetsGeometry.directional(end: 4),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, _) {
              return DsSearchField(
                controller: _searchController,
                fillColor: ds.bg,
                hint: hint,
                trailing: value.text.isEmpty
                    ? IconButton(
                        tooltip: l10n?.a11yVoiceSearch ?? 'Voice search',
                        icon: Icon(HeroiconsOutline.microphone, size: 22, color: ds.textStrong),
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          _voiceSearch.start(context);
                        },
                      )
                    : IconButton(
                        // Named after what a tap does: clear a submitted search, otherwise run the search.
                        tooltip: isSubmitted
                            ? (l10n?.a11yClearText ?? 'Clear text')
                            : (l10n?.search ?? 'Search'),
                        icon: Icon(isSubmitted ? Icons.close : Icons.arrow_forward_rounded,
                            color: ds.textMuted),
                        onPressed: () {
                          setState(() {
                            if (isSubmitted) {
                              isSubmitted = false;
                              isSearchInStore = false;
                              _searchController.clear();
                              _performSearch();
                            } else if (_searchController.text.isNotEmpty) {
                              isSearchInStore = true;
                              isSubmitted = true;
                              _performSearch();
                            }
                          });
                          FocusScope.of(context).unfocus();
                        },
                      ),
                onSubmitted: (_) {
                  setState(() {
                    isSearchInStore = _searchController.text.trim().isNotEmpty;
                    isSubmitted = true;
                  });
                  _performSearch();
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    return BlocConsumer<StoreDetailBloc, StoreDetailState>(
      listener: (context, state) {},
      builder: (context, storeState) {
        if (storeState is StoreDetailLoading) {
          return const CustomCircularProgressIndicator();
        }
        if (storeState is StoreDetailFailed) {
          return NoProductPage(onRetry: () {
            context.read<StoreDetailBloc>().add(FetchStoreDetail(storeSlug: widget.storeSlug));
            _performSearch();
          });
        }
        if (storeState is StoreDetailLoaded) {
          return BlocBuilder<FilterProductBloc, FilterProductState>(
            builder: (context, filterState) =>
                _buildScrollableContent(storeState.storeData, _categoriesOf(filterState)),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  /// Non-blocking notice for browse-only shared store links: the viewer's
  /// location is outside this store's delivery zones. Store + catalog stay
  /// viewable (grid falls back to the location-free store-wise API).
  Widget _buildDeliveryUnavailableBanner() {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, 0),
      padding: const EdgeInsets.only(left: DsSpace.md, top: DsSpace.xs, bottom: DsSpace.xs),
      decoration: BoxDecoration(
        color: ds.errorSoft,
        borderRadius: DsRadius.cardAll,
      ),
      child: Row(
        children: [
          Icon(Icons.location_off_outlined, color: ds.error, size: 20),
          const SizedBox(width: DsSpace.sm),
          Expanded(
            child: Text(
              l10n.deliveryNotAvailableAtThisLocation,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ds.error,
                height: 1.3,
              ),
            ),
          ),
          TextButton(
            onPressed: () => showHomeLocationBottomSheet(context),
            style: TextButton.styleFrom(
              foregroundColor: ds.error,
              minimumSize: const Size(DsSize.tapTarget, DsSize.tapTarget),
            ),
            child: Text(
              l10n.changeLocation,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollableContent(StoreData store, List<FilterCategories> categories) {
    // Seed the Shop-Follow controller with the server snapshot so the
    // header heart and follower count stay in sync with every other card
    // (popular shop strip, listing banner, map popup, browse strip).
    final int? storeId = store.id;
    if (storeId != null) {
      StoreFollowController.instance.seedFromStore(
        storeId: storeId,
        isFollowed: store.isFollowed,
        followersCount: store.followersCount,
      );
    }
    final l10n = AppLocalizations.of(context);
    final showTabs = categories.isNotEmpty;
    final int selectedTab = _selectedTab > categories.length ? 0 : _selectedTab;
    final String categoriesLine = storeCategoriesLine(categories.map((c) => c.title));
    // Landscape tablets: the categories move into a vertical pane left of the products.
    final bool showPane = showTabs && context.isExpanded;
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double pageWidth = context.isTablet ? math.min(screenWidth, DsSize.maxPageWidth) : screenWidth;
    _mainWidth = showPane ? pageWidth - StoreCategoryPane.width - 1 : pageWidth;
    final List<String> tabLabels = [
      l10n?.storeAllProducts ?? 'All products',
      for (final c in categories) c.title!.trim(),
    ];

    final Widget page = StoreCategorySwipe(
      enabled: showTabs && !showPane,
      allowStart: _startsOnProducts,
      onSwipe: _onSwipe,
      child: CustomRefreshIndicator(
        onRefresh: () async {
          context.read<ProductListingBloc>().add(
            FetchMoreListingProducts(
              type: ProductListingType.store,
              storeSlug: widget.storeSlug,
              identifier: _searchController.text.trim(),
              isSearchInStore: isSearchInStore,
            ),
          );
        },
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                key: _headerKey,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Browse-only shared link: viewer's location is outside this
                  // store's delivery zones — page stays viewable, ordering gated.
                  if (store.sameLocation == false) _buildDeliveryUnavailableBanner(),
                  _buildStoreHero(store, categoriesLine),
                  const SizedBox(height: DsSpace.md),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
                    child: _buildActionButtonsRow(store),
                  ),
                  const SizedBox(height: DsSpace.md),
                ],
              ),
            ),
            if (showTabs && !showPane)
              PinnedHeaderSliver(
                child: StoreCategoryTabs(
                  key: _tabsKey,
                  labels: tabLabels,
                  selectedIndex: selectedTab,
                  onSelected: _selectTab,
                ),
              ),
            BlocBuilder<ProductListingBloc, ProductListingState>(
              builder: (context, state) => SliverMainAxisGroup(slivers: _buildProductSlivers(state)),
            ),
          ],
        ),
      ),
    );
    if (!context.isTablet) return page;
    return DsContent(
      maxWidth: DsSize.maxPageWidth,
      child: !showPane
          ? page
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: StoreCategoryPane.width,
                  child: StoreCategoryPane(labels: tabLabels, selectedIndex: selectedTab, onSelected: _selectTab),
                ),
                VerticalDivider(width: 1, thickness: 1, color: context.ds.divider),
                Expanded(child: page),
              ],
            ),
    );
  }

  /// Cover photo with the recommended badge, and the store card over its lower edge.
  Widget _buildStoreHero(StoreData store, String categoriesLine) {
    final ds = context.ds;
    // The main column's width (the store page is two-pane on landscape tablets).
    final double width = _mainWidth - DsSpace.lg * 2;
    // The seller's banner is 2:1; show all of it (client, #165: "banner pura dikhana chahiye"). Tablets cap it.
    final double coverHeight = math.min(width / 2, isTablet(context) ? 320.0 : 260.0);

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.sm, DsSpace.lg, 0),
          child: ClipRRect(
            borderRadius: DsRadius.cardAll,
            child: SizedBox(
              height: coverHeight,
              width: double.infinity,
              child: store.banner?.isNotEmpty == true
                  ? CustomImageContainer(
                      imagePath: store.banner!,
                      fit: BoxFit.cover,
                      memCacheWidth: 1200,
                    )
                  : ColoredBox(
                      color: ds.brandSoft,
                      child: Center(
                        child: Icon(Icons.storefront_rounded, size: 48, color: ds.brandText),
                      ),
                    ),
            ),
          ),
        ),
        if (store.isRecommended ?? false)
          const PositionedDirectional(
            top: DsSpace.sm + 10,
            end: DsSpace.lg + 10,
            child: RecommendBadge(),
          ),
        // The card is laid out (not positioned) under the cover's lower edge, so the Stack is as tall as
        // cover + card and the whole card takes taps.
        Padding(
          padding: EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.sm + coverHeight + DsSpace.sm - _cardOverlap, DsSpace.lg, 0),
          child: _buildStoreInfoCard(store, categoriesLine),
        ),
      ],
    );
  }

  Widget _buildStoreInfoCard(StoreData store, String categoriesLine) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final int? storeId = store.id;
    final double rating = double.tryParse(store.avgStoreRating ?? '') ?? 0;
    final int totalStoreFeedback = store.totalStoreFeedback ?? 0;
    final double distance = store.distance ?? 0;
    final bool isOpen = store.status?.isOpen == true;
    final String name = store.name?.toStoreDisplayName() ?? (l10n?.shopUnknownStore ?? 'Unknown Store');
    // The categories the shop sells; the shop's own description when the categories are not known.
    final String subtitle = categoriesLine.isNotEmpty ? categoriesLine : (store.description ?? '').trim();
    final String address = (store.address ?? '').trim();
    final String distanceText = distance > 0 ? '${distance.toStringAsFixed(1)} km' : '';
    final String? lat = store.latitude;
    final String? lng = store.longitude;
    final bool canDirect = lat != null && lng != null && lat.isNotEmpty && lng.isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(DsSpace.md + 2, DsSpace.md + 2, DsSpace.md + 2, DsSpace.sm),
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.cardAll,
        boxShadow: ds.isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
        border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StoreLogo(logo: store.logo),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Semantics(
                      header: true,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: name),
                            if (isStoreVerified(store.verificationStatus))
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(start: DsSpace.xs + 2),
                                  child: Tooltip(
                                    message: l10n?.storeVerifiedShop ?? 'Verified shop',
                                    child: Icon(Icons.verified_rounded, size: 19, color: ds.info),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: ds.textStrong,
                          height: 1.2,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DsText.caption(ds).copyWith(fontSize: 13),
                      ),
                    ],
                    if (address.isNotEmpty || distanceText.isNotEmpty)
                      _PlaceRow(
                        address: address,
                        distance: distanceText,
                        directionsLabel: l10n?.shopDirections ?? 'Directions',
                        onTap: canDirect ? () => _openDirections(lat, lng, store.name ?? '') : null,
                      ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: DsSpace.xs),
            child: Wrap(
              spacing: DsSpace.md,
              runSpacing: DsSpace.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (rating > 0 || totalStoreFeedback > 0)
                  _RatingChip(
                    rating: rating,
                    count: totalStoreFeedback,
                    onTap: storeId != null && totalStoreFeedback > 0
                        ? () => showStoreReviewsSheet(
                              context,
                              storeId: storeId,
                              storeName: store.name ?? '',
                              rating: rating,
                              total: totalStoreFeedback,
                            )
                        : null,
                  )
                else
                  const DsUnrated(),
                // Not a button, so no 48dp row: it left an empty band under "Open Now" (#165).
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 28),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: 1,
                    child: StoreStatusLine(
                      isOpen: isOpen,
                      timing: store.timing,
                      closesAt: store.status?.closesAt,
                      opensAt: store.status?.opensAt,
                      opensDay: store.status?.opensDay,
                    ),
                  ),
                ),
                if (store.isPickupOnly) const PickupOnlyTag(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Call, WhatsApp (Directions when the shop has no WhatsApp-able number), Share, Follow.
  Widget _buildActionButtonsRow(StoreData store) {
    final String? lat = store.latitude;
    final String? lng = store.longitude;
    final String? slug = store.slug;
    final String storeName = store.name ?? (AppLocalizations.of(context)?.store ?? 'Store');
    final int? storeId = store.id;
    final bool canDirect = lat != null && lng != null && lat.isNotEmpty && lng.isNotEmpty;

    return StoreActionsRow(
      phone: store.contactNumber,
      onCall: _callStore,
      onWhatsApp: _whatsAppStore,
      onShare: () => _shareStore(storeName, slug),
      onDirections: canDirect ? () => _openDirections(lat, lng, storeName) : null,
      follow: storeId == null
          ? null
          : _FollowPill(
              storeId: storeId,
              fallbackIsFollowed: store.isFollowed ?? false,
              fallbackFollowersCount: store.followersCount ?? 0,
            ),
    );
  }

  Future<void> _openDirections(String lat, String lng, String label) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _callStore(String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    await launchUrl(uri);
  }

  /// Opens a WhatsApp chat with the shop ([number] from [storeWhatsAppNumber]).
  Future<void> _whatsAppStore(String number) async {
    final uri = Uri.parse('https://wa.me/$number');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _shareStore(String storeName, String? slug) async {
    // Domain + path BOTH dynamic from backend settings (admin → System →
    // Web). Path is a template with {slug}; if backend hasn't been updated
    // with `storeSharePath`, model default '/stores/{slug}' is used.
    final web = SettingsData.instance.web;
    final raw = web?.customerWebUrl ?? 'https://aasyou.com';
    final base = raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
    final tpl = web?.storeSharePath ?? '/stores/{slug}';
    // Strip trailing /{slug} segment if slug is missing (so we don't share
    // a URL ending in literal "{slug}").
    final path = (slug != null && slug.isNotEmpty)
        ? tpl.replaceAll('{slug}', slug)
        : tpl.replaceAll(RegExp(r'/?\{slug\}.*$'), '');
    final String shareUrl = '$base$path';
    await SharePlus.instance.share(
      ShareParams(
        text: AppLocales.current.shopShareStoreText(storeName, shareUrl),
        subject: storeName,
      ),
    );
  }

  // ── Products ──────────────────────────────────────────────────────────────

  /// Filter / sort row and the product grid (or its loading / empty state), as slivers below the tabs.
  List<Widget> _buildProductSlivers(ProductListingState state) {
    final emptyHeight = isTablet(context) ? 700.0 : 420.0;
    if (state is ProductListingFailed) {
      return [
        SliverToBoxAdapter(
          child: SizedBox(height: emptyHeight, child: const Center(child: NoProductPage())),
        ),
      ];
    }
    if (state is! ProductListingLoaded) {
      return [
        SliverToBoxAdapter(
          child: SizedBox(height: emptyHeight, child: const Center(child: CustomCircularProgressIndicator())),
        ),
      ];
    }
    final slivers = <Widget>[SliverToBoxAdapter(child: _buildFilterSortRow(state))];
    if (state.isFilterLoading && state.productList.isEmpty) {
      slivers.add(SliverToBoxAdapter(
        child: SizedBox(height: emptyHeight, child: const Center(child: CustomCircularProgressIndicator())),
      ));
    } else if (state.productList.isEmpty) {
      slivers.add(SliverToBoxAdapter(
        child: SizedBox(height: emptyHeight, child: NoProductPage(onRetry: _performSearch)),
      ));
    } else {
      // A new tab keeps the old products on screen, faded, until its own arrive.
      slivers.add(SliverAnimatedOpacity(
        opacity: state.isFilterLoading ? 0.4 : 1,
        duration: const Duration(milliseconds: 150),
        sliver: _buildProductGrid(state.productList, state.hasReachedMax || state.isFilterLoading),
      ));
    }
    // Room for the View cart bar over the last row.
    slivers.add(const SliverToBoxAdapter(child: SizedBox(height: DsCartBar.reservedHeight)));
    return slivers;
  }

  Widget _buildFilterSortRow(ProductListingLoaded state) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final listing = context.read<ProductListingBloc>();
    final int count = state.totalProducts;
    final String countLabel = count <= 0
        ? ''
        : (l10n?.shopProductCount(count) ?? '$count Products');
    final bool filtered =
        _selectedTab < 0 || listing.appliedBrandSlugs.isNotEmpty || listing.appliedAttributeIds.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.sm, DsSpace.md, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              countLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ds.text),
            ),
          ),
          CustomFilterSortBtnWidget(
            onTap: () => _showFilterBottomSheet(
                categoryIds: state.categoryIds ?? [],
                brandsIds: state.brandIds ?? []
            ),
            buttonName: l10n?.shopFilter ?? 'Filter',
            iconData: RemixIcons.equalizer_3_line,
            selected: filtered,
          ),
          const SizedBox(width: DsSpace.sm),
          CustomFilterSortBtnWidget(
            onTap: _showSortBottomSheet,
            buttonName: l10n?.sort ?? 'Sort',
            iconData: HeroiconsOutline.arrowsUpDown,
            selected: state.currentSortType != SortType.relevance,
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid(List<ProductData> productData, bool hasReachedMax) {
    // Tight grid (owner, 3 Dec 2026): 8dp between cards and 12dp page margins.
    const double gap = DsSpace.sm;
    final double width = _mainWidth - DsSpace.md * 2;
    // Tablets: as many ~200dp cards as fit, 3 to 4 (phone-sized cards, never stretched).
    final int columns =
        context.isTablet ? DsLayout.gridColumnsFor(width, 200, spacing: gap, min: 3, max: 4) : 2;
    final double cellWidth = (width - gap * (columns - 1)) / columns;
    // Rows, not a fixed-extent grid: each row is as tall as its own cards need (edge-to-edge picture 4:5 of the
    // card width + that row's text block). Even an unrated product has a rating line on a shop page.
    final int itemCount = hasReachedMax ? productData.length : productData.length + columns;
    final int rowCount = (itemCount / columns).ceil();
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(DsSpace.md, DsSpace.sm, DsSpace.md, DsSpace.sm),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, row) {
            final start = row * columns;
            final end = (start + columns).clamp(0, itemCount);
            final rowProducts = productData.sublist(start.clamp(0, productData.length), end.clamp(0, productData.length));
            final info = rowProducts.isEmpty
                ? DsProductCard.infoReserve
                : productGridInfoExtent(context, rowProducts, variant: ProductCardVariant.storeGrid);
            return Padding(
              padding: EdgeInsets.only(bottom: row == rowCount - 1 ? 0 : gap),
              child: SizedBox(
                height: cellWidth * 0.8 + info,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int c = 0; c < columns; c++) ...[
                      if (c > 0) const SizedBox(width: gap),
                      Expanded(
                        child: start + c < itemCount
                            ? _buildGridItem(productData, start + c, hasReachedMax)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
          // One row of placeholders while the next page loads.
          childCount: rowCount,
        ),
      ),
    );
  }

  Widget _buildGridItem(List<ProductData> productData, int index, bool hasReachedMax) {
    if (index >= productData.length) return productShimmer();
    final product = productData[index];
    final variant = product.variants.isNotEmpty ? product.variants.first : ProductVariants();

    final card = CustomProductCard(
      productId: product.id,
      variant: ProductCardVariant.storeGrid,
      productImage: product.mainImage,
      productName: product.title,
      productSlug: product.slug,
      productPrice: variant.price.toString(),
      specialPrice: variant.specialPrice.toString(),
      productTags: const [],
      estimatedDeliveryTime: product.estimatedDeliveryTime,
      ratings: product.ratings.toDouble(),
      ratingCount: product.ratingCount,
      isSponsored: product.isSponsored,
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
              variantId: product.variants.firstWhere((variant) => variant.isDefault).id.toString(),
              variantName: product.variants.firstWhere((variant) => variant.isDefault).title.toString(),
              vendorId: product.variants.firstWhere((variant) => variant.isDefault).storeId.toString(),
              name: product.title,
              image: product.mainImage,
              price: product.variants.firstWhere((variant) => variant.isDefault).specialPrice.toDouble(),
              originalPrice: product.variants.firstWhere((variant) => variant.isDefault).price.toDouble(),
              quantity: product.quantityStepSize,
              serverCartItemId: null,
              syncAction: CartSyncAction.add,
              updatedAt: DateTime.now(),
              minQty: product.minimumOrderQuantity,
              maxQty: product.totalAllowedQuantity,
              isOutOfStock: product.variants.firstWhere((variant) => variant.isDefault).stock <= 0,
              isSynced: false
          );
          context.read<CartBloc>().add(AddToCart(item: item, context:  context));

          // context.read<AddToCartBloc>().add(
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
      productVariantId: variant.id,
      storeId: variant.storeId,
      wishlistItemId: product.favorite.isNotEmpty ? product.favorite.first.id ?? 0 : 0,
      totalStocks: variant.stock,
      imageFit: product.imageFit,
      quantityStepSize: product.quantityStepSize,
      minQty: product.minimumOrderQuantity,
      totalAllowedQuantity: product.totalAllowedQuantity,
      badge: product.badge,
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

  Widget productShimmer() {
    return Column(
      children: [
        ShimmerWidget.rectangular(height: 130, width: 130, borderRadius: 15, isBorder: true,),
        const SizedBox(height: 10),
        ShimmerWidget.rectangular(isBorder: false, height: 15, width: 130, borderRadius: 15),
      ],
    );
  }

  void _showSortBottomSheet() {
    final currentState = context.read<ProductListingBloc>().state;
    final currentSortType = currentState is ProductListingLoaded ? currentState.currentSortType : SortType.relevance;

    CustomSortBottomSheet.show(
      context: context,
      currentSortType: currentSortType,
      onSortSelected: _applySorting,
      isFromStore: true
    );
  }
}

/// Round shop logo (64dp) with a hairline ring; the storefront mark when the shop has none.
class _StoreLogo extends StatelessWidget {
  const _StoreLogo({required this.logo});

  final String? logo;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ds.surface,
        border: Border.all(color: ds.divider, width: 1),
      ),
      child: ClipOval(
        child: logo?.isNotEmpty == true
            ? CustomImageContainer(imagePath: logo!, fit: BoxFit.cover)
            : ColoredBox(
                color: ds.brandSoft,
                child: Icon(Icons.storefront_rounded, size: 30, color: ds.brandText),
              ),
      ),
    );
  }
}

/// "📍 Shop 14, Gandhi Market, Jaipur · 0.6 km" with a directions arrow: one line, the address shortened
/// before the distance is. The whole line opens Google Maps directions (the old Directions button) when the
/// shop has a location; it is a 48dp tap target.
class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.address, required this.distance, required this.directionsLabel, this.onTap});

  final String address;
  final String distance;
  final String directionsLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final style = TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: ds.text, height: 1.3);
    return Semantics(
      button: onTap != null,
      label: [address, distance].where((s) => s.isNotEmpty).join(', '),
      hint: onTap != null ? directionsLabel : null,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: DsRadius.tileAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
          child: Row(
            children: [
              Icon(Icons.location_on_outlined, size: 15, color: ds.textMuted),
              const SizedBox(width: 3),
              if (address.isNotEmpty)
                Flexible(child: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
              if (distance.isNotEmpty) Text(address.isEmpty ? distance : '  ·  $distance', maxLines: 1, style: style),
              if (onTap != null) ...[
                const SizedBox(width: DsSpace.xs),
                Icon(Icons.directions_outlined, size: 18, color: ds.brandText),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "★ 4.6 (87)" on a soft green chip; opens the store's reviews when it has any.
class _RatingChip extends StatelessWidget {
  const _RatingChip({required this.rating, required this.count, this.onTap});

  final double rating;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final value = rating.toStringAsFixed(1);
    final label = AppLocalizations.of(context)?.shopRatingWithReviews(value, count) ?? '$value ($count Reviews)';
    return Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: DsRadius.tileAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
          child: Align(
            widthFactor: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm, vertical: DsSpace.xs),
              decoration: BoxDecoration(color: ds.successSoft, borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, size: 16, color: ds.success),
                  const SizedBox(width: 3),
                  Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ds.textStrong)),
                  const SizedBox(width: DsSpace.xs),
                  Text('($count)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: ds.textMuted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Follow" / "Following" button. Wraps the shared [StoreFollowController] toggle flow used everywhere else
/// so the header stays in sync with every other heart on the app.
class _FollowPill extends StatelessWidget {
  final int storeId;
  final bool fallbackIsFollowed;
  final int fallbackFollowersCount;

  const _FollowPill({
    required this.storeId,
    required this.fallbackIsFollowed,
    required this.fallbackFollowersCount,
  });

  Future<void> _handleTap(BuildContext context) async {
    if (Global.userData == null) {
      GoRouter.of(context).push(AppRoutes.login);
      return;
    }
    try {
      await StoreFollowController.instance.toggle(storeId);
    } on ApiException catch (e) {
      if (context.mounted) {
        ToastManager.show(context: context, message: e.errorMessage);
      }
    } catch (e) {
      if (context.mounted) {
        ToastManager.show(context: context, message: e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = StoreFollowController.instance;
    return ListenableBuilder(
      listenable: controller.listenableFor(storeId),
      builder: (context, _) {
        final state = controller.stateOf(storeId);
        final bool isFollowed = state?.isFollowed ?? fallbackIsFollowed;
        final bool isPending = state?.isPending ?? false;
        return StoreActionButton(
          icon: isFollowed ? Icons.favorite : Icons.favorite_border,
          label: isFollowed
              ? (AppLocalizations.of(context)?.shopFollowing ?? 'Following')
              : (AppLocalizations.of(context)?.shopFollow ?? 'Follow'),
          selected: isFollowed,
          onTap: isPending ? null : () => _handleTap(context),
        );
      },
    );
  }
}
