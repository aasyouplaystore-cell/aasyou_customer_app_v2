import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/helper.dart';
import '../../../../config/image_aspects.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../router/app_routes.dart';
import '../../../../utils/store_name_display.dart';
import '../../../near_by_stores/bloc/near_by_store/near_by_store_bloc.dart';
import '../../../near_by_stores/model/near_by_store_model.dart';
import '../../../near_by_stores/widgets/pickup_only_tag.dart';
import 'home_picks.dart';
import 'home_section_frame.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Home "Featured Stores" (customer redesign, Dec 2026): a 2-column grid of shop cards - picture on top,
/// name in capitals, distance, open / closed pill and a small rating badge, pickup-only tag on the picture
/// (owner's home reference, 2 Dec 2026) - the shops the admin marked "recommended" first, then open shops
/// (see [homeFeaturedStores]). Four at most; "View all" opens the Stores tab. Following stays on the shop
/// page and the Stores tab.
///
/// Data: the nearby shops the home page already loads ([NearByStoreBloc], `GET delivery-zone/stores`,
/// followed first then nearest). Multi-vendor only; hidden while loading, on failure and when empty.
class HomeFeaturedStoresSection extends StatelessWidget {
  const HomeFeaturedStoresSection({super.key});

  @override
  Widget build(BuildContext context) {
    if (AppHelpers.systemVendorTypeIsSingle) return const SizedBox.shrink();
    return BlocBuilder<NearByStoreBloc, NearByStoreState>(
      builder: (context, state) {
        if (state is! NearByStoreLoaded) return const SizedBox.shrink();
        return HomeFeaturedStoresRail(stores: homeFeaturedStores(state.stores.stores));
      },
    );
  }
}

/// The section itself; draws nothing for an empty list.
class HomeFeaturedStoresRail extends StatelessWidget {
  const HomeFeaturedStoresRail({super.key, required this.stores});

  final List<StoreData> stores;

  /// Two rows of two; "View all" opens the Stores tab.
  static const int maxShown = 4;

  @override
  Widget build(BuildContext context) {
    if (stores.isEmpty) return const SizedBox.shrink();
    return HomeSection(
      title: AppLocalizations.of(context)?.homeFeaturedStores ?? 'Featured Stores',
      onViewAll: () => GoRouter.of(context).push(AppRoutes.nearbyStores),
      child: HomeTwoColumnGrid(
        // Tablets: two rows of 3 / 4.
        children: [
          for (final store in stores.take(context.isTablet ? HomeTwoColumnGrid.columnsFor(context) * 2 : maxShown))
            _FeaturedStoreCard(store: store),
        ],
      ),
    );
  }
}

class _FeaturedStoreCard extends StatelessWidget {
  const _FeaturedStoreCard({required this.store});

  final StoreData store;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final distance = store.distance ?? 0;
    final distanceText = distance > 0 ? '${distance.toStringAsFixed(1)} km' : null;
    final rating = double.tryParse(store.avgStoreRating ?? '') ?? 0;
    final isOpen = store.status?.isOpen;
    final banner = store.banner ?? '';
    final name = store.name?.toStoreDisplayName() ?? (l10n?.shopUnknownStore ?? 'Unknown Store');
    void open() => GoRouter.of(context).push(
          AppRoutes.nearbyStoreDetails,
          extra: {
            'store-slug': store.slug,
            'store-name': store.name,
          },
        );

    return Semantics(
      container: true,
      button: true,
      label: [
        name,
        if (rating > 0) l10n?.dsRatingA11y(rating.toStringAsFixed(1)) ?? rating.toStringAsFixed(1),
        if (distanceText != null) distanceText,
        if (isOpen != null) isOpen ? (l10n?.dsOpenNow ?? 'Open') : (l10n?.storeClosed ?? 'Closed'),
      ].join(', '),
      onTap: open,
      excludeSemantics: true,
      child: DsCard(
        padding: EdgeInsets.zero,
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: ImageAspects.storeBanner, // every shop banner is uploaded 2:1; any other frame cuts the name off
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // #216 (client, 9 Dec 2026: "close hone par dark ho jata hai"): a closed shop keeps its
                  // banner in full colour; the red Closed pill below says it is closed.
                  DsNetImage(
                    path: banner.isNotEmpty ? banner : store.logo,
                    fallbackText: store.name ?? '',
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.zero,
                    memCacheWidth: 600,
                  ),
                  if (store.isPickupOnly)
                    const PositionedDirectional(start: DsSpace.sm, bottom: DsSpace.sm, child: PickupOnlyTag()),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(DsSpace.md, DsSpace.sm + 2, DsSpace.md, DsSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: ds.textStrong,
                      height: 1.25,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: DsSpace.sm - 2),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            if (distanceText != null) ...[
                              Icon(Icons.location_on_outlined, size: 13, color: ds.textMuted),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  distanceText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DsText.caption(ds).copyWith(fontWeight: FontWeight.w500),
                                ),
                              ),
                              const SizedBox(width: DsSpace.xs + 2),
                            ],
                            // Shrinks (ellipsis) on a narrow phone instead of overflowing the card.
                            if (isOpen != null) Flexible(child: _OpenPill(open: isOpen)),
                          ],
                        ),
                      ),
                      if (rating > 0) ...[
                        const SizedBox(width: DsSpace.xs),
                        DsRating(rating: rating, pill: true),
                      ],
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
}

/// Green "Open" / red "Closed" pill (as on the shop cards of the ds kit).
class _OpenPill extends StatelessWidget {
  const _OpenPill({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final fg = open ? ds.success : ds.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: open ? ds.successSoft : ds.errorSoft, borderRadius: BorderRadius.circular(6)),
      child: Text(
        open ? (l10n?.dsOpenNow ?? 'Open') : (l10n?.storeClosed ?? 'Closed'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: DsText.pill(fg).copyWith(fontSize: 11),
      ),
    );
  }
}
