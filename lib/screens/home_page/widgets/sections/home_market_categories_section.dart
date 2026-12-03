import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../router/app_routes.dart';
import '../../bloc/market_category/market_category_bloc.dart';
import '../../bloc/market_category/market_category_state.dart';
import '../../model/market_category_model.dart';
import '../home_blur_fill_image.dart';
import 'home_picks.dart';
import 'home_section_frame.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Home "Market Categories" (customer redesign, Dec 2026): a 2-column grid of category tiles (picture,
/// name, shop count) with "View all" to the full list.
///
/// Balanced for any count: on phones an odd count puts the first category in a full-width tile, so one
/// category is one wide card (no lone half tile next to empty space), three are one wide + two, and
/// from four on the grid shows four (2 x 2) and "View all" lists the rest.
///
/// Data: [HomeMarketCategoriesBloc] (`GET market-categories`, zone-filtered). Hidden when the list is
/// empty or fails; a skeleton while loading.
class HomeMarketCategoriesSection extends StatelessWidget {
  const HomeMarketCategoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeMarketCategoriesBloc, HomeMarketCategoriesState>(
      // The sub-markets arriving later do not change this grid.
      buildWhen: (previous, current) =>
          !(previous is HomeMarketCategoriesLoaded &&
              current is HomeMarketCategoriesLoaded &&
              identical(previous.categoryData, current.categoryData)),
      builder: (context, state) {
        if (state is HomeMarketCategoriesLoaded) {
          final roots = homeRootMarkets(state.categoryData);
          if (roots.isEmpty) return const SizedBox.shrink();
          return HomeSection(
            title: AppLocalizations.of(context)?.marketCategories ?? 'Market Categories',
            subtitle: AppLocalizations.of(context)?.homeMarketCategoriesSubtitle ?? 'Browse markets near you',
            onViewAll: () => GoRouter.of(context).push(AppRoutes.marketCategoryListPage),
            child: HomeMarketCategoriesGrid(
              categories: roots,
              onOpen: (market) => openHomeMarket(context, market),
            ),
          );
        }

        if (state is HomeMarketCategoriesLoading || state is HomeMarketCategoriesInitial) {
          return const _LoadingSection();
        }

        // Failed → hide, so a network blip here doesn't break the rest of the home tab.
        return const SizedBox.shrink();
      },
    );
  }
}

/// Opens a market's detail page (same route and `extra` as before the redesign).
void openHomeMarket(BuildContext context, MarketCategoryData market) {
  final slug = market.slug;
  if (slug == null || slug.isEmpty) return;
  GoRouter.of(context).push(
    AppRoutes.marketCategoryDetailPage,
    extra: {'slug': slug},
  );
}

/// The category tiles in rows of two (four on tablets); see [HomeMarketCategoriesSection] for the rules.
class HomeMarketCategoriesGrid extends StatelessWidget {
  const HomeMarketCategoriesGrid({
    super.key,
    required this.categories,
    required this.onOpen,
  });

  final List<MarketCategoryData> categories;
  final ValueChanged<MarketCategoryData> onOpen;

