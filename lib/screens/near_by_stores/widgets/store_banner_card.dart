import 'package:aasyou/config/image_aspects.dart';
import 'package:flutter/material.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:aasyou/screens/near_by_stores/widgets/pickup_only_tag.dart';
import 'package:aasyou/screens/store_follow/bloc/store_follow_bloc.dart';
import 'package:aasyou/utils/store_name_display.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/utils/widgets/store_follow_heart.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';

/// The big store card of the Stores tab (client 2026-12-03, "Nearby Stores" look): a 16:9 cover photo with
/// the follow heart top-right, the round logo overlapping the photo's bottom-left, the rating pill beside it,
/// then the CAPS name (2 lines), the location line and a row with distance, Open / Closed and the
/// pickup-only tag. A store without a banner gets a soft brand-tint cover with its initial.
class StoreBannerCard extends StatelessWidget {
  const StoreBannerCard({
    super.key,
    required this.store,
    this.onTap,
    this.isRecommended = false,
  });

  final StoreData store;
  final VoidCallback? onTap;
  final bool isRecommended;

  /// Round logo: 64dp picture inside a 3dp white ring.
  static const double _logoSize = 64;
  static const double _ringWidth = 3;
  static const double _logoOverlap = 34;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);

    // Seed the Shop-Follow controller from the server snapshot so this card and every other card showing
    // the same store flip together the moment any one of them is tapped.
    final int? storeId = store.id;
    if (storeId != null) {
      StoreFollowController.instance.seedFromStore(
        storeId: storeId,
        isFollowed: store.isFollowed,
        followersCount: store.followersCount,
      );
    }

    final String name = store.name?.toStoreDisplayName() ?? (l10n?.shopUnknownStore ?? 'Unknown Store');
    final String address = store.address ?? (l10n?.shopNoAddress ?? 'No address');
    final double distance = store.distance ?? 0.0;
    final double rating = double.tryParse(store.avgStoreRating ?? '') ?? 0.0;
    final int reviews = store.totalStoreFeedback ?? 0;
    final bool showRating = reviews > 0 && rating > 0;
    final bool? isOpen = store.status?.isOpen;

    final semanticsLabel = [
      name,
      address,
      if (showRating) context.l10n.dsRatingA11y(rating.toStringAsFixed(1)),
      if (distance > 0) '${distance.toStringAsFixed(1)} km',
      if (isOpen != null) isOpen ? context.l10n.dsOpenNow : context.l10n.storeClosed,
      if (isRecommended) l10n?.recommended ?? 'Recommended',
      if (store.isPickupOnly) l10n?.selfPickupOnlyTag ?? 'Self pickup only',
    ].join(', ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.sm),
      child: Container(
        decoration: BoxDecoration(
          color: ds.surface,
          borderRadius: DsRadius.cardAll,
          boxShadow: DsShadow.card(ds),
          border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // The card reads as one button; the heart keeps its own semantics on top.
            Semantics(
              container: true,
              button: onTap != null,
              label: semanticsLabel,
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Cover(store: store, name: name, isRecommended: isRecommended),
                  _logoBand(context, showRating: showRating, rating: rating, reviews: reviews),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.sm, DsSpace.lg, DsSpace.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: ds.textStrong,
                            height: 1.25,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: DsSpace.xs),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 16, color: ds.textMuted),
                            const SizedBox(width: DsSpace.xs),
                            Expanded(
                              child: Text(
                                address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 13.5, color: ds.textMuted, height: 1.3),
                              ),
                            ),
                          ],
                        ),
                        if (distance > 0 || isOpen != null || store.isPickupOnly) ...[
                          const SizedBox(height: DsSpace.md),
                          Wrap(
                            spacing: DsSpace.sm,
                            runSpacing: DsSpace.sm,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (distance > 0) _DistancePill(text: '${distance.toStringAsFixed(1)} km'),
                              if (isOpen != null) _OpenPill(open: isOpen),
                              if (store.isPickupOnly) const PickupOnlyTag(),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Tap surface above the pictures so the splash is visible; the heart sits above it.
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap, excludeFromSemantics: true),
              ),
            ),
            if (storeId != null)
              Positioned(
                top: DsSpace.xs,
                right: DsSpace.xs,
                child: Semantics(
                  container: true,
                  child: SizedBox(
                    width: DsSize.tapTarget,
                    height: DsSize.tapTarget,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            shape: BoxShape.circle,
                            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 1))],
                          ),
                        ),
                        StoreFollowHeart(
                          storeId: storeId,
                          fallbackIsFollowed: store.isFollowed ?? false,
                          fallbackFollowersCount: store.followersCount ?? 0,
                          iconSize: 22,
                          hitSize: DsSize.tapTarget,
                          // Sits on a white disc in both themes.
                          inactiveColor: const Color(0xFF475569),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Band under the photo: the lower part of the logo (the top half overlaps the photo) and the rating pill.
  Widget _logoBand(BuildContext context, {required bool showRating, required double rating, required int reviews}) {
    final ds = context.ds;
    const diameter = _logoSize + _ringWidth * 2;
    return SizedBox(
      height: diameter - _logoOverlap + DsSpace.xs,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: DsSpace.lg,
            top: -_logoOverlap,
            child: Container(
              width: diameter,
              height: diameter,
              padding: const EdgeInsets.all(_ringWidth),
              decoration: BoxDecoration(
                color: ds.surface,
                shape: BoxShape.circle,
                boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 6, offset: Offset(0, 1))],
              ),
              child: ClipOval(
                child: DsNetImage(
                  path: store.logo,
                  fallbackText: store.name ?? '',
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.zero,
                  memCacheWidth: 200,
                ),
              ),
            ),
          ),
          if (showRating)
            Positioned(
              right: DsSpace.lg,
              top: DsSpace.sm,
              child: _RatingPill(rating: rating, reviews: reviews),
            ),
        ],
      ),
    );
  }
}

