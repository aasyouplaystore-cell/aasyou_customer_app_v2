import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:aasyou/screens/home_page/widgets/tablet_rows.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';

import '../../../config/helper.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../../l10n/app_localizations.dart';
import '../../../router/app_routes.dart';
import '../../../services/location/header_location.dart';
import '../../../utils/widgets/custom_circular_progress_indicator.dart';
import '../../../utils/widgets/custom_image_container.dart';
import '../../../utils/widgets/custom_market_category_card.dart';
import '../../../utils/widgets/custom_refresh_indicator.dart';
import '../../../utils/widgets/custom_scaffold/custom_scaffold.dart';
import '../../../utils/widgets/empty_states_page.dart';
import '../../../utils/widgets/header_location_gate.dart';
import '../../home_page/model/market_category_model.dart';
import '../../near_by_stores/view/nearyby_stores_page.dart';
import '../bloc/market_category_detail_bloc/market_category_detail_bloc.dart';
import '../bloc/market_category_detail_bloc/market_category_detail_event.dart';
import '../bloc/market_category_detail_bloc/market_category_detail_state.dart';
import '../bloc/market_category_stores_bloc/market_category_stores_bloc.dart';
import '../bloc/market_category_stores_bloc/market_category_stores_event.dart';
import '../bloc/market_category_stores_bloc/market_category_stores_state.dart';

/// Detail screen for a single Market Category.
///
/// Mirrors the web `/market-categories/[slug]` page:
///   * Banner hero with title + description (or leading thumb fallback
///     when `banner` is empty).
///   * Subcategories grid (recursive drill-down via Market Category card).
///   * Stores list filtered by `market_category_slug`.
///   * Runs off the header's delivery location (#196): "choose your
///     location" while none is chosen, "We're not here yet" when this market
///     does not serve it, and a new location refetches.
class MarketCategoryDetailPage extends StatelessWidget {
  final String slug;

  const MarketCategoryDetailPage({super.key, required this.slug});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final bloc = MarketCategoryDetailBloc();
            if (HeaderLocation.isSet) {
              bloc.add(FetchMarketCategoryDetail(slug: slug));
            }
            return bloc;
          },
        ),
        BlocProvider(
          create: (_) {
            final bloc = MarketCategoryStoresBloc();
            if (HeaderLocation.isSet) {
              bloc.add(FetchMarketCategoryStores(marketCategorySlug: slug));
            }
            return bloc;
          },
        ),
      ],
      child: _MarketCategoryDetailView(slug: slug),
    );
  }
}

class _MarketCategoryDetailView extends StatefulWidget {
  final String slug;
  const _MarketCategoryDetailView({required this.slug});

  @override
  State<_MarketCategoryDetailView> createState() =>
      _MarketCategoryDetailViewState();
}

class _MarketCategoryDetailViewState extends State<_MarketCategoryDetailView> {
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
      final storesBloc = context.read<MarketCategoryStoresBloc>();
      if (storesBloc.state is MarketCategoryStoresLoaded) {
        final loaded = storesBloc.state as MarketCategoryStoresLoaded;
        if (!loaded.hasReachedMax && !storesBloc.isLoadingMore) {
          storesBloc.add(LoadMoreMarketCategoryStores(
            marketCategorySlug: widget.slug,
          ));
        }
      }
    }
  }

  Future<void> _onRefresh() async {
    if (!HeaderLocation.isSet) return;
    context.read<MarketCategoryDetailBloc>().add(
          FetchMarketCategoryDetail(slug: widget.slug),
        );
    context.read<MarketCategoryStoresBloc>().add(
          FetchMarketCategoryStores(marketCategorySlug: widget.slug),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (widget.slug.isEmpty) {
      // Defensive guard for direct deep-links without a slug.
      return CustomScaffold(
        showViewCart: true,
        showAppBar: true,
        title: l10n?.marketCategories ?? 'Market Categories',
        body: Center(
            child: NoCategoryPage(
                onRetry: () => Navigator.maybeOf(context)?.maybePop())),
      );
    }

    return BlocBuilder<MarketCategoryDetailBloc, MarketCategoryDetailState>(
      builder: (context, detailState) {
        String title = l10n?.marketCategories ?? 'Market Categories';
        if (detailState is MarketCategoryDetailLoaded) {
          title = detailState.mainCategory?.title ??
              (l10n?.marketCategories ?? 'Market Categories');
        }

        return CustomScaffold(
          showViewCart: true,
          showAppBar: true,
          backgroundColor: context.ds.bg,
          title: title,
          onConnectivityRestored: (_) async {
            _onRefresh();
          },
          appBarActions: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).searchFieldLabel,
              onPressed: () {
                GoRouter.of(context).push(AppRoutes.search);
              },
              icon: const Icon(TablerIcons.search),
            ),
          ],
          body: HeaderLocationGate(
            onLocationChanged: (location) {
              if (location != null) _onRefresh();
            },
            builder: (context, _) => _buildBody(context, detailState),
          ),
        );
      },
    );
  }

  Widget _buildBody(
      BuildContext context, MarketCategoryDetailState detailState) {
    if (detailState is MarketCategoryDetailLoading ||
        detailState is MarketCategoryDetailInitial) {
      return const Center(child: CustomCircularProgressIndicator());
    }
    if (detailState is MarketCategoryDetailFailed) {
      return Center(child: NoCategoryPage(onRetry: _onRefresh));
    }
    if (detailState is MarketCategoryDetailLoaded &&
        detailState.mainCategory == null) {
      // The backend answers an empty `main_category_data` for a market that
      // does not serve the header location (no shop in its zone, or outside
      // the market's "Show up to (km)" radius, #170): not another place's
      // market, the same "We're not here yet" as the tabs (#196).
      return const NotServedHerePage();
    }
    if (detailState is MarketCategoryDetailLoaded) {
      // Tablets: a centred column of at most DsSize.maxPageWidth.
      return CustomRefreshIndicator(
        onRefresh: _onRefresh,
        child: DsContent(
          maxWidth: DsLayout.capFor(context, tablet: DsSize.maxPageWidth),
          child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _HeroHeader(mainCategory: detailState.mainCategory),
            ),
            SliverToBoxAdapter(
              child: _TitleDescription(mainCategory: detailState.mainCategory),
            ),
            if (detailState.subcategories.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: _SectionHeader(
                  title: AppLocalizations.of(context)?.shopByMarketCategory ??
                      'Shop by market',
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
                sliver: _SubcategoriesSliverGrid(
                  subcategories: detailState.subcategories,
                ),
              ),
            ],
            // A category that still has markets under it lists ONLY those
            // markets — its stores are reachable inside each market, and
            // listing them here too showed the same store at two levels.
            // Stores render only on a leaf market (no subcategories).
            if (detailState.subcategories.isEmpty) ...[
              SliverToBoxAdapter(
                child: _SectionHeader(
                  title: AppLocalizations.of(context)?.storesInThisMarket ??
                      'Stores in this market',
                ),
              ),
              _StoresSliverSection(marketCategorySlug: widget.slug),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: DsCartBar.reservedHeight)),
          ],
        ),
        ),
      );
    }

    return const Center(child: CustomCircularProgressIndicator());
  }
}

