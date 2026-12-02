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

/// Home "Popular Markets" (customer redesign, Dec 2026): a horizontal rail of the local markets inside
/// the market categories (Bapu Bazaar, Raja Park Market …), the ones with the most shops first.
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

/// The rail itself; draws nothing for an empty list.
class HomePopularMarketsRail extends StatelessWidget {
  const HomePopularMarketsRail({super.key, required this.markets, required this.onOpen});

  final List<MarketCategoryData> markets;
  final ValueChanged<MarketCategoryData> onOpen;

  static const double _tileWidth = 128;

  @override
  Widget build(BuildContext context) {
    if (markets.isEmpty) return const SizedBox.shrink();
    return HomeSection(
      title: AppLocalizations.of(context)?.homePopularMarkets ?? 'Popular Markets',
      onViewAll: () => GoRouter.of(context).push(AppRoutes.marketCategoryListPage),
      child: HomeRail(
        itemWidth: _tileWidth,
        children: [
          for (final market in markets)
            HomeMarketTile(market: market, pictureAspect: 1, onTap: () => onOpen(market)),
        ],
      ),
    );
  }
}