/// 16:9 cover: the banner, or a soft brand-tint block with the store's initial.
class _Cover extends StatelessWidget {
  const _Cover({required this.store, required this.name, required this.isRecommended});

  final StoreData store;
  final String name;
  final bool isRecommended;

  @override
  Widget build(BuildContext context) {
    final banner = store.banner?.trim() ?? '';
    final placeholder = _CoverPlaceholder(name: name);
    return AspectRatio(
      aspectRatio: ImageAspects.storeBanner, // every shop banner is uploaded 2:1; any other frame cuts the name off
      child: Stack(
        fit: StackFit.expand,
        children: [
          // #216 (client, 9 Dec 2026: "close hone par dark ho jata hai"): a closed shop keeps its banner in
          // full colour; the red Closed pill on the card says it is closed.
          banner.isEmpty
              ? placeholder
              : CustomImageContainer(
                  imagePath: banner,
                  fit: BoxFit.cover,
                  memCacheWidth: 900,
                  placeholder: placeholder,
                  errorWidget: placeholder,
                ),
          if (isRecommended)
            const Positioned(
              top: DsSpace.md,
              left: DsSpace.md,
              child: _RecommendedBadge(),
            ),
        ],
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : String.fromCharCode(trimmed.runes.first).toUpperCase();
    return ExcludeSemantics(
      child: Container(
        key: const Key('store-cover-placeholder'),
        color: ds.brandSoft,
        alignment: Alignment.center,
        child: Text(
          initial,
          style: TextStyle(fontSize: 56, fontWeight: FontWeight.w800, color: ds.onBrandSoft.withValues(alpha: 0.8)),
        ),
      ),
    );
  }
}

/// "Recommended" badge on the photo (solid white pill so it reads on any picture; AA text).
class _RecommendedBadge extends StatelessWidget {
  const _RecommendedBadge();

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)?.recommended ?? 'Recommended';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: DsRadius.pillAll,
        boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 6, offset: Offset(0, 1))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, size: 13, color: Color(0xFFC2410C)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFC2410C)),
          ),
        ],
      ),
    );
  }
}

/// "4.6 (87)" with an amber star, on a quiet fill.
class _RatingPill extends StatelessWidget {
  const _RatingPill({required this.rating, required this.reviews});

  final double rating;
  final int reviews;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      key: const Key('store-rating-pill'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: ds.surfaceMuted, borderRadius: DsRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 16, color: ds.isDark ? ds.warning : const Color(0xFFF59E0B)),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: ds.textStrong),
          ),
          const SizedBox(width: 3),
          Text('($reviews)', style: TextStyle(fontSize: 12.5, color: ds.text)),
        ],
      ),
    );
  }
}

class _DistancePill extends StatelessWidget {
  const _DistancePill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: ds.successSoft, borderRadius: DsRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.near_me_outlined, size: 13, color: ds.success),
          const SizedBox(width: 4),
          Text(text, style: DsText.pill(ds.success).copyWith(fontSize: 12.5)),
        ],
      ),
    );
  }
}

class _OpenPill extends StatelessWidget {
  const _OpenPill({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final fg = open ? ds.success : ds.error;
    final bg = open ? ds.successSoft : ds.errorSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: DsRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(
            open ? context.l10n.dsOpenNow : context.l10n.storeClosed,
            style: DsText.pill(fg).copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
