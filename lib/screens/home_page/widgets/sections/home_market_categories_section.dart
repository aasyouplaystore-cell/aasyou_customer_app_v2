import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
          final columns = width >= 560 ? 4 : 2;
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

/// One market (category or local market) as a white card: picture on a soft tint, name (2 lines) and the
/// number of shops. [wide] = the full-width tile (prefers the market's wide banner art). One button.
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
                AspectRatio(
                  aspectRatio: pictureAspect ?? (wide ? 2.4 : 3 / 2),
                  child: HomeMarketPicture(path: picture, title: title),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(DsSpace.md, DsSpace.sm + 2, DsSpace.md, DsSpace.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: wide ? 1 : 2,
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
              ],
            ),
          ),
        ),
      ),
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
                final tile = (constraints.maxWidth - DsSpace.md) / 2;
                return Row(
                  children: [
                    DsSkeleton(width: tile, height: tile * 2 / 3 + 56, borderRadius: DsRadius.cardAll),
                    const SizedBox(width: DsSpace.md),
                    DsSkeleton(width: tile, height: tile * 2 / 3 + 56, borderRadius: DsRadius.cardAll),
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
