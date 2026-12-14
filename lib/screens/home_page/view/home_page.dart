import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/bloc/settings_bloc/settings_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/screens/address_list_page/bloc/get_address_list_bloc/get_address_list_bloc.dart';
import 'package:aasyou/screens/cart_page/bloc/get_user_cart/get_user_cart_bloc.dart';
import 'package:aasyou/screens/home_page/bloc/banner/banner_event.dart';
import 'package:aasyou/screens/home_page/bloc/banner/banner_state.dart';
import 'package:aasyou/screens/home_page/bloc/market_category/market_category_bloc.dart';
import 'package:aasyou/screens/home_page/bloc/market_category/market_category_event.dart';
import 'package:aasyou/screens/home_page/bloc/market_category/market_category_state.dart';
import 'package:aasyou/screens/near_by_stores/bloc/near_by_store/near_by_store_bloc.dart';
import 'package:aasyou/config/dependency_injection_container.dart';
import 'package:aasyou/screens/user_profile/bloc/user_profile_bloc/user_profile_bloc.dart';
import '../../../bloc/user_cart_bloc/user_cart_event.dart';
import '../../../config/global.dart';
import '../../../config/helper.dart';
import '../../../config/notification_service.dart';
import '../../../deep_link.dart';
import '../../../services/location/header_location.dart';
import '../../../utils/widgets/custom_refresh_indicator.dart';
import '../../../utils/widgets/custom_scaffold/custom_scaffold.dart';
import '../../../utils/widgets/header_location_gate.dart';
import '../../notification_page/bloc/notification_bloc.dart';
import '../bloc/banner/banner_bloc.dart';
import '../widgets/banner_slider.dart';
import '../widgets/sections/home_header_section.dart';
import '../widgets/sections/home_market_strip_section.dart';
import '../widgets/sections/home_picks.dart';
import '../widgets/sections/home_shops_section.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Customer home (owner's home design, 15 Dec 2026: "Itna hi section rakho home page pr, baki hatao"):
/// header (logo, delivery location, bell, cart), search bar, the banner carousel, Market Categories and
/// Followed Shops (nearby shops for someone who follows none). Nothing else.
///
/// Fetches only what those need: banners, market categories (without the sub-markets of the old "Popular
/// Markets" rail), nearby shops, plus the cart, saved addresses (header label) and notifications (bell).
/// The old feature-section products, category tabs and sub-markets are no longer loaded here.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with AutomaticKeepAliveClientMixin {
  final AppLinksDeepLink _appLinksDeepLink = AppLinksDeepLink.instance;
  final ScrollController _scrollController = ScrollController();
  String? _lastLocationIdentifier;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        NotificationService.handleNotificationNavigation(message.data);
      }
    });
    _appLinksDeepLink.initDeepLinks(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (AppLinksDeepLink.instance.hasPendingLink) {
        log('HomePage: Deep link pending, skipping initial API calls');
        return;
      }
      context.read<UserProfileBloc>().add(FetchUserProfile());
      // With a stored location the header reports it after its first frame (see _handleLocationChange),
      // which loads the page; without one nothing reports, so load the location-free parts here.
      if (!HeaderLocation.isSet) _loadHome();
    });
  }

  /// Every fetch the home needs. Each bloc is checked for `isClosed` first: a stale context handle during
  /// pull-to-refresh must not throw "Cannot add new events after calling close".
  void _loadHome() {
    if (!mounted) return;
    final bannerBloc = context.read<BannerBloc>();
    if (!bannerBloc.isClosed) bannerBloc.add(FetchBanner(categorySlug: ''));
    final cartBloc = context.read<GetUserCartBloc>();
    if (!cartBloc.isClosed) cartBloc.add(FetchUserCart());
    final addressBloc = context.read<GetAddressListBloc>();
    if (!addressBloc.isClosed) addressBloc.add(FetchUserAddressList());
    final notificationBloc = context.read<NotificationBloc>();
    if (!notificationBloc.isClosed) notificationBloc.add(FetchNotifications());

    // Zone-scoped lists: only with a delivery location (the page asks for one otherwise).
    if (HeaderLocation.isSet) {
      final marketBloc = context.read<HomeMarketCategoriesBloc>();
      if (!marketBloc.isClosed) marketBloc.add(FetchHomeMarketCategories(loadSubMarkets: false));
      if (!AppHelpers.systemVendorTypeIsSingle) {
        // NearByStoreBloc is a getIt factory owned by a top-level provider; re-resolve if the
        // context-scoped instance was closed.
        var nearBy = context.read<NearByStoreBloc>();
        if (nearBy.isClosed) nearBy = getIt<NearByStoreBloc>();
        if (!nearBy.isClosed) nearBy.add(const FetchNearByStores(perPage: 15, searchQuery: ''));
      }
    }

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      final settingsBloc = context.read<SettingsBloc>();
      if (!settingsBloc.isClosed) settingsBloc.add(FetchSettingsData(context: context));
    });
  }

  void _handleLocationChange(String? locationIdentifier) {
    if (_lastLocationIdentifier == locationIdentifier) return;
    _lastLocationIdentifier = locationIdentifier;
    // Rebuild too: the "choose your location" state gives way to the sections.
    if (mounted) setState(() {});
    _loadHome();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  HomeListStatus _storesStatus(NearByStoreState state) {
    if (AppHelpers.systemVendorTypeIsSingle) return HomeListStatus.unused;
    if (state is NearByStoreLoaded) {
      return state.stores.stores.isEmpty ? HomeListStatus.empty : HomeListStatus.some;
    }
    if (state is NearByStoreFailed) return HomeListStatus.failed;
    return HomeListStatus.loading;
  }

  HomeListStatus _marketsStatus(HomeMarketCategoriesState state) {
    if (state is HomeMarketCategoriesLoaded) {
      return homeRootMarkets(state.categoryData).isEmpty ? HomeListStatus.empty : HomeListStatus.some;
    }
    if (state is HomeMarketCategoriesFailed) return HomeListStatus.failed;
    return HomeListStatus.loading;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final ds = context.ds;
    return CustomScaffold(
      backgroundColor: homePageBackground(ds),
      showViewCart: true,
      onConnectivityRestored: (context) async {
        context.read<CartBloc>().add(SyncLocalCart(context: context));
        _loadHome();
      },
      // No app bar on this page: dark status-bar icons on the light header (light ones in dark mode).
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: (ds.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: Colors.transparent),
        child: SafeArea(
          bottom: false,
          child: CustomRefreshIndicator(
            onRefresh: () async => _loadHome(),
            child: LayoutBuilder(builder: (context, constraints) {
              // Tablets: the page sits in a centred column of at most DsSize.maxPageWidth.
              final side = context.isTablet && constraints.maxWidth > DsSize.maxPageWidth
                  ? (constraints.maxWidth - DsSize.maxPageWidth) / 2
                  : 0.0;
              Widget pad(Widget sliver) =>
                  SliverPadding(padding: EdgeInsets.symmetric(horizontal: side), sliver: sliver);
              return CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  pad(SliverToBoxAdapter(
                    child: HomeHeader(
                      onLocationChanged: _handleLocationChange,
                      showNotifications: Global.userData != null,
                    ),
                  )),
                  pad(const SliverToBoxAdapter(child: HomeSearchBar())),
                  pad(_content(context)),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  /// Everything under the search bar: the location / zone states, or the three sections.
  /// The location / zone pages size themselves with a LayoutBuilder (FillOrScroll), so they sit in a
  /// SliverFillRemaining that hands them a fixed height (hasScrollBody: true) instead of asking for
  /// intrinsics, which LayoutBuilder cannot answer.
  Widget _content(BuildContext context) {
    if (!HeaderLocation.isSet) {
      return const SliverFillRemaining(child: ChooseLocationPage());
    }
    return BlocBuilder<NearByStoreBloc, NearByStoreState>(
      builder: (context, storesState) {
        return BlocBuilder<HomeMarketCategoriesBloc, HomeMarketCategoriesState>(
          builder: (context, marketsState) {
            final availability = homeAvailability(
              stores: _storesStatus(storesState),
              markets: _marketsStatus(marketsState),
            );
            if (availability == HomeAvailability.notServed) {
              return const SliverFillRemaining(child: NotServedHerePage());
            }
            return SliverMainAxisGroup(slivers: [
              SliverToBoxAdapter(
                child: BlocBuilder<BannerBloc, BannerState>(
                  builder: (context, state) {
                    if (state is BannerLoaded && state.topBannerData.isNotEmpty) {
                      return Padding(
                        padding: const EdgeInsets.only(top: DsSpace.lg),
                        child: AutoPlayCarouselSlider(banners: state.topBannerData),
                      );
                    }
                    if (state is BannerLoading) {
                      return const Padding(
                        padding: EdgeInsets.only(top: DsSpace.lg),
                        child: BannerSliderSkeleton(),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              const SliverToBoxAdapter(child: HomeMarketStripSection()),
              const SliverToBoxAdapter(child: HomeShopsSection()),
              // Room for the sticky "View cart" bar under the last section.
              const SliverToBoxAdapter(child: SizedBox(height: DsCartBar.reservedHeight)),
            ]);
          },
        );
      },
    );
  }
}
