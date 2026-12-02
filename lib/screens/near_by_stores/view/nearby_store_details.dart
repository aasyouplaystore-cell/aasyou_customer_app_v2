import 'package:flutter/material.dart' as material show Badge;
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_top_address_section.dart';
import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:aasyou/model/sorting_model/sorting_model.dart';
import 'package:aasyou/screens/near_by_stores/bloc/store_detail/store_detail_bloc.dart';
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:aasyou/screens/near_by_stores/widgets/pickup_only_tag.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_open_status.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_listing_page/bloc/filter/filter_bloc.dart';
import 'package:aasyou/screens/product_listing_page/bloc/filter/filter_event.dart';
import 'package:aasyou/screens/product_listing_page/bloc/product_listing/product_listing_bloc.dart';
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
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aasyou/utils/widgets/custom_shimmer.dart';
import 'package:aasyou/utils/widgets/custom_sorting_bottom_sheet.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';
import 'package:remixicon/remixicon.dart';
import '../../../bloc/user_cart_bloc/user_cart_bloc.dart';
import '../../../bloc/user_cart_bloc/user_cart_event.dart';
import '../../../bloc/user_cart_bloc/user_cart_state.dart';
import 'dart:math' as math;
import '../../../config/helper.dart';
import '../../../config/image_aspects.dart';
import '../../../model/user_cart_model/cart_sync_action.dart';
import '../../../model/user_cart_model/user_cart.dart';
import '../../../utils/widgets/custom_filter_bottom_sheet.dart';
import '../../ad_campaign/bloc/ad_click_bloc/ad_click_bloc.dart';
import '../../ad_campaign/widgets/ad_visibility_observer.dart';
import '../widgets/store_reviews_sheet.dart';
import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/utils/store_name_display.dart';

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
  /// How far the store info card hangs below the banner; the header Stack is
  /// that much taller than the banner so the whole card takes taps. 56 before the open/closed line moved
  /// into the card, +18 for that line.
  static const double _infoCardDrop = 96;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool isSearchInStore = false;
  bool isSubmitted = false;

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
        context.read<ProductListingBloc>().add(FetchFilteredListingProducts(
          type: ProductListingType.store,
          identifier: widget.storeSlug,
          categorySlugs: categorySlugs,
          brandSlugs: brandSlugs,
          attributeIds: attributeIds,
        ));
      },
    );
  }

  @override
  void dispose() {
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

    context.read<ProductListingBloc>().add(
      FetchListingProducts(
        type: ProductListingType.store,
        storeSlug: widget.storeSlug,
        identifier: query,
        isSearchInStore: isSearchInStore,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return CustomScaffold(
      backgroundColor: ds.bg,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: _buildSearchBar(),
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
    return Container(
      margin: const EdgeInsetsGeometry.directional(end: 4),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _searchController,
        builder: (context, value, _) {
          return DsSearchField(
            controller: _searchController,
            fillColor: context.ds.bg,
            hint: l10n?.searchInStore(widget.storeName.toStoreDisplayName()) ??
                'Search in ${widget.storeName.toStoreDisplayName()}',
            trailing: value.text.isEmpty
                ? null
                : IconButton(
                    // Named after what a tap does: clear a submitted search, otherwise run the search.
                    tooltip: isSubmitted
                        ? (l10n?.a11yClearText ?? 'Clear text')
                        : (l10n?.search ?? 'Search'),
                    icon: Icon(isSubmitted ? Icons.close : Icons.arrow_forward_rounded,
                        color: context.ds.textMuted),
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
  }

  Widget _buildBody() {
    return BlocConsumer<StoreDetailBloc, StoreDetailState>(
      listener: (context, state) {},
      builder: (context, storeState) {
        if (storeState is StoreDetailLoading) {
          return const CustomCircularProgressIndicator();
        }
        if (storeState is StoreDetailFailed) {
          return NoProductPage(onRetry: _performSearch);
        }
        if (storeState is StoreDetailLoaded) {
          return _buildScrollableContent(storeState.storeData);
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

  Widget _buildScrollableContent(StoreData store) {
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

    return CustomRefreshIndicator(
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
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Browse-only shared link: viewer's location is outside this
            // store's delivery zones — page stays viewable, ordering gated.
            if (store.sameLocation == false) _buildDeliveryUnavailableBanner(),
            _buildStoreHero(
              store,
              store.avgStoreRating ?? '0.0',
              store.totalStoreFeedback ?? 0,
            ),
            const SizedBox(height: DsSpace.md),
            _buildActionButtonsRow(store),
            const SizedBox(height: DsSpace.lg),
            BlocBuilder<ProductListingBloc, ProductListingState>(
              builder: (context, state) => _buildProductsSection(state),
            ),
          ],
        ),
      ),
    );
  }

  /// Banner with the recommended badge, then a white card overlapping the bottom of it with logo / name /
  /// address, rating + reviews, distance, product count and the open / pickup-only pills.
  Widget _buildStoreHero(
    StoreData store,
    String rating,
    int totalStoreFeedback,
  ) {
    final bool isOpen = store.status?.isOpen == true;
    // Track WIDTH at the canonical 2:1 banner shape instead of pinning a
    // pixel height. The old fixed 180 only happened to be 2:1 on a 360-wide
    // phone; every wider device drifted off-ratio and grew grey bars down
    // both sides of the hero. Tablets cap the height so the hero doesn't eat
    // the fold — `cover` crops there rather than letterboxing.
    final double bannerHeight = isTablet(context)
        ? math.min(MediaQuery.sizeOf(context).width / ImageAspects.storeBanner, 300)
        : MediaQuery.sizeOf(context).width / ImageAspects.storeBanner;
    final double doubleRating = double.tryParse(rating) ?? 0;
    final ds = context.ds;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The Stack is as tall as banner + the card's drop. Flutter only
        // hit-tests inside a Stack's own size, so when the card hung below a
        // banner-high Stack its lower half ignored taps.
        SizedBox(width: double.infinity, height: bannerHeight + _infoCardDrop),
        SizedBox(
          height: bannerHeight,
          width: double.infinity,
          child: ColoredBox(
            color: ds.surfaceMuted,
            child: store.banner?.isNotEmpty == true
                ? CustomImageContainer(
                    imagePath: store.banner!,
                    fit: BoxFit.cover,
                    memCacheWidth: 1200,
                  )
                : ColoredBox(
                    color: ds.brandSoft,
                    child: Center(
                      child: Icon(Icons.storefront_rounded, size: 56, color: ds.brandText),
                    ),
                  ),
          ),
        ),

        // Open/closed status lives in the info card below (StoreOpenStatus):
        // a pill on the banner covered the shop's own photo and name.
        if (store.isRecommended ?? false)
          const PositionedDirectional(
            top: 12,
            end: 16,
            child: RecommendBadge(),
          ),

        // Floating info card overlapping the bottom of the banner; the Stack's spacer above includes
        // its drop below the banner.
        Positioned(
          left: DsSpace.lg,
          right: DsSpace.lg,
          bottom: 0,
          child: _buildStoreInfoCard(
            store,
            doubleRating,
            totalStoreFeedback,
            isOpen: isOpen,
          ),
        ),
      ],
    );
  }

  Widget _buildStoreInfoCard(
    StoreData store,
    double rating,
    int totalStoreFeedback, {
    required bool isOpen,
  }) {
    final ds = context.ds;
    final int? storeId = store.id;
    final int productCount = store.productCount ?? 0;
    final double distance = store.distance ?? 0;
    final l10n = AppLocalizations.of(context);
    final String productCountLabel = productCount >= 120
        ? (l10n?.shopProductsPlus120 ?? '120+ Products')
        : (l10n?.shopProductCount(productCount) ?? '$productCount Products');
    final bool canOpenReviews = storeId != null && totalStoreFeedback > 0;
    final String reviewsLabel = l10n?.shopRatingWithReviews(rating.toStringAsFixed(1), totalStoreFeedback) ??
        '${rating.toStringAsFixed(1)} ($totalStoreFeedback Reviews)';
    void openReviews() => showStoreReviewsSheet(
          context,
          storeId: storeId!,
          storeName: store.name ?? '',
          rating: rating,
          total: totalStoreFeedback,
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.lg, DsSpace.lg, DsSpace.xs),
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.cardAll,
        boxShadow: ds.isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 14,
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
              // Logo
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ds.surface,
                  border: Border.all(color: ds.divider, width: 1),
                ),
                child: ClipOval(
                  child: store.logo?.isNotEmpty == true
                      ? CustomImageContainer(
                          imagePath: store.logo!,
                          fit: BoxFit.cover,
                        )
                      : ColoredBox(
                          color: ds.brandSoft,
                          child: Icon(Icons.storefront_rounded, size: 28, color: ds.brandText),
                        ),
                ),
              ),
              const SizedBox(width: DsSpace.md),
              // Name + address
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        store.name?.toStoreDisplayName() ?? (AppLocalizations.of(context)?.shopUnknownStore ?? 'Unknown Store'),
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
                    if ((store.address ?? '').isNotEmpty) ...[
                      const SizedBox(height: DsSpace.xs),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Icon(Icons.location_on_outlined, size: 14, color: ds.textMuted),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              store.address!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: DsText.caption(ds),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: DsSpace.xs),
          Wrap(
            spacing: DsSpace.md,
            runSpacing: 0,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Tap opens the store's reviews (client 27 Nov: it opened nothing).
              Semantics(
                button: canOpenReviews,
                label: reviewsLabel,
                excludeSemantics: true,
                onTap: canOpenReviews ? openReviews : null,
                child: InkWell(
                  borderRadius: DsRadius.tileAll,
                  onTap: canOpenReviews ? openReviews : null,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (rating > 0) ...[
                          DsRating(rating: rating, pill: true),
                          const SizedBox(width: DsSpace.xs + 2),
                        ],
                        Text(
                          reviewsLabel,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: canOpenReviews ? ds.brandText : ds.text,
                            decoration: canOpenReviews ? TextDecoration.underline : null,
                            decorationColor: ds.brandText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (distance > 0) _MetaItem(icon: Icons.near_me_outlined, text: '${distance.toStringAsFixed(1)} km'),
              _MetaItem(icon: Icons.shopping_bag_outlined, text: productCountLabel),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: DsSpace.md),
            child: Wrap(
              spacing: DsSpace.sm,
              runSpacing: DsSpace.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StoreOpenStatus(isOpen: isOpen),
                if (store.isPickupOnly) const PickupOnlyTag(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Row of 4 pill buttons: Follow, Directions, Share, Call. Lives below the floating info card.
  Widget _buildActionButtonsRow(StoreData store) {
    final String? lat = store.latitude;
    final String? lng = store.longitude;
    final String? phone = store.contactNumber;
    final String? slug = store.slug;
    final String storeName = store.name ?? (AppLocalizations.of(context)?.store ?? 'Store');
    final int? storeId = store.id;

    return Padding(
      // The header Stack already includes the card's drop below the banner.
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
      child: Row(
        children: [
          if (storeId != null) ...[
            Expanded(
              child: _FollowPill(
                storeId: storeId,
                fallbackIsFollowed: store.isFollowed ?? false,
                fallbackFollowersCount: store.followersCount ?? 0,
              ),
            ),
            const SizedBox(width: DsSpace.sm),
          ],
          Expanded(
            child: _ActionPillButton(
              icon: Icons.directions_outlined,
              label: AppLocalizations.of(context)?.shopDirections ?? 'Directions',
              onTap: (lat != null && lng != null && lat.isNotEmpty && lng.isNotEmpty)
                  ? () => _openDirections(lat, lng, storeName)
                  : null,
            ),
          ),
          const SizedBox(width: DsSpace.sm),
          Expanded(
            child: _ActionPillButton(
              icon: Icons.share_outlined,
              label: AppLocalizations.of(context)?.share ?? 'Share',
              onTap: () => _shareStore(storeName, slug),
            ),
          ),
          const SizedBox(width: DsSpace.sm),
          Expanded(
            child: _ActionPillButton(
              icon: Icons.phone_outlined,
              label: AppLocalizations.of(context)?.shopCall ?? 'Call',
              onTap: (phone != null && phone.isNotEmpty)
                  ? () => _callStore(phone)
                  : null,
            ),
          ),
        ],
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

  Widget _buildProductsSection(ProductListingState state) {
    if (state is ProductListingFailed) {
      return SizedBox(
        height: isTablet(context) ? 1000 : 500,
        child: const Center(child: NoProductPage())
      );
    }

    final ds = context.ds;
    return Container(
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(DsRadius.sheet)),
      ),
      child: Column(
        children: [
          const SizedBox(height: DsSpace.md),
          if(state is ProductListingLoaded)
            Padding(
            padding: const EdgeInsets.only(left: 12.0, right: 12.0),
            child: Row(
              children: [
                CustomFilterSortBtnWidget(
                  onTap: () => _showFilterBottomSheet(
                      categoryIds: state.categoryIds ?? [],
                      brandsIds: state.brandIds ?? []
                  ),
                  buttonName: AppLocalizations.of(context)?.shopFilter ?? 'Filter',
                  iconData: RemixIcons.equalizer_3_line,
                ),
                const SizedBox(width: 10),
                CustomFilterSortBtnWidget(
                  onTap: _showSortBottomSheet,
                  buttonName: AppLocalizations.of(context)?.sort ?? 'Sort',
                  iconData: HeroiconsOutline.arrowsUpDown,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (state is ProductListingLoading) SizedBox(height: isTablet(context) ? 1000 : 500, child: const Center(child: CustomCircularProgressIndicator())),
          if (state is ProductListingLoaded)
            _buildProductContent(state.productList, state.isFilterLoading, state.hasReachedMax),
        ],
      ),
    );
  }

  Widget _buildProductContent(List<ProductData> productData, bool isFilterLoading, bool hasReachedMax) {
    if (isFilterLoading) {
      return SizedBox(height: isTablet(context) ? 1000 : 500, child: const Center(child: CustomCircularProgressIndicator()));
    }
    if (productData.isEmpty) {
      return NoProductPage(onRetry: _performSearch);
    }
    return _buildProductGrid(productData, hasReachedMax);
  }

  Widget _buildProductGrid(List<ProductData> productData, bool hasReachedMax) {
    return Padding(
      padding: EdgeInsets.only(left: 14.w, right: 7.w, top: 8.h, bottom: 8.h),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isTablet(context) ? 3 : 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: 0.74,
          // Sized for the storeGrid card layout: image + name + price + Add button.
          mainAxisExtent: 250.h,
        ),
        itemCount: hasReachedMax ? productData.length : productData.length + 3,
        itemBuilder: (context, index) => _buildGridItem(productData, index, hasReachedMax),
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

/// One quiet "icon + text" fact of the store card (distance, product count).
class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: ds.textMuted),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: ds.text),
          ),
        ),
      ],
    );
  }
}

/// "Follow" / "Following" pill. Wraps the shared [StoreFollowController] toggle flow used everywhere else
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
    final ds = context.ds;
    return ListenableBuilder(
      listenable: controller.listenableFor(storeId),
      builder: (context, _) {
        final state = controller.stateOf(storeId);
        final bool isFollowed = state?.isFollowed ?? fallbackIsFollowed;
        final bool isPending = state?.isPending ?? false;
        return _PillShell(
          icon: isFollowed ? Icons.favorite : Icons.favorite_border,
          label: isFollowed
              ? (AppLocalizations.of(context)?.shopFollowing ?? 'Following')
              : (AppLocalizations.of(context)?.shopFollow ?? 'Follow'),
          selected: isFollowed,
          iconColor: isFollowed ? ds.error : null,
          onTap: isPending ? null : () => _handleTap(context),
        );
      },
    );
  }
}

/// Pill-shaped button used in the Follow / Directions / Share / Call action row.
class _ActionPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ActionPillButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => _PillShell(icon: icon, label: label, onTap: onTap);
}

/// The look of one action button: outlined, 60dp tall, brand icon over its label (soft brand fill when selected).
class _PillShell extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color? iconColor;
  final VoidCallback? onTap;

  const _PillShell({
    required this.icon,
    required this.label,
    this.selected = false,
    this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final bool enabled = onTap != null;
    final Color fg = selected ? ds.onBrandSoft : ds.brandText;
    final Color tint = enabled ? fg : ds.textMuted;
    final radius = BorderRadius.circular(DsRadius.card);
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(color: selected ? ds.brandText : ds.divider),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? ds.brandSoft : ds.surface,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: DsSpace.xs, vertical: DsSpace.sm),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22, color: enabled ? (iconColor ?? fg) : tint),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tint),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
