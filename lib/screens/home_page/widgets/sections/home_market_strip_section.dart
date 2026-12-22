import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../router/app_routes.dart';
import '../../bloc/market_category/market_category_bloc.dart';
import '../../bloc/market_category/market_category_state.dart';
import '../../model/market_category_model.dart';
import '../../../../utils/widgets/cache_manager.dart';
import 'home_header_section.dart';
import 'home_market_categories_section.dart';
import 'home_picks.dart';
import 'home_section_frame.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Home "Market Categories" (owner's mockup, 23 Dec 2026): a horizontal strip of pastel cards, about two
/// across a phone - the bold two-line name and a thin → on the left, the market's cut-out picture on the
/// right, sitting on the card colour - with "Browse markets near you" and a "View all →" pill to the full
/// Markets list.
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
                  final cardWidth = homeMarketCardWidth(width);
                  final cardHeight = homeMarketCardHeight(cardWidth);
                  return HomeRail(
                    itemWidth: cardWidth,
                    gap: _gap,
                    children: [
                      for (var i = 0; i < roots.length; i++)
                        SizedBox(
                          height: cardHeight,
                          child: HomeMarketStripCard(
                            market: roots[i],
                            index: i,
                            onTap: () => openHomeMarket(context, roots[i]),
                          ),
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

const double _gap = 12;

/// Card width for a strip [width] dp wide: two cards across a phone with a sliver of the third peeking in
/// (so the strip reads as scrollable), never narrower than 128dp (320dp phones) nor wider than 220dp
/// (tablets show more cards).
double homeMarketCardWidth(double width) {
  final two = (width - 2 * kHomeGutter - _gap) / 2.15;
  return two.clamp(128.0, 220.0).toDouble();
}

/// Card height for a card [cardWidth] dp wide: a little less than square, 140-180dp.
double homeMarketCardHeight(double cardWidth) => (cardWidth * 0.92).clamp(140.0, 180.0).toDouble();

/// Fallback card colours, by card position, when the admin set no solid colour (owner's mockup: peach,
/// mint, light blue, lavender, light yellow, light pink).
const List<Color> kHomeMarketCardPalette = [
  Color(0xFFFDE6D8), // peach
  Color(0xFFE3F5E1), // mint
  Color(0xFFE1EEFB), // light blue
  Color(0xFFECE6FB), // lavender
  Color(0xFFFFF4D1), // light yellow
  Color(0xFFFDE4EC), // light pink
];

/// Name colour when the admin set none.
const Color kHomeMarketCardInk = Color(0xFF1F1F1F);

/// Parses `#RGB`, `#RRGGBB` or `#AARRGGBB` (the `#` optional); null for anything else.
Color? homeParseHexColor(String? hex) {
  final raw = (hex ?? '').trim().replaceFirst('#', '');
  if (!RegExp(r'^([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$').hasMatch(raw)) return null;
  final full = raw.length == 3 ? raw.split('').map((c) => '$c$c').join() : raw;
  return Color(int.parse(full.length == 6 ? 'FF$full' : full, radix: 16));
}

/// A market card's colour and name colour: the admin's `background_color` when the market's background type
/// is a solid colour (the admin form also sends its hidden colour picker's `#000000` for other types, so the
/// type decides), else the palette by [index]; the admin's `font_color` else near-black. A name colour that
/// would be unreadable on the card (contrast under 3:1, e.g. a white font kept from an old dark design) gives
/// way to near-black or white, whichever reads better.
({Color background, Color ink}) homeMarketCardColors(MarketCategoryData market, int index) {
  final type = (market.backgroundType ?? '').trim().toLowerCase();
  final adminBackground = type == 'color' ? homeParseHexColor(market.backgroundColor) : null;
  final background =
      (adminBackground ?? kHomeMarketCardPalette[index.abs() % kHomeMarketCardPalette.length]).withAlpha(0xFF);
  final wanted = homeParseHexColor(market.fontColor)?.withAlpha(0xFF) ?? kHomeMarketCardInk;
  if (_contrast(wanted, background) >= 3) return (background: background, ink: wanted);
  final dark = _contrast(kHomeMarketCardInk, background), light = _contrast(Colors.white, background);
  return (background: background, ink: dark >= light ? kHomeMarketCardInk : Colors.white);
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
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

/// One market in the strip (owner's mockup, 23 Dec 2026): a rounded card in the market's colour (admin's
/// solid colour, else a pastel by position) with the bold two-line name and a thin → at the top start, and
/// the market's square picture - a transparent cut-out - anchored to the bottom end corner, about 58% of the
/// card wide, with no box behind it. No picture → a faint icon for the market in that corner.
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
    final colors = homeMarketCardColors(market, index);
    final title = market.title ?? '';
    final picture = (market.image ?? '').trim();
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      container: true,
      button: true,
      label: title,
      onTap: onTap,
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: DsRadius.cardAll,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: LayoutBuilder(builder: (context, constraints) {
              final w = constraints.maxWidth.isFinite ? constraints.maxWidth : 160.0;
              final h = constraints.maxHeight.isFinite ? constraints.maxHeight : homeMarketCardHeight(w);
              final fallback = _MarketCardIcon(title: title, color: colors.ink, size: h * 0.42);
              return Stack(
                children: [
                  PositionedDirectional(
                    end: 0,
                    bottom: 0,
                    width: w * 0.58,
                    height: h * 0.68,
                    child: picture.isEmpty || isServerPlaceholderImage(picture)
                        ? fallback
                        : _MarketCutout(
                            path: picture,
                            alignment: isRtl ? Alignment.bottomLeft : Alignment.bottomRight,
                            fallback: fallback),
                  ),
                  PositionedDirectional(
                    start: DsSpace.md + 2,
                    top: DsSpace.md + 2,
                    width: w * 0.64,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: w < 150 ? 15 : 16.5,
                            fontWeight: FontWeight.w800,
                            color: colors.ink,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: DsSpace.xs + 2),
                        Icon(isRtl ? TablerIcons.arrow_left : TablerIcons.arrow_right, size: 20, color: colors.ink),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// The market's picture shown whole, anchored to [alignment] inside its corner box.
class _MarketCutout extends StatelessWidget {
  const _MarketCutout({required this.path, required this.alignment, required this.fallback});

  final String path;
  final Alignment alignment;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    // Like CustomImageContainer: anything that is not a URL is a bundled asset.
    if (!(path.startsWith('http://') || path.startsWith('https://'))) {
      return Image.asset(
        path,
        fit: BoxFit.contain,
        alignment: alignment,
        cacheWidth: 400,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }
    return CachedNetworkImage(
      imageUrl: path,
      cacheManager: customCacheManager,
      fit: BoxFit.contain,
      alignment: alignment,
      memCacheWidth: 400,
      filterQuality: FilterQuality.medium,
      fadeInDuration: const Duration(milliseconds: 120),
      fadeOutDuration: Duration.zero,
      placeholder: (context, url) => const SizedBox.shrink(),
      errorWidget: (context, url, error) => fallback,
    );
  }
}

/// Decorative stand-in for a market with no picture: its icon, faint, in the picture's corner.
class _MarketCardIcon extends StatelessWidget {
  const _MarketCardIcon({required this.title, required this.color, required this.size});

  final String title;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.bottomEnd,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: DsSpace.md, bottom: DsSpace.md),
        child: Icon(homeMarketIcon(title), size: size, color: color.withValues(alpha: 0.22)),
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
                    DsSkeleton(width: w, height: homeMarketCardHeight(w), borderRadius: DsRadius.cardAll),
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
