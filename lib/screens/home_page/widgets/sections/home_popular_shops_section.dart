import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../router/app_routes.dart';
import '../../../../utils/widgets/popular_shop_card.dart';
import '../../../near_by_stores/bloc/near_by_store/near_by_store_bloc.dart';
import '../../../near_by_stores/model/near_by_store_model.dart';
import '../../../store_follow/bloc/store_follow_bloc.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Home tab section: "Followed Shops".
///
/// Owner decision 2026-09-08: the old "Popular Shops" strip (which was really
/// just every nearby store) is gone — this section lists ONLY the shops the
/// signed-in user follows. Reuses the same globally-registered
/// [NearByStoreBloc] for the store payloads and filters them by follow state,
/// so no new API call is added.
///
/// Follow state is read live from [StoreFollowController], so unfollowing a
/// shop (here or on any other screen) removes its card immediately, and
/// following one elsewhere adds it. The server snapshot on [StoreData] is the
/// fallback for stores the controller hasn't seen yet.
///
/// Visibility rules:
///   * Hidden entirely for single-vendor builds (no nearby-stores concept).
///   * Hidden entirely while loading, on failure, and when the user follows
///     nothing (guests always fall here — `is_followed` is per-user). Most
///     users follow zero or few shops, so a shimmer that usually collapses
///     to nothing would just make the home page jump.
class HomePopularShopsSection extends StatelessWidget {
  const HomePopularShopsSection({super.key});

  /// Number of columns in the shops grid. Mobile = 2 (per designer
  /// mockup), tablet = 3, large tablet = 4.
  int _crossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1200) return 4;
    if (width >= 800) return 3;
    return 2;
  }

  /// Max grid rows to keep the section compact - the "See All" link routes
  /// to the full store list when the user follows more than fit.
  int _maxVisible(BuildContext context) {
    final cols = _crossAxisCount(context);
    return cols * 2; // 2 rows
  }

  @override
  Widget build(BuildContext context) {
    if (AppHelpers.systemVendorTypeIsSingle) {
      return const SizedBox.shrink();
    }

    // Global subscription so any follow/unfollow toggle re-filters the grid.
    // Safe against seed-during-build: StoreFollowController defers
    // notifications raised inside the build phase to after the frame.
    return ListenableBuilder(
      listenable: StoreFollowController.instance,
      builder: (context, _) {
        return BlocBuilder<NearByStoreBloc, NearByStoreState>(
          builder: (context, state) {
            if (state is! NearByStoreLoaded) {
              // Loading / failed / initial -> nothing. See class doc.
              return const SizedBox.shrink();
            }

            final controller = StoreFollowController.instance;
            final followed = state.stores.stores.where((s) {
              final id = s.id;
              if (id == null) return false;
              // Live controller state wins (reflects taps this session);
              // the server snapshot covers stores not seen by it yet.
              return controller.stateOf(id)?.isFollowed ??
                  (s.isFollowed ?? false);
            }).toList();

            if (followed.isEmpty) {
              return const SizedBox.shrink();
            }
            return _LoadedSection(
              stores: followed,
              crossAxisCount: _crossAxisCount(context),
              maxVisible: _maxVisible(context),
            );
          },
        );
      },
    );
  }
}

class _LoadedSection extends StatelessWidget {
  final List<StoreData> stores;
  final int crossAxisCount;
  final int maxVisible;

  const _LoadedSection({
    required this.stores,
    required this.crossAxisCount,
    required this.maxVisible,
  });

  @override
  Widget build(BuildContext context) {
    final visible =
        stores.length > maxVisible ? stores.sublist(0, maxVisible) : stores;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final spacing = 12.w;
              final tileWidth =
                  (constraints.maxWidth - (spacing * (crossAxisCount - 1))) /
                      crossAxisCount;
              // One measurement for the whole grid: every tile reserves the
              // same name height, so they all fill their cell exactly.
              final nameLines = popularShopNameLines(
                context,
                names: visible.map((s) => s.name),
                tileWidth: tileWidth,
              );
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visible.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: 12.h,
                  // Measured, not guessed. The old `childAspectRatio: 0.68`
                  // was a fixed ratio the card's real content never matched,
                  // so every tile carried a blank strip under the rating row.
                  mainAxisExtent: popularShopTileExtent(
                    context,
                    tileWidth: tileWidth,
                    nameLines: nameLines,
                  ),
                ),
                itemBuilder: (context, index) {
                  return PopularShopCard(
                    store: visible[index],
                    nameLines: nameLines,
                  );
                },
              );
            },
          ),
        ),
        SizedBox(height: 8.h),
      ],
    );
  }
}

/// Exact height one shop tile needs: the 2:1 banner plus the card's
/// own body. Kept public because the tile extent is shared with the card.
double popularShopTileExtent(
  BuildContext context, {
  required double tileWidth,
  int nameLines = kPopularShopMaxNameLines,
}) {
  return (tileWidth / kStoreBannerAspect) +
      popularShopCardBodyHeight(context, nameLines: nameLines);
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 8,
        top: 10.h,
        bottom: 6.h,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              l10n?.shopFollowedShops ?? 'Followed Shops',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(8.r),
            onTap: () => GoRouter.of(context).push(AppRoutes.nearbyStores),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
              child: Text(
                AppLocalizations.of(context)!.dsViewAll,
                style: TextStyle(
                  color: context.ds.brandText,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