/// The hero's 3:1 frame; on tablets at most [maxTabletHeight] tall (cover-cropped), so the banner never
/// fills the screen.
class _HeroFrame extends StatelessWidget {
  const _HeroFrame({required this.child});

  final Widget child;

  static const double maxTabletHeight = 280;

  @override
  Widget build(BuildContext context) {
    if (!context.isTablet) return AspectRatio(aspectRatio: 3 / 1, child: child);
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: double.infinity,
        height: math.min(constraints.maxWidth / 3, maxTabletHeight),
        child: child,
      ),
    );
  }
}

/// Banner hero: the wide banner in a rounded card, or - when the market has no wide banner yet - a compact
/// card with the market picture and name (so the screen never has a blank hero).
class _HeroHeader extends StatelessWidget {
  final MarketCategoryData? mainCategory;
  const _HeroHeader({required this.mainCategory});

  static bool _isCustomColor(String? hex) {
    if (hex == null) return false;
    final v = hex.trim().toLowerCase();
    if (v.isEmpty) return false;
    return v != '#000000' && v != '#ffffff' && v != '#000' && v != '#fff';
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final cat = mainCategory;
    // The hero takes the WIDE banner only. `banner` is the 4:5 portrait the
    // home cover tiles use; painting it here (as this did) left the artwork a
    // narrow sliver floating in an empty 3:1 strip. A market with no wide
    // banner yet falls through to the compact title strip below, which is a
    // deliberate layout rather than a broken hero.
    final wideBanner = cat?.wideBanner;
    final image = cat?.image;

    if (wideBanner != null && wideBanner.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, 0),
        child: ClipRRect(
          borderRadius: DsRadius.dialogAll,
          child: _HeroFrame(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: ds.brandSoft),
                CachedNetworkImage(
                  imageUrl: wideBanner,
                  // 3:1 is the shape the admin crops to, so this fills the hero
                  // exactly; an off-ratio legacy upload fills it too rather than
                  // showing bars.
                  fit: BoxFit.cover,
                  memCacheWidth: 1200,
                  placeholder: (_, __) => ColoredBox(color: ds.brandSoft),
                  errorWidget: (_, __, ___) => Container(
                    color: ds.brandSoft,
                    alignment: Alignment.center,
                    child: Icon(Icons.image_outlined, color: ds.onBrandSoft, size: 36),
                  ),
                ),
                // Gradient overlay for legibility of any badge / future text.
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.0),
                        Colors.black.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                ),
                // Store count pill intentionally hidden — design preference.
              ],
            ),
          ),
        ),
      );
    }

    // No banner — a card with the market picture and name, on the backend background_color when set.
    final bgColor = _isCustomColor(cat?.backgroundColor)
        ? hexStringToColor(cat!.backgroundColor)
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, 0),
      child: DsCard(
        color: bgColor ?? ds.brandSoft,
        padding: const EdgeInsets.all(DsSpace.lg),
        child: Row(
          children: [
            if (image != null && image.isNotEmpty)
              ClipRRect(
                borderRadius: DsRadius.tileAll,
                child: SizedBox(
                  width: 72,
                  height: 72,
                  // Fills the square. `image` arrives in whatever shape the
                  // admin uploaded, and containing it left gaps down the sides
                  // of the thumb.
                  child: CustomImageContainer(
                    imagePath: image,
                    fit: BoxFit.cover,
                    memCacheWidth: 240,
                  ),
                ),
              ),
            if (image != null && image.isNotEmpty) const SizedBox(width: DsSpace.md),
            Expanded(
              child: Text(
                cat?.title ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: DsText.sectionTitle(ds).copyWith(color: bgColor == null ? ds.onBrandSoft : null),
              ),
            ),
            // Store count pill intentionally hidden — design preference.
          ],
        ),
      ),
    );
  }
}


