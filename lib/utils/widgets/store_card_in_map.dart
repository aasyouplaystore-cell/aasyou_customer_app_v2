import 'package:flutter/material.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../../screens/near_by_stores/model/near_by_store_model.dart';
import '../../screens/near_by_stores/widgets/pickup_only_tag.dart';
import '../../screens/store_follow/bloc/store_follow_bloc.dart';
import '../store_name_display.dart';
import 'store_follow_heart.dart';

/// The store popup over the map (tap a store marker): banner, name, rating, distance, open state, follow.
class StoreCardInMap extends StatelessWidget {
  final StoreData store;
  final VoidCallback? onTap;

  const StoreCardInMap({
    super.key,
    required this.store,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final double distance = store.distance ?? 0.0;
    final double rating = double.tryParse(store.avgStoreRating ?? '0.0') ?? 0.0;

    // Seed the Shop-Follow controller so the heart on this map-popup card
    // stays in sync with every other card showing the same store.
    final int? storeId = store.id;
    if (storeId != null) {
      StoreFollowController.instance.seedFromStore(
        storeId: storeId,
        isFollowed: store.isFollowed,
        followersCount: store.followersCount,
      );
    }

    final bool hasBanner = store.banner?.isNotEmpty == true;
    final card = DsStoreCard(
      layout: DsStoreCardLayout.tile,
      image: DsNetImage(
        path: hasBanner ? store.banner : store.logo,
        fallbackText: store.name ?? '',
        fit: hasBanner ? BoxFit.cover : BoxFit.contain,
        borderRadius: BorderRadius.zero,
        memCacheWidth: 800,
      ),
      name: store.name?.toStoreDisplayName() ??
          AppLocalizations.of(context)?.cmnUnknownStore ??
          'Unknown Store',
      subtitle: store.address ?? AppLocalizations.of(context)?.cmnNoAddress ?? 'No address',
      rating: rating,
      distance: distance > 0 ? '${distance.toStringAsFixed(1)} km' : null,
      isOpen: store.status?.isOpen,
      tags: [if (store.isPickupOnly) const PickupOnlyTag()],
      trailing: storeId == null
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(color: ds.surface.withValues(alpha: 0.92), shape: BoxShape.circle),
              child: StoreFollowHeart(
                storeId: storeId,
                fallbackIsFollowed: store.isFollowed ?? false,
                fallbackFollowersCount: store.followersCount ?? 0,
                iconSize: 20,
                hitSize: DsSize.tapTarget,
              ),
            ),
      onTap: onTap,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          card,
          if (store.sameLocation == false)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: DsSpace.sm),
              padding: const EdgeInsets.all(DsSpace.sm + 2),
              decoration: BoxDecoration(color: ds.errorSoft, borderRadius: DsRadius.tileAll),
              child: Text(
                AppLocalizations.of(context)!.noteThisStoreIsNOtAvailableInYourLocation,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: ds.error, fontWeight: FontWeight.w600, height: 1.3),
              ),
            ),
        ],
      ),
    );
  }
}