  static const double _gap = DsSpace.md;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kHomeGutter),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite ? constraints.maxWidth : MediaQuery.sizeOf(context).width;
          // Phones: 2 (4 in landscape). Tablets: 3 (portrait) / 6 (landscape) phone-sized tiles, two rows.
          final columns = context.isTablet
              ? DsLayout.columns(context, phone: 2, tablet: 3, wide: 6, width: width)
              : (width >= 560 ? 4 : 2);
          // Two rows at most (4 tiles on a phone); "View all" lists the rest.
          final visible = categories.take(columns * 2).toList();

          final rows = <List<MarketCategoryData>>[];
          var start = 0;
          // Phones: an odd count opens with one full-width tile.
          if (columns == 2 && visible.length.isOdd) {
            rows.add([visible.first]);
            start = 1;
          }
          for (var i = start; i < visible.length; i += columns) {
            rows.add(visible.sublist(i, (i + columns).clamp(0, visible.length)));
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var r = 0; r < rows.length; r++) ...[
                if (r > 0) const SizedBox(height: _gap),
                _row(rows[r], columns),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _row(List<MarketCategoryData> row, int columns) {
    if (row.length == 1 && columns == 2) {
      return HomeMarketTile(market: row.first, onTap: () => onOpen(row.first), wide: true);
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var c = 0; c < columns; c++) ...[
            if (c > 0) const SizedBox(width: _gap),
            Expanded(
              child: c < row.length
                  ? HomeMarketTile(market: row[c], onTap: () => onOpen(row[c]))
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }
}

/// One market category as a card (owner's home reference, 2 Dec 2026): the picture on top, then a white
/// strip with a small brand badge on the picture's edge, the name (2 lines), the number of shops and a ›.
/// [wide] = the full-width tile (prefers the market's wide banner art). One button.
class HomeMarketTile extends StatelessWidget {
  const HomeMarketTile({
    super.key,
    required this.market,
    required this.onTap,
    this.wide = false,
    this.pictureAspect,
  });

  final MarketCategoryData market;
  final VoidCallback onTap;
  final bool wide;

  /// Picture width / height; defaults to 2.4 for [wide] tiles and 3:2 otherwise.
  final double? pictureAspect;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final title = market.title ?? '';
    final caption = homeStoreCountLabel(context, market.storeCount);
    final wideArt = market.wideBanner ?? '';
    final picture = wide && wideArt.isNotEmpty ? wideArt : (market.image ?? market.banner ?? '');

    return Semantics(
      container: true,
      button: true,
      label: [title, if (caption != null) caption].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: ds.surface,
          borderRadius: DsRadius.cardAll,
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
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AspectRatio(
                      aspectRatio: pictureAspect ?? (wide ? 2.4 : 3 / 2),
                      child: HomeMarketPicture(path: picture, title: title),
                    ),
                    // The small brand badge sitting on the picture's bottom edge.
                    const PositionedDirectional(start: DsSpace.md, bottom: -_badgeSize / 2, child: _MarketBadge()),
                  ],
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      DsSpace.md, _badgeSize / 2 + DsSpace.sm - 2, DsSpace.sm, DsSpace.md),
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
                              style: TextStyle(
                                fontSize: wide ? 16 : 14.5,
                                fontWeight: FontWeight.w700,
                                color: ds.textStrong,
                                height: 1.25,
                              ),
                            ),
                            if (caption != null) ...[
                              const SizedBox(height: 2),
                              Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.caption(ds)),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: DsSpace.xs),
                      const HomeChevron(),
                    ],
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

const double _badgeSize = 28;

/// Brand square with a white shop icon (decorative).
class _MarketBadge extends StatelessWidget {
  const _MarketBadge();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      width: _badgeSize,
      height: _badgeSize,
      decoration: BoxDecoration(
        color: ds.brand,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ds.surface, width: 2),
      ),
      child: Icon(TablerIcons.building_store, size: 15, color: ds.onBrand),
    );
  }
}

/// The brand "›" at the end of a home card (decorative: the whole card is the button).
class HomeChevron extends StatelessWidget {
  const HomeChevron({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    return Icon(
      isLtr ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
      size: size,
      color: context.ds.brandText,
    );
  }
}

/// "8 stores" (null for none / unknown).
String? homeStoreCountLabel(BuildContext context, int? count) {
  if (count == null || count <= 0) return null;
  final l10n = AppLocalizations.of(context);
  if (count == 1) return l10n?.storeCountOne(count) ?? '1 store';
  return l10n?.storeCountOther(count) ?? '$count stores';
}

/// A market's picture, never cropped: the whole artwork over a blurred, zoomed copy of itself that fills
/// the leftover bands (admins upload square, portrait or wide photos). No picture → monogram tile.
class HomeMarketPicture extends StatelessWidget {
  const HomeMarketPicture({super.key, required this.path, required this.title});

  final String path;
  final String title;

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) {
      return DsNetImage(path: '', fallbackText: title, borderRadius: BorderRadius.zero);
    }
    return HomeBlurFillImage(
      path: path,
      memCacheWidth: 600,
      errorWidget: DsNetImage(path: '', fallbackText: title, borderRadius: BorderRadius.zero),
    );
  }
}

class _LoadingSection extends StatelessWidget {
  const _LoadingSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: kHomeSectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const HomeSectionHeaderSkeleton(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kHomeGutter),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final count = context.isTablet
                    ? DsLayout.columns(context, phone: 2, tablet: 3, wide: 6, width: constraints.maxWidth)
                    : 2;
                final tile = (constraints.maxWidth - DsSpace.md * (count - 1)) / count;
                return Row(
                  children: [
                    for (var i = 0; i < count; i++) ...[
                      if (i > 0) const SizedBox(width: DsSpace.md),
                      DsSkeleton(width: tile, height: tile * 2 / 3 + 56, borderRadius: DsRadius.cardAll),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
