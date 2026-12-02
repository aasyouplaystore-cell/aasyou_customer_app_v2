import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../router/app_routes.dart';
import '../../../../utils/store_name_display.dart';
import '../../../near_by_stores/bloc/near_by_store/near_by_store_bloc.dart';
import '../../../near_by_stores/model/near_by_store_model.dart';
import '../../../near_by_stores/widgets/pickup_only_tag.dart';
import 'home_picks.dart';
import 'home_section_frame.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Home "Featured Stores" (customer redesign, Dec 2026): a horizontal rail of shop cards (picture, name in
/// capitals, rating, distance, open / closed, pickup-only tag) — the shops the admin marked "recommended"
/// first, then open shops (see [homeFeaturedStores]). Following stays on the shop page and the Stores tab.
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

/// The rail itself; draws nothing for an empty list.
class HomeFeaturedStoresRail extends StatelessWidget {
  const HomeFeaturedStoresRail({super.key, required this.stores});

  final List<StoreData> stores;

  static const double _cardWidth = 220;

  @override
  Widget build(BuildContext context) {
    if (stores.isEmpty) return const SizedBox.shrink();
    return HomeSection(
      title: AppLocalizations.of(context)?.homeFeaturedStores ?? 'Featured Stores',
      onViewAll: () => GoRouter.of(context).push(AppRoutes.nearbyStores),
      child: HomeRail(
        itemWidth: _cardWidth,
        children: [for (final store in stores) _FeaturedStoreCard(store: store)],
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
    final distance = store.distance ?? 0;
    final rating = double.tryParse(store.avgStoreRating ?? '') ?? 0;
    final banner = store.banner ?? '';
    return DsStoreCard(
      layout: DsStoreCardLayout.tile,
      image: Stack(
        fit: StackFit.expand,
        children: [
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
      name: store.name?.toStoreDisplayName() ?? (l10n?.shopUnknownStore ?? 'Unknown Store'),
      rating: rating > 0 ? rating : null,
      distance: distance > 0 ? '${distance.toStringAsFixed(1)} km' : null,
      isOpen: store.status?.isOpen,
      onTap: () => GoRouter.of(context).push(
        AppRoutes.nearbyStoreDetails,
        extra: {
          'store-slug': store.slug,
          'store-name': store.name,
        },
      ),
    );
  }
}
