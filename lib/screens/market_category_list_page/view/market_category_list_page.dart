import 'package:flutter/material.dart';
import 'package:aasyou/screens/home_page/widgets/tablet_rows.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../router/app_routes.dart';
import '../../../services/location/header_location.dart';
import '../../../utils/widgets/custom_circular_progress_indicator.dart';
import '../../../utils/widgets/custom_refresh_indicator.dart';
import '../../../utils/widgets/custom_scaffold/custom_scaffold.dart';
import '../../../utils/widgets/empty_states_page.dart';
import '../../../utils/widgets/header_location_gate.dart';
import '../bloc/all_market_categories_bloc/all_market_categories_bloc.dart';
import '../bloc/all_market_categories_bloc/all_market_categories_event.dart';
import '../bloc/all_market_categories_bloc/all_market_categories_state.dart';
import '../widgets/market_category_grid_widget.dart';
import '../widgets/markets_address_row.dart';

/// Full-screen listing of all Market Categories.
///
/// Mirrors [CategoryListPage]:
///   * AppBar via [CustomScaffold] (back button, view-cart, search action).
///   * Pull-to-refresh ([CustomRefreshIndicator]).
///   * Infinite scroll via a [ScrollController] firing
///     [FetchMoreAllMarketCategories] when the user is within 200 px of the
///     bottom (same pattern as the Categories listing).
///   * Runs off the header's delivery location (#196): nothing is fetched
///     and "choose your location" shows while none is chosen, "We're not
///     here yet" when no market serves it, and a new location refetches.
class MarketCategoryListPage extends StatelessWidget {
  const MarketCategoryListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Not lazy: the list sits behind the location gate, and a bloc first
      // read by a location change would fetch twice (create + refresh).
      lazy: false,
      create: (context) {
        final bloc = AllMarketCategoriesBloc();
        if (HeaderLocation.isSet) bloc.add(FetchAllMarketCategories());
        return bloc;
      },
      child: const _MarketCategoryListView(),
    );
  }
}

class _MarketCategoryListView extends StatefulWidget {
  const _MarketCategoryListView();

  @override
  State<_MarketCategoryListView> createState() =>
      _MarketCategoryListViewState();
}

class _MarketCategoryListViewState extends State<_MarketCategoryListView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.offset;

    if (current >= (maxScroll - 200)) {
      context
          .read<AllMarketCategoriesBloc>()
          .add(FetchMoreAllMarketCategories());
    }
  }

  Future<void> _onRefresh() async {
    if (!HeaderLocation.isSet) return;
    context.read<AllMarketCategoriesBloc>().add(FetchAllMarketCategories());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomScaffold(
      showViewCart: true,
      backgroundColor: context.ds.bg,
      onConnectivityRestored: (_) async {
        _onRefresh();
      },
      title: l10n?.marketCategories ?? 'Market Categories',
      appBarActions: [
        IconButton(
          tooltip: MaterialLocalizations.of(context).searchFieldLabel,
          onPressed: () {
            GoRouter.of(context).push(AppRoutes.search);
          },
          icon: const Icon(TablerIcons.search),
        ),
      ],
      showAppBar: true,
      // The Change Location flow saves the new location from the map picker
      // AFTER the bottom sheet has already popped, so awaiting the sheet
      // refetches too early. The gate listens to the actual save.
      body: HeaderLocationGate(
        onLocationChanged: (location) {
          if (location != null) _onRefresh();
        },
        builder: (context, _) =>
            BlocBuilder<AllMarketCategoriesBloc, AllMarketCategoriesState>(
              builder: (context, state) {
                // Loading + first-frame Initial → centered spinner.
                if (state is AllMarketCategoriesLoading ||
                    state is AllMarketCategoriesInitial) {
                  return const Center(
                    child: CustomCircularProgressIndicator(),
                  );
                }

                // Error → reuse NoCategoryPage with onRetry.
                if (state is AllMarketCategoriesFailed) {
                  return Center(
                    child: NoCategoryPage(onRetry: _onRefresh),
                  );
                }

                if (state is AllMarketCategoriesLoaded) {
                  final hasData = state.categoryData.isNotEmpty;

                  return CustomRefreshIndicator(
                    onRefresh: _onRefresh,
                    child: hasData
                        ? LayoutBuilder(builder: (context, constraints) => ListView(
                            controller: _scrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            // Tablets: a centred column of at most DsSize.maxPageWidth.
                            padding: context.isTablet
                                ? tabletPageInsets(constraints.maxWidth, top: DsSpace.lg, bottom: DsSpace.lg)
                                : const EdgeInsets.all(DsSpace.lg),
                            children: [
                              const MarketsAddressRow(),
                              const SizedBox(height: DsSpace.lg),
                              MarketCategoryGridWidget(
                                categories: state.categoryData,
                                padding: EdgeInsets.zero,
                              ),
                              if (state.isLoadingMore)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 24.0),
                                  child: Center(
                                      child: CustomCircularProgressIndicator()),
                                ),
                              const SizedBox(height: DsCartBar.reservedHeight), // safe bottom inset
                            ],
                          ))
                        // Markets are zone-scoped (the header location's
                        // coordinates go with the request): an empty list means
                        // no market serves this place - the same "We're not here
                        // yet" as Home and Stores (#196).
                        : const NotServedHerePage(),
                  );
                }

                // Fallback — should never hit.
                return const Center(child: CustomCircularProgressIndicator());
              },
            ),
      ),
    );
  }
}
