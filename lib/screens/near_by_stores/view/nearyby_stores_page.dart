import 'dart:async';
import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/near_by_stores/bloc/near_by_store/near_by_store_bloc.dart';
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:aasyou/screens/near_by_stores/widgets/pickup_only_tag.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';
import 'package:aasyou/utils/widgets/store_follow_heart.dart';
import '../../../screens/store_follow/bloc/store_follow_bloc.dart';
import '../../../utils/store_name_display.dart';
import '../../../utils/widgets/custom_refresh_indicator.dart';

class NearbyStoresPage extends StatefulWidget {
  const NearbyStoresPage({super.key});

  /// The home search box finds shops (client 2026-11-19): it bumps this and opens this tab, which then
  /// focuses its search box. A plain tab switch leaves the box alone.
  static final ValueNotifier<int> searchRequests = ValueNotifier<int>(0);

  /// The last request this tab answered; static because the tab page can be rebuilt.
  static int _answeredRequest = 0;

  @override
  State<NearbyStoresPage> createState() => _NearbyStoresPageState();
}

class _NearbyStoresPageState extends State<NearbyStoresPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late NearByStoreBloc _bloc;
  String? _lastLocationIdentifier;
  Timer? _debounceTimer;
  String _currentSearchQuery = '';
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _bloc = context.read<NearByStoreBloc>();
    // _bloc = NearByStoreBloc()..add(const FetchNearByStores(perPage: 15, searchQuery: ''));
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
    NearbyStoresPage.searchRequests.addListener(_answerSearchRequest);
    _answerSearchRequest();
  }

  void _answerSearchRequest() {
    final request = NearbyStoresPage.searchRequests.value;
    if (request <= NearbyStoresPage._answeredRequest) return;
    NearbyStoresPage._answeredRequest = request;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  void _onSearchChanged() {
    // Cancel previous timer
    _debounceTimer?.cancel();

    // Start new timer - wait 500ms after user stops typing
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      final searchQuery = _searchController.text.trim();

      // Only search if query has changed
      if (_currentSearchQuery != searchQuery) {
        _currentSearchQuery = searchQuery;
        _performSearch(searchQuery);
      }
    });
  }

  void _performSearch(String searchQuery) {
    // Reset scroll position when searching
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }

    // Trigger search
    _bloc.add(FetchNearByStores(perPage: 15, searchQuery: searchQuery));
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _currentSearchQuery = '';
    });
    FocusScope.of(context).unfocus();
    _performSearch('');
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        _bloc.state is NearByStoreLoaded) {
      final state = _bloc.state as NearByStoreLoaded;
      if (!state.hasReachedMax) {
        _bloc.add(LoadMoreNearByStores(
          perPage: 15,
          searchQuery: _currentSearchQuery,
        ));
      }
    }
  }

  @override
  void dispose() {
    NearbyStoresPage.searchRequests.removeListener(_answerSearchRequest);
    _searchFocus.dispose();
    _debounceTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return CustomScaffold(
      showViewCart: true,
      backgroundColor: ds.bg,
      appBar: DsSubPageBar(
        title: AppLocalizations.of(context)?.nearbyStores ?? 'Nearby Stores',
        showBack: false,
        bottom: _buildSearchBar(),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<dynamic>('userLocationBox').listenable(),
        builder: (context, Box<dynamic> box, _) {
          final storedLocation = box.get('user_location');
          final locationIdentifier = storedLocation == null
              ? null
              : '${storedLocation.latitude}_${storedLocation.longitude}_${storedLocation.fullAddress}_${storedLocation.area}_${storedLocation.city}_${storedLocation.pincode}';

          // Refresh stores when location changes
          if (_lastLocationIdentifier != locationIdentifier) {
            _lastLocationIdentifier = locationIdentifier;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _bloc.add(FetchNearByStores(
                  perPage: 15,
                  searchQuery: _currentSearchQuery,
                ));
              }
            });
          }

          return BlocProvider.value(
            value: _bloc,
            child: CustomRefreshIndicator(
              onRefresh: () async {
                _bloc.add(FetchNearByStores(
                  perPage: 15,
                  searchQuery: _currentSearchQuery,
                ));
              },
              child: BlocBuilder<NearByStoreBloc, NearByStoreState>(
                builder: (context, state) {
                  if (state is NearByStoreInitial ||
                      state is NearByStoreLoading) {
                    return const CustomCircularProgressIndicator();
                  }
                  if (state is NearByStoreFailed) {
                    return NoStorePage(
                      onRetry: () {
                        _bloc.add(FetchNearByStores(
                          searchQuery: _currentSearchQuery,
                        ));
                      },
                    );
                  }
                  if (state is NearByStoreLoaded) {
                    final stores = state.stores.stores;

                    if (stores.isEmpty) {
                      return NoStorePage(
                        onRetry: () {
                          _clearSearch();
                        },
                      );
                    }

                    return ListView.builder(
                      clipBehavior: Clip.antiAlias,
                      physics: const AlwaysScrollableScrollPhysics(),
                      // Room under the last card for the sticky cart bar.
                      padding: const EdgeInsets.only(top: DsSpace.sm, bottom: DsCartBar.reservedHeight),
                      controller: _scrollController,
                      itemCount: stores.length + (state.hasReachedMax ? 0 : 1),
                      itemBuilder: (context, index) {
                        if (index >= stores.length) {
                          return const ShimmerStoreCard();
                        }
                        final store = stores[index];
                        return StoreCardBanner(
                          key: Key(store.slug ?? store.id.toString()),
                          store: store,
                          isRecommended: store.isRecommended ?? false,
                          onTap: () {
                            GoRouter.of(context).push(
                              AppRoutes.nearbyStoreDetails,
                              extra: {
                                'store-slug': store.slug,
                                'store-name': store.name,
                              },
                            );
                          },
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return ValueListenableBuilder(
      valueListenable: _searchController,
      builder: (context, TextEditingValue value, __) {
        return DsSearchField(
          controller: _searchController,
          focusNode: _searchFocus,
          fillColor: context.ds.bg,
          hint: AppLocalizations.of(context)!.searchForStore,
          trailing: value.text.isNotEmpty
              ? IconButton(
                  tooltip: AppLocalizations.of(context)!.a11yClearText,
                  icon: Icon(Icons.close, color: context.ds.textMuted),
                  onPressed: () {
                    if (_searchController.text.isNotEmpty) {
                      _clearSearch();
                    }
                  },
                )
              : null,
          onChanged: (value) {
            _onSearchChanged();
          },
          onSubmitted: (value) {
            // Immediate search on submit
            _debounceTimer?.cancel();
            _currentSearchQuery = value.trim();
            _performSearch(_currentSearchQuery);
            FocusScope.of(context).unfocus();
          },
        );
      },
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                               STORE CARD WIDGET                              */
/* -------------------------------------------------------------------------- */
class StoreCardBanner extends StatelessWidget {
  final StoreData store;
  final VoidCallback? onTap;
  final bool isRecommended;

  const StoreCardBanner({
    super.key,
    required this.store,
    this.onTap,
    this.isRecommended = false,
  });

  @override
  Widget build(BuildContext context) {
    final double distance = store.distance ?? 0.0;
    final double rating = double.tryParse(store.avgStoreRating ?? '0.0') ?? 0.0;

    // Seed the Shop-Follow controller from the server snapshot so this
    // card and every other card showing the same store flip together
    // the moment any one of them is tapped.
    final int? storeId = store.id;
    if (storeId != null) {
      StoreFollowController.instance.seedFromStore(
        storeId: storeId,
        isFollowed: store.isFollowed,
        followersCount: store.followersCount,
      );
    }

    final String name = store.name?.toStoreDisplayName() ??
        (AppLocalizations.of(context)?.shopUnknownStore ?? 'Unknown Store');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.xs + 2),
      child: DsStoreCard(
        image: DsNetImage(
          path: store.logo,
          fallbackText: store.name ?? '',
          fit: BoxFit.cover,
          borderRadius: BorderRadius.circular(DsRadius.card),
          memCacheWidth: 200,
        ),
        name: name,
        subtitle: store.address ?? (AppLocalizations.of(context)?.shopNoAddress ?? 'No address'),
        rating: rating,
        distance: distance > 0 ? '${distance.toStringAsFixed(1)} km' : null,
        isOpen: store.status?.isOpen,
        tags: [
          if (isRecommended) const _RecommendedTag(),
          if (store.isPickupOnly) const PickupOnlyTag(),
        ],
        trailing: storeId == null
            ? null
            : StoreFollowHeart(
                storeId: storeId,
                fallbackIsFollowed: store.isFollowed ?? false,
                fallbackFollowersCount: store.followersCount ?? 0,
                iconSize: 22,
                hitSize: DsSize.tapTarget,
              ),
        onTap: onTap,
      ),
    );
  }
}

/// "Recommended" tag on a store row (soft brand pill, AA text).
class _RecommendedTag extends StatelessWidget {
  const _RecommendedTag();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: ds.brandSoft, borderRadius: DsRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 12, color: ds.onBrandSoft),
          const SizedBox(width: 4),
          Text(
            AppLocalizations.of(context)?.recommended ?? 'Recommended',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ds.onBrandSoft),
          ),
        ],
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                               SHIMMER CARD                                  */
/* -------------------------------------------------------------------------- */
class ShimmerStoreCard extends StatelessWidget {
  const ShimmerStoreCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.xs + 2),
      child: Container(
        padding: const EdgeInsets.all(DsSpace.md),
        decoration: BoxDecoration(
          color: ds.surface,
          borderRadius: DsRadius.cardAll,
          boxShadow: DsShadow.card(ds),
        ),
        child: const Row(
          children: [
            DsSkeleton(width: 64, height: 64, borderRadius: DsRadius.cardAll),
            SizedBox(width: DsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DsSkeleton(width: 180, height: 16),
                  SizedBox(height: DsSpace.sm),
                  DsSkeleton(width: 120, height: 12),
                  SizedBox(height: DsSpace.sm),
                  DsSkeleton(width: 90, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
