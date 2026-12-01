import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';

import '../../config/image_aspects.dart';
import '../../router/app_routes.dart';
import '../../screens/near_by_stores/model/near_by_store_model.dart';
import '../../screens/store_follow/bloc/store_follow_bloc.dart';
import '../store_name_display.dart';
import 'cache_manager.dart';
import 'store_follow_heart.dart';

/// Canonical store-banner shape, shared by the card and by whatever grid
/// sizes the card, so the two can never drift apart and reintroduce the
/// blank strip under every tile.
const double kStoreBannerAspect = ImageAspects.storeBanner;

/// Name typography, kept in one place because the card renders it and the
/// grid measures it — two copies of "14" would drift.
const double _kNameFontSize = 14;
const double _kNameLineHeight = 1.2;
const int kPopularShopMaxNameLines = 2;

/// Horizontal padding around the card body, needed by the line measurement.
const double _kBodyPadding = 10;

/// Height of everything below the media in [PopularShopCard], for a given
/// text scale and a given number of RESERVED name lines. A grid that hands
/// the card a taller cell than this leaves a blank strip at the bottom of
/// every tile; a shorter one overflows.
///
/// Mirrors the body's own constants: 10 padding, the name block, 6 gap, the
/// 28px follow-heart hit target, 10 padding.
double popularShopCardBodyHeight(BuildContext context, {int nameLines = kPopularShopMaxNameLines}) {
  final nameLine = MediaQuery.textScalerOf(context).scale(_kNameFontSize) * _kNameLineHeight;
  return _kBodyPadding + (nameLine * nameLines) + 6 + 28 + _kBodyPadding;
}

/// How many name lines a row of tiles actually needs (1 or 2).
///
/// Every tile in a grid must reserve the SAME number of lines or they end up
/// different heights against one fixed cell — but reserving 2 unconditionally
/// leaves a dead line under every short name, which is most of them. So we
/// measure the real names at the real tile width and reserve only what the
/// longest one needs.
int popularShopNameLines(
  BuildContext context, {
  required Iterable<String?> names,
  required double tileWidth,
}) {
  final available = tileWidth - (_kBodyPadding * 2);
  if (available <= 0) return kPopularShopMaxNameLines;

  final scaler = MediaQuery.textScalerOf(context);
  for (final name in names) {
    final painter = TextPainter(
      text: TextSpan(
        // Measure exactly what the card renders: capitals run wider.
        text: (name == null || name.isEmpty)
            ? (AppLocalizations.of(context)?.cmnUnknownStore ?? 'Unknown Store')
            : name.toStoreDisplayName(),
        style: const TextStyle(
          fontSize: _kNameFontSize,
          fontWeight: FontWeight.w600,
          height: _kNameLineHeight,
        ),
      ),
      maxLines: kPopularShopMaxNameLines,
      textScaler: scaler,
      textDirection: Directionality.of(context),
    )..layout(maxWidth: available);

    if (painter.computeLineMetrics().length > 1) {
      return kPopularShopMaxNameLines;
    }
  }
  return 1;
}

/// Compact vertical "popular shop" card.
///
/// Phase B (B3) primitive + Shop-Follow:
///  - Top media: the canonical 2:1 store-banner frame, ClipRRect-rounded on
///    its top corners only, [CachedNetworkImage] from `store.banner` and
///    falling back to `store.logo`.
///  - Body: padded Column with the store name over a row of the star rating
///    and a follow/heart button.
///  - Surface uses `theme.colorScheme.surface` (theme-aware light/dark) with
///    rounded 12 corners and a subtle elevation.
///  - InkWell tap routes to the store detail page using the same
///    `nearbyStoreDetails` route + `{store-slug, store-name}` extras pattern
///    used by [HomeBrowseStoresSection].
///
/// The card sizes itself to its content, so whatever lays it out must give it
/// a cell exactly [popularShopCardBodyHeight] tall on top of the media — see
/// `popularShopTileExtent` in the Popular Shops section.
///
/// The heart icon is wired to [StoreFollowController]:
///  * On build we seed the controller with the latest server values from
///    [StoreData] (`isFollowed` / `followersCount`) so the controller and
///    every other card render in sync.
///  * Tapping the heart fires an optimistic toggle + POST/DELETE call.
///  * If the user is unauthenticated we route them to the login screen
///    rather than calling the API (which would 401 + toast).
class PopularShopCard extends StatelessWidget {
  /// Store payload backing the card.
  final StoreData store;

  /// Optional tap override. When null, taps push the store detail route using
  /// the standard pattern, so this widget can be dropped into any strip
  /// without the caller wiring routing.
  final VoidCallback? onTap;

  /// Optional override for the heart icon press. When null the card runs
  /// the standard Shop-Follow toggle (auth check + optimistic toggle).
  final VoidCallback? onWishlistTap;

  /// Name lines to RESERVE. The grid decides this once for the whole row
  /// (see [popularShopNameLines]) and passes the same value to every card,
  /// so all tiles are exactly as tall as the cell they sit in.
  final int nameLines;

