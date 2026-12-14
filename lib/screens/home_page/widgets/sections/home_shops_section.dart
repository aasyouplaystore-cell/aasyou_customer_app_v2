import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/helper.dart';
import '../../../../config/image_aspects.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../router/app_routes.dart';
import '../../../../utils/store_name_display.dart';
import '../../../../utils/widgets/store_follow_heart.dart';
import '../../../near_by_stores/bloc/near_by_store/near_by_store_bloc.dart';
import '../../../near_by_stores/model/near_by_store_model.dart';
import '../../../store_follow/bloc/store_follow_bloc.dart';
import 'home_header_section.dart';
import 'home_picks.dart';
import 'home_section_frame.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Home "Followed Shops" (owner's home design, 15 Dec 2026): a 2-column grid of shop cards - banner, name,
/// distance, Open / Closed chip and the follow heart - for the shops the customer follows ("View all" opens
/// every followed shop), topped up with nearby open shops to [kHomeShopsMax] cards (client, 15 Dec: 4 cards
/// were too few). Someone who follows no shop sees the nearby shops in the same cards under
/// "Nearby Shops" ("View all" opens the Stores tab), so the section is never a dead end.
///
/// Data: the nearby shops the home page already loads ([NearByStoreBloc], `GET delivery-zone/stores`,
/// followed first then nearest), filtered by the live follow state ([StoreFollowController]) - no extra
/// call. Multi-vendor only; hidden while loading, on failure and when there are no shops.
class HomeShopsSection extends StatelessWidget {
  const HomeShopsSection({super.key});

  @override
  Widget build(BuildContext context) {
    if (AppHelpers.systemVendorTypeIsSingle) return const SizedBox.shrink();
    // Any follow / unfollow (here or on another screen) re-picks the cards.
    return ListenableBuilder(
      listenable: StoreFollowController.instance,
      builder: (context, _) {
        return BlocBuilder<NearByStoreBloc, NearByStoreState>(
          builder: (context, state) {
            if (state is! NearByStoreLoaded) return const SizedBox.shrink();
            final controller = StoreFollowController.instance;
            final pick = homeShopsPick(
              state.stores.stores,
              isFollowed: (s) {
                final id = s.id;
                if (id == null) return false;
                return controller.stateOf(id)?.isFollowed ?? (s.isFollowed ?? false);
              },
            );
            if (pick.stores.isEmpty) return const SizedBox.shrink();
            return HomeShopsGrid(stores: pick.stores, followed: pick.followed);
          },
        );
      },
    );
  }
}

/// The section for a picked list: heading (heart + "Followed Shops", or "Nearby Shops") and the grid.
class HomeShopsGrid extends StatelessWidget {
  const HomeShopsGrid({super.key, required this.stores, required this.followed});

  final List<StoreData> stores;

  /// True: the customer's followed shops. False: nearby shops (they follow none).
  final bool followed;

  @override
  Widget build(BuildContext context) {
    if (stores.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsets.only(top: DsSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HomePillSectionHeader(
            leading: ExcludeSemantics(
              child:
                  Icon(followed ? Icons.favorite_rounded : Icons.storefront_rounded, color: ds.brandAccent, size: 26),
            ),
            title: followed ? (l10n?.shopFollowedShops ?? 'Followed Shops') : (l10n?.homeNearbyShops ?? 'Nearby Shops'),
            subtitle: followed
                ? (l10n?.homeFollowedShopsSubtitle ?? 'Your saved & followed shops')
                : (l10n?.homeNearbyShopsSubtitle ?? 'Shops near your location'),
            onViewAll: () => GoRouter.of(context).push(followed ? AppRoutes.followedShops : AppRoutes.nearbyStores),
          ),
          HomeTwoColumnGrid(
            children: [for (final s in stores) HomeShopCard(store: s)],
          ),
        ],
      ),
    );
  }
}

/// One shop: the 2:1 banner (every shop banner is uploaded 2:1, any other frame cuts its name off), the name
/// in capitals on up to two lines, distance with a pin, a green "Open" / red "Closed" chip and the follow
/// heart. On a narrow card (360dp phone) the chip moves under the distance rather than being cut ("Cl...").
class HomeShopCard extends StatelessWidget {
  const HomeShopCard({super.key, required this.store});

  final StoreData store;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final distance = store.distance ?? 0;
    final distanceText = distance > 0 ? '${distance.toStringAsFixed(1)} km' : null;
    final isOpen = store.status?.isOpen;
    final banner = store.banner ?? '';
    final name = store.name?.toStoreDisplayName() ?? (l10n?.shopUnknownStore ?? 'Unknown Store');
    final storeId = store.id;
    if (storeId != null) {
      // Keep every heart in step with the server's snapshot (no-op while a tap is in flight).
      StoreFollowController.instance.seedFromStore(
        storeId: storeId,
        isFollowed: store.isFollowed,
        followersCount: store.followersCount,
      );
    }
    void open() => GoRouter.of(context).push(
          AppRoutes.nearbyStoreDetails,
          extra: {'store-slug': store.slug, 'store-name': store.name},
        );

    return Container(
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: ds.isDark ? null : const [BoxShadow(color: Color(0x12312E81), blurRadius: 12, offset: Offset(0, 4))],
        border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: open,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                label: [
                  name,
                  if (distanceText != null) distanceText,
                  if (isOpen != null) isOpen ? (l10n?.dsOpenNow ?? 'Open') : (l10n?.storeClosed ?? 'Closed'),
                ].join(', '),
                onTap: open,
                excludeSemantics: true,
                child: AspectRatio(
                  aspectRatio: ImageAspects.storeBanner,
                  child: DsNetImage(
                    path: banner.isNotEmpty ? banner : store.logo,
                    fallbackText: store.name ?? '',
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.zero,
                    memCacheWidth: 600,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(DsSpace.md, DsSpace.sm + 2, DsSpace.xs, DsSpace.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: ExcludeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: ds.textStrong,
                                height: 1.25,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            // A Wrap, not a Row: when distance + chip do not fit side by side the chip takes
                            // its own line, whole. (No LayoutBuilder here: the phone grid sizes rows with
                            // IntrinsicHeight.)
                            Wrap(
                              spacing: DsSpace.xs + 2,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (distanceText != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.location_on_outlined, size: 14, color: ds.textMuted),
                                      const SizedBox(width: 2),
                                      Flexible(
                                        child: Text(
                                          distanceText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: DsText.caption(ds).copyWith(fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    ],
                                  ),
                                if (isOpen != null)
                                  // Only on a card narrower than the chip itself (huge text size) is it
                                  // scaled down - never cut.
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: HomeOpenChip(open: isOpen),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (storeId != null)
                      StoreFollowHeart(
                        storeId: storeId,
                        fallbackIsFollowed: store.isFollowed ?? false,
                        fallbackFollowersCount: store.followersCount ?? 0,
                        iconSize: 24,
                        hitSize: 40,
                        inactiveColor: ds.textMuted,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Green "Open" / red "Closed" chip, always whole (never "Cl...").
class HomeOpenChip extends StatelessWidget {
  const HomeOpenChip({super.key, required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final fg = open ? ds.success : ds.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: open ? ds.successSoft : ds.errorSoft,
        borderRadius: DsRadius.pillAll,
      ),
      child: Text(
        open ? (l10n?.dsOpenNow ?? 'Open') : (l10n?.storeClosed ?? 'Closed'),
        maxLines: 1,
        softWrap: false,
        style: DsText.pill(fg).copyWith(fontSize: 11.5),
      ),
    );
  }
}
