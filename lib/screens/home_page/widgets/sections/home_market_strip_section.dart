import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../router/app_routes.dart';
import '../../bloc/market_category/market_category_bloc.dart';
import '../../bloc/market_category/market_category_state.dart';
import '../../model/market_category_model.dart';
import 'home_header_section.dart';
import 'home_market_categories_section.dart';
import 'home_picks.dart';
import 'home_section_frame.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Home "Market Categories" (owner's home design, 15 Dec 2026): a horizontal strip of cards - the market's
/// photo on top, then an icon and the name on a pastel band (a different pastel per card) - with
/// "Browse markets near you" and a "View all →" pill to the full Markets list.
///
/// Data: [HomeMarketCategoriesBloc] (`GET market-categories`, zone-filtered, top-level categories only).
/// Hidden when the list is empty or fails; a skeleton while loading.
class HomeMarketStripSection extends StatelessWidget {
  const HomeMarketStripSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeMarketCategoriesBloc, HomeMarketCategoriesState>(
      builder: (context, state) {
        if (state is HomeMarketCategoriesLoaded) {
          final roots = homeRootMarkets(state.categoryData).where((m) => (m.slug ?? '').isNotEmpty).toList();
          if (roots.isEmpty) return const SizedBox.shrink();
          final l10n = AppLocalizations.of(context);
          return Padding(
            padding: const EdgeInsets.only(top: DsSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                HomePillSectionHeader(
                  title: l10n?.marketCategories ?? 'Market Categories',
                  subtitle: l10n?.homeMarketCategoriesSubtitle ?? 'Browse markets near you',
                  onViewAll: () => GoRouter.of(context).push(AppRoutes.marketCategoryListPage),
                ),
                LayoutBuilder(builder: (context, constraints) {
                  final width = constraints.maxWidth.isFinite ? constraints.maxWidth : MediaQuery.sizeOf(context).width;
                  return HomeRail(
                    itemWidth: homeMarketCardWidth(width),
                    gap: _gap,
                    children: [
                      for (var i = 0; i < roots.length; i++)
                        HomeMarketStripCard(
                          market: roots[i],
                          index: i,
                          onTap: () => openHomeMarket(context, roots[i]),
                        ),
                    ],
                  );
                }),
              ],
            ),
          );
        }
        if (state is HomeMarketCategoriesLoading || state is HomeMarketCategoriesInitial) {
          return const _StripSkeleton();
        }
        return const SizedBox.shrink();
      },
    );
  }
}

const double _gap = 10;

/// Card width for a strip [width] dp wide: four cards across a phone (as in the design), never narrower than
/// 84dp (small phones scroll) nor wider than 150dp (tablets show more cards).
double homeMarketCardWidth(double width) {
  final four = (width - 2 * kHomeGutter - 3 * _gap) / 4;
  return four.clamp(84.0, 150.0).toDouble();
}

/// Pastel band + its ink, light and dark, per card position (the design: peach, mint, pink, cream...).
({Color band, Color ink}) homeMarketPastel(DsPalette ds, int index) {
  const light = <(Color, Color)>[
    (Color(0xFFFFEDE3), Color(0xFFC2410C)), // peach / brand
    (Color(0xFFE6F6EA), Color(0xFF15803D)), // mint / green
    (Color(0xFFFDE8EF), Color(0xFFBE185D)), // pink
    (Color(0xFFFFF4DF), Color(0xFF92400E)), // cream / brown
    (Color(0xFFEDE9FE), Color(0xFF6D28D9)), // lavender / violet
    (Color(0xFFE3F0FD), Color(0xFF1D4ED8)), // sky / blue
  ];
  const dark = <(Color, Color)>[
    (Color(0xFF3A2416), Color(0xFFFB923C)),
    (Color(0xFF12261A), Color(0xFF4ADE80)),
    (Color(0xFF2E1520), Color(0xFFF472B6)),
    (Color(0xFF2A2110), Color(0xFFFBBF24)),
    (Color(0xFF231A3A), Color(0xFFC4B5FD)),
    (Color(0xFF172338), Color(0xFF60A5FA)),
  ];
  final list = ds.isDark ? dark : light;
  final pick = list[index % list.length];
  return (band: pick.$1, ink: pick.$2);
}

/// An icon for a market from its name (Sabzi Mandi → leaf, Kapda Market → shirt, Hardware → tools...);
/// a shop front otherwise.
IconData homeMarketIcon(String? title) {
  final t = (title ?? '').toLowerCase();
  bool has(List<String> words) => words.any(t.contains);
  if (has(['sabzi', 'sabji', 'vegetable', 'fruit', 'mandi', 'fresh'])) return TablerIcons.leaf;
  if (has(['kapda', 'kapde', 'cloth', 'fashion', 'garment', 'textile', 'saree', 'wear'])) return TablerIcons.shirt;
  if (has(['hardware', 'tool', 'plywood', 'sanitary', 'paint', 'building material'])) return TablerIcons.tools;
  if (has(['mobile', 'electronic', 'phone', 'telecom', 'computer'])) return TablerIcons.device_mobile;
  if (has(['medical', 'medicine', 'pharma', 'chemist', 'health'])) return TablerIcons.pill;
  if (has(['sweet', 'bakery', 'bakers', 'mithai', 'cake'])) return TablerIcons.cake;
  if (has(['grocery', 'kirana', 'general store', 'mart', 'provision'])) return TablerIcons.basket;
  return TablerIcons.building_store;
}

/// One market in the strip: photo (3:2) on top, then the icon and the two-line name on the card's pastel.
class HomeMarketStripCard extends StatelessWidget {
  const HomeMarketStripCard({
    super.key,
    required this.market,
    required this.index,
    required this.onTap,
  });

  final MarketCategoryData market;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final pastel = homeMarketPastel(ds, index);
    final title = market.title ?? '';
    final picture = market.image ?? market.banner ?? '';
    return Semantics(
      container: true,
      button: true,
      label: title,
      onTap: onTap,
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: pastel.band,
          borderRadius: BorderRadius.circular(18),
          boxShadow: DsShadow.card(ds),
          border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1.25,
                  child: HomeMarketPicture(path: picture, title: title),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(6, DsSpace.sm, 4, DsSpace.sm + 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(homeMarketIcon(title), size: 18, color: pastel.ink),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ds.textStrong,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StripSkeleton extends StatelessWidget {
  const _StripSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: DsSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(kHomeGutter, 0, kHomeGutter, DsSpace.md),
            child: DsSkeleton(width: 180, height: 22),
          ),
          LayoutBuilder(builder: (context, constraints) {
            final w = homeMarketCardWidth(constraints.maxWidth);
            final count = ((constraints.maxWidth - kHomeGutter) / (w + _gap)).ceil().clamp(1, 8);
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: kHomeGutter),
              child: Row(
                children: [
                  for (var i = 0; i < count; i++) ...[
                    if (i > 0) const SizedBox(width: _gap),
                    DsSkeleton(width: w, height: w / 1.25 + 52, borderRadius: BorderRadius.circular(18)),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