  const PopularShopCard({
    super.key,
    required this.store,
    this.onTap,
    this.onWishlistTap,
    this.nameLines = kPopularShopMaxNameLines,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double rating =
        double.tryParse(store.avgStoreRating ?? '0.0') ?? 0.0;
    final bool hasBanner = store.banner?.isNotEmpty ?? false;
    final bool usingLogo = !hasBanner && (store.logo?.isNotEmpty ?? false);
    final String? imageUrl = hasBanner
        ? store.banner
        : (usingLogo ? store.logo : null);

    // Seed the controller from the server snapshot so every card stays in
    // sync. seedFromStore() is a no-op while an in-flight toggle is pending
    // for the store, so we don't stomp on the user's most recent tap.
    final controller = StoreFollowController.instance;
    final storeId = store.id;
    if (storeId != null) {
      controller.seedFromStore(
        storeId: storeId,
        isFollowed: store.isFollowed,
        followersCount: store.followersCount,
      );
    }

    return Material(
      color: theme.colorScheme.surface,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap ?? () => _openDetail(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ------------------- Top media (2:1) -------------------
            // 2:1 is the canonical store_banner shape: it is what the seller
            // form recommends ("1200 x 600"), what the crop tool hands back,
            // and what config/image-ratios.php calls the expected ratio. The
            // card used to frame it 16:12 and BoxFit.contain it, so a
            // correctly-uploaded 2:1 banner rendered with thick white bars
            // above and below — the seller did everything right and the card
            // still looked broken.
            AspectRatio(
              aspectRatio: kStoreBannerAspect,
              child: ClipRRect(
                // Top corners only. Rounding the bottom too (as a plain
                // circular(12) does) punched white notches where the image
                // meets the card body.
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Container(
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          width: double.infinity,
                          height: double.infinity,
                          // A banner FILLS the frame (centre-crop) so every
                          // card is the same shape no matter what the seller
                          // uploaded. A logo used as the fallback is square
                          // artwork — cropping it to 2:1 would cut its top
                          // and bottom off, so that one is contained instead.
                          fit: usingLogo ? BoxFit.contain : BoxFit.cover,
                          memCacheWidth: 700,
                          cacheManager: customCacheManager,
                          placeholder: (context, _) => _MediaPlaceholder(
                            color: theme.colorScheme.surfaceContainerHighest,
                          ),
                          errorWidget: (context, _, __) => _MediaPlaceholder(
                            color: theme.colorScheme.surfaceContainerHighest,
                          ),
                        )
                      : _MediaPlaceholder(
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                ),
              ),
            ),

            // ------------------- Body -------------------
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // The line count is RESERVED, not just permitted: a grid of
                  // one-line and two-line names would otherwise produce tiles
                  // of two different heights against one fixed cell. The grid
                  // measures the row and tells every card the same number.
                  SizedBox(
                    height: MediaQuery.textScalerOf(context)
                            .scale(_kNameFontSize) *
                        _kNameLineHeight *
                        nameLines,
                    width: double.infinity,
                    child: Text(
                      store.name?.toStoreDisplayName() ??
                          AppLocalizations.of(context)?.cmnUnknownStore ??
                          'Unknown Store',
                      maxLines: nameLines,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: _kNameFontSize,
                        fontWeight: FontWeight.w600,
                        height: _kNameLineHeight,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 14,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        rating.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.80),
                        ),
                      ),
                      const Spacer(),
                      // Shop-Follow heart. ListenableBuilder scoped to this
                      // single store so unrelated card rebuilds are avoided.
                      if (storeId != null)
                        StoreFollowHeart(
                          storeId: storeId,
                          fallbackIsFollowed: store.isFollowed ?? false,
                          fallbackFollowersCount: store.followersCount ?? 0,
                          onTapOverride: onWishlistTap,
                        )
                      else
                        // Defensive: if no id we render the legacy UI-only
                        // heart so layout stays consistent.
                        SizedBox(
                          height: 28,
                          width: 28,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            iconSize: 18,
                            visualDensity: VisualDensity.compact,
                            tooltip:
                                AppLocalizations.of(context)?.cmnFollow ?? 'Follow',
                            onPressed: onWishlistTap ?? () {},
                            icon: Icon(
                              Icons.favorite_border,
                              size: 18,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.75),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Default route-push when [onTap] isn't supplied. Mirrors the existing
  /// `_openDetail` pattern in `home_browse_stores_section.dart` so the card
  /// works as a drop-in primitive without caller wiring.
  void _openDetail(BuildContext context) {
    final slug = store.slug;
    if (slug == null || slug.isEmpty) return;
    GoRouter.of(context).push(
      AppRoutes.nearbyStoreDetails,
      extra: {
        'store-slug': slug,
        'store-name': store.name,
      },
    );
  }
}

/// Subtle neutral placeholder shown while the network image is loading or
/// when the store has no banner/logo at all. Uses a theme-aware container
/// surface tint so it sits naturally on top of the card.
class _MediaPlaceholder extends StatelessWidget {
  final Color color;

  const _MediaPlaceholder({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      alignment: Alignment.center,
      child: Icon(
        Icons.storefront_outlined,
        size: 28,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
      ),
    );
  }
}
