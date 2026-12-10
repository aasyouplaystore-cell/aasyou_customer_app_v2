import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../router/app_routes.dart';
import '../../bloc/market_category/market_category_bloc.dart';
import '../../bloc/market_category/market_category_state.dart';
import '../../model/market_category_model.dart';
import 'home_market_categories_section.dart';
import 'home_picks.dart';
import 'home_section_frame.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Home "Popular Markets" (customer redesign, Dec 2026): the local markets inside the market categories
/// (Bapu Bazaar, Raja Park Market …), the ones with the most shops first, as a 2-column grid of cards with a
/// big picture on top and the full name + shop count under it (#169). Four at most; "View all" lists every
/// market.
///
/// Data: [HomeMarketCategoriesLoaded.subMarkets] (`GET market-categories/sub-categories`, zone-filtered,
/// only markets with shops) — see [homePopularMarkets]. Replaces the old "Markets Near You" strip, which
/// looked for local markets in the categories list (that endpoint only returns top-level categories, so
/// the strip never showed in production). Hidden while loading, on failure and when there are none.
class HomePopularMarketsSection extends StatelessWidget {
  const HomePopularMarketsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeMarketCategoriesBloc, HomeMarketCategoriesState>(
      builder: (context, state) {
        if (state is! HomeMarketCategoriesLoaded) return const SizedBox.shrink();
        return HomePopularMarketsRail(
          markets: homePopularMarkets(categories: state.categoryData, subMarkets: state.subMarkets),
          onOpen: (market) => openHomeMarket(context, market),
        );
      },
    );
  }
}

/// The section itself; draws nothing for an empty list.
class HomePopularMarketsRail extends StatelessWidget {
  const HomePopularMarketsRail({super.key, required this.markets, required this.onOpen});

  final List<MarketCategoryData> markets;
  final ValueChanged<MarketCategoryData> onOpen;

  /// Two rows of two; "View all" lists the rest.
  static const int maxShown = 4;

  @override
  Widget build(BuildContext context) {
    if (markets.isEmpty) return const SizedBox.shrink();
    return HomeSection(
      title: AppLocalizations.of(context)?.homePopularMarkets ?? 'Popular Markets',
      onViewAll: () => GoRouter.of(context).push(AppRoutes.marketCategoryListPage),
      child: HomeTwoColumnGrid(
        tabletColumns: 2,
        wideColumns: 3,
        children: [
          for (final market in markets.take(
              context.isTablet ? HomeTwoColumnGrid.columnsFor(context, tablet: 2, wide: 3) * 2 : maxShown))
            HomePopularMarketCard(market: market, onTap: () => onOpen(market)),
        ],
      ),
    );
  }
}

/// One popular market: a big picture on top (client, 3 Dec 2026 #169: the small square picture with the name
/// cut off "sahi nahi aa raha"), then the full name (2 lines), the shop count and a ›.
class HomePopularMarketCard extends StatelessWidget {
  const HomePopularMarketCard({super.key, required this.market, required this.onTap});

  final MarketCategoryData market;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final title = market.title ?? '';
    final caption = homeStoreCountLabel(context, market.storeCount);
    final picture = (market.image?.isNotEmpty ?? false) ? market.image! : (market.banner ?? '');
    return Semantics(
      container: true,
      button: true,
      label: [title, if (caption != null) caption].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: DsCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(DsRadius.card)),
              child: AspectRatio(
                // Same 3:2 shape as the admin crop frame and the Market Categories cards (#171).
                aspectRatio: 3 / 2,
                child: HomeMarketPicture(path: picture, title: title),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(DsSpace.md, DsSpace.sm, DsSpace.xs, DsSpace.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: ds.textStrong, height: 1.25),
                        ),
                        if (caption != null) ...[
                          const SizedBox(height: 2),
                          Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.caption(ds)),
                        ],
                      ],
                    ),
                  ),
                  const HomeChevron(size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
