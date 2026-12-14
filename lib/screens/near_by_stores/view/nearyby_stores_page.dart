import 'package:aasyou/config/image_aspects.dart';
import 'dart:math' as math;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/screens/home_page/widgets/tablet_rows.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/near_by_stores/bloc/near_by_store/near_by_store_bloc.dart';
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_banner_card.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';
import '../../../services/location/header_location.dart';
import '../../../utils/widgets/custom_refresh_indicator.dart';
import '../../../utils/widgets/header_location_gate.dart';

class NearbyStoresPage extends StatefulWidget {
  const NearbyStoresPage({super.key});

  /// The home search box finds shops (client 2026-11-19): it bumps this and opens this tab, which then
  /// focuses its search box. A plain tab switch leaves the box alone.
  static final ValueNotifier<int> searchRequests = ValueNotifier<int>(0);

  /// What the home voice search heard, set just before [searchRequests] is bumped: the tab answering the
  /// request puts it in the search box and searches it at once.
  static String? pendingQuery;

  /// The last request this tab answered; static because the tab page can be rebuilt.
  static int _answeredRequest = 0;

  @override
  State<NearbyStoresPage> createState() => _NearbyStoresPageState();
}

class _NearbyStoresPageState extends State<NearbyStoresPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late NearByStoreBloc _bloc;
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
    // First build: the post-frame _fetchStores below already fetches with a voice query in place.
    _answerSearchRequest(fetch: false);
    // The header's delivery location (#196); none chosen = nothing to fetch, the gate asks for one.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchStores();
    });
  }

  /// The shops serving the header location (its coordinates go with the request), for the current search.
  void _fetchStores() {
    if (!HeaderLocation.isSet) return;
    _bloc.add(FetchNearByStores(
      perPage: 15,
      searchQuery: _currentSearchQuery,
    ));
  }

  void _answerSearchRequest({bool fetch = true}) {
    final request = NearbyStoresPage.searchRequests.value;
    if (request <= NearbyStoresPage._answeredRequest) return;
    NearbyStoresPage._answeredRequest = request;
    final voiceQuery = NearbyStoresPage.pendingQuery?.trim() ?? '';
    NearbyStoresPage.pendingQuery = null;
    if (voiceQuery.isNotEmpty) {
      // Home voice search: the words in the box and searched now; no keyboard over the results.
      _currentSearchQuery = voiceQuery;
      _searchController.text = voiceQuery;
      if (fetch) _performSearch(voiceQuery);
      return;
    }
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
    if (!HeaderLocation.isSet) return;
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

    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200 &&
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
    // _bloc is the app-wide NearByStoreBloc (global_bloc_providers.dart); its BlocProvider owns and closes it.
    // Closing it here killed it for the next visit of this tab and for Home: "Cannot add new events after
    // calling close" on the next search/fetch (Crashlytics 06aae1e9).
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
        // Tablets: a form-width search field instead of one across the page.
        bottom: context.isTablet
            ? Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: DsSize.maxFormWidth),
                  child: _buildSearchBar(),
                ),
              )
            : _buildSearchBar(),
      ),
      // Runs off the header's delivery location (#196): "choose your location" while none is chosen, a new
      // location fetches again (with the current search).
      body: HeaderLocationGate(
        onLocationChanged: (location) {
          if (location != null) _fetchStores();
        },
        builder: (context, _) {
          return BlocProvider.value(
            value: _bloc,
            child: CustomRefreshIndicator(
              onRefresh: () async {
                _fetchStores();
              },
              child: BlocBuilder<NearByStoreBloc, NearByStoreState>(
                builder: (context, state) {
                  if (state is NearByStoreInitial || state is NearByStoreLoading) {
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
                      // A search with no match: offer to clear it. No search: no shop serves this place - the
                      // same "We're not here yet" as Home and Markets (#196).
                      if (_currentSearchQuery.isNotEmpty) {
                        return NoStorePage(
                          onRetry: () {
                            _clearSearch();
                          },
                        );
                      }
                      return const NotServedHerePage();
                    }

                    if (context.isTablet) return _buildTabletGrid(context, state);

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

  /// Tablets: the store cards in rows of 2 (portrait) / 3 (landscape), equally tall per row, inside a
  /// centred [DsSize.maxPageWidth] column. Same cards, taps and paging as the phone list.
  Widget _buildTabletGrid(BuildContext context, NearByStoreLoaded state) {
    final stores = state.stores.stores;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, DsSize.maxPageWidth);
        final columns = DsLayout.columns(context, phone: 1, tablet: 2, wide: 3, width: width);
        final rows = TabletRows.rowCount(stores.length, columns);
        return ListView.builder(
          clipBehavior: Clip.antiAlias,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            top: DsSpace.sm,
            bottom: DsCartBar.reservedHeight,
            left: (constraints.maxWidth - width) / 2,
            right: (constraints.maxWidth - width) / 2,
          ),
          controller: _scrollController,
          itemCount: rows + (state.hasReachedMax ? 0 : 1),
          itemBuilder: (context, row) {
            if (row >= rows) {
              return TabletRow(
                columns: columns,
                gap: 0,
                children: List.generate(columns, (_) => const ShimmerStoreCard()),
              );
            }
            // The cards bring their own 16dp side / 8dp vertical margins.
            return TabletRow(
              columns: columns,
              gap: 0,
              children: [
                for (final store in TabletRows.rowOf(stores, row, columns))
                  StoreCardBanner(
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
                  ),
              ],
            );
          },
        );
      },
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
/// One store on the Stores tab (also the market-detail stores list): the big cover-photo card.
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
    return StoreBannerCard(store: store, onTap: onTap, isRecommended: isRecommended);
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
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.sm),
      child: Container(
        decoration: BoxDecoration(
          color: ds.surface,
          borderRadius: DsRadius.cardAll,
          boxShadow: DsShadow.card(ds),
        ),
        clipBehavior: Clip.antiAlias,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: ImageAspects.storeBanner, // every shop banner is uploaded 2:1; any other frame cuts the name off
              child: DsSkeleton(width: double.infinity, height: double.infinity, borderRadius: BorderRadius.zero),
            ),
            Padding(
              padding: EdgeInsets.all(DsSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DsSkeleton(width: 180, height: 18),
                  SizedBox(height: DsSpace.sm),
                  DsSkeleton(width: 120, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