/// Title + description block under the hero.
class _TitleDescription extends StatelessWidget {
  final MarketCategoryData? mainCategory;
  const _TitleDescription({required this.mainCategory});

  @override
  Widget build(BuildContext context) {
    // Title is already shown in the app bar — render only the description here.
    final description = mainCategory?.description;
    if (description == null || description.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, 0),
      child: Text(description, style: DsText.body(context.ds)),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return DsSectionHeader(
      title: title,
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.xl, DsSpace.lg, DsSpace.md),
    );
  }
}

/// Sliver grid wrapper around [CustomMarketCategoryCard] so the detail
/// page's nested grid scrolls with the rest of the screen and supports
/// recursive drill-down (tap pushes another detail screen via the same
/// route).
class _SubcategoriesSliverGrid extends StatelessWidget {
  final List<MarketCategoryData> subcategories;
  const _SubcategoriesSliverGrid({required this.subcategories});

  int _crossAxisCount(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w >= 1200) return 8;
    if (w >= 800) return 5;
    if (w >= 600) return 4;
    if (w >= 400) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    // Tablets: 5 (portrait) / 6 (landscape) columns with DsSpace gaps.
    if (context.isTablet) {
      return SliverLayoutBuilder(
        builder: (context, constraints) => _grid(
          context,
          columns: DsLayout.columns(context, phone: 3, tablet: 5, wide: 6, width: constraints.crossAxisExtent),
          spacing: DsSpace.md,
        ),
      );
    }
    return _grid(context, columns: _crossAxisCount(context), spacing: MediaQuery.of(context).size.width * 0.03);
  }

  Widget _grid(BuildContext context, {required int columns, required double spacing}) {
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: 4 / 5,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = subcategories[index];
          return CustomMarketCategoryCard(
            data: item,
            onTap: () {
              final slug = item.slug ?? '';
              if (slug.isEmpty) return;
              GoRouter.of(context).push(
                AppRoutes.marketCategoryDetailPage,
                extra: {'slug': slug},
              );
            },
          );
        },
        childCount: subcategories.length,
      ),
    );
  }
}

/// Stores sliver section. Reuses [StoreCardBanner] from the Nearby Stores
/// page so the visual identity matches that screen exactly.
class _StoresSliverSection extends StatelessWidget {
  final String marketCategorySlug;
  const _StoresSliverSection({required this.marketCategorySlug});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketCategoryStoresBloc, MarketCategoryStoresState>(
      builder: (context, state) {
        if (state is MarketCategoryStoresLoading ||
            state is MarketCategoryStoresInitial) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CustomCircularProgressIndicator()),
            ),
          );
        }

        if (state is MarketCategoryStoresFailed) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: DsSpace.xxl),
              child: Center(
                child: NoStorePage(
                  onRetry: () {
                    context.read<MarketCategoryStoresBloc>().add(
                          FetchMarketCategoryStores(
                            marketCategorySlug: marketCategorySlug,
                          ),
                        );
                  },
                ),
              ),
            ),
          );
        }

        if (state is MarketCategoryStoresLoaded) {
          final stores = state.stores.stores;
          if (stores.isEmpty) {
            // No shop of this market serves the header location (the list
            // carries its coordinates): "We're not here yet", like the tabs
            // (#196).
            return const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: DsSpace.xxl),
                child: Center(child: NotServedHerePage()),
              ),
            );
          }

          if (context.isTablet) return _tabletGrid(context, state);

          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index >= stores.length) {
                  return state.hasReachedMax
                      ? const SizedBox.shrink()
                      : const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child:
                              Center(child: CustomCircularProgressIndicator()),
                        );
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
              childCount: stores.length + (state.hasReachedMax ? 0 : 1),
            ),
          );
        }

        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }

  /// Tablets: the store cards in rows of 2 (portrait) / 3 (landscape), equally tall per row.
  Widget _tabletGrid(BuildContext context, MarketCategoryStoresLoaded state) {
    final stores = state.stores.stores;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final columns = DsLayout.columns(context, phone: 1, tablet: 2, wide: 3, width: constraints.crossAxisExtent);
        final rows = TabletRows.rowCount(stores.length, columns);
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, row) {
              if (row >= rows) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CustomCircularProgressIndicator()),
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
            childCount: rows + (state.hasReachedMax ? 0 : 1),
          ),
        );
      },
    );
  }
}
