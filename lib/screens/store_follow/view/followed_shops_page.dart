import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_banner_card.dart';
import 'package:aasyou/screens/home_page/widgets/tablet_rows.dart';
import 'package:aasyou/screens/store_follow/bloc/store_follow_bloc.dart';
import 'package:aasyou/screens/store_follow/repo/store_follow_repo.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Every shop the user follows (#240, client 10 Dec 2026: "Follow shop 4 se
/// jyada nhi aati"). Home keeps 2 rows; its "View all" opens this list, which
/// reads the followed-stores API (all follows, not only the nearby page).
class FollowedShopsPage extends StatefulWidget {
  const FollowedShopsPage({super.key, this.loader});

  /// Test seam; defaults to the followed-stores API (up to 100 shops).
  final Future<List<StoreData>> Function()? loader;

  /// The store rows inside a followed-stores response body.
  static List<StoreData> parse(Map<String, dynamic> body) {
    final data = body['data'];
    final list = data is Map ? data['data'] : data;
    if (list is! List) return const [];
    return [
      for (final e in list)
        if (e is Map<String, dynamic>) StoreData.fromJson(e),
    ];
  }

  /// Store cards per row on a tablet whose content column is [width] wide: 2 (portrait), 3 (840dp and up),
  /// like the Stores tab. Phones keep the single list.
  static int tabletColumns(BuildContext context, double width) =>
      DsLayout.columns(context, phone: 1, tablet: 2, wide: 3, width: width);

  @override
  State<FollowedShopsPage> createState() => _FollowedShopsPageState();
}

class _FollowedShopsPageState extends State<FollowedShopsPage> {
  late Future<List<StoreData>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<StoreData>> _load() async {
    if (widget.loader != null) return widget.loader!();
    final body = await StoreFollowRepository().getFollowedStores(perPage: 100);
    return FollowedShopsPage.parse(body);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomScaffold(
      backgroundColor: context.ds.bg,
      appBar: DsSubPageBar(title: l10n?.shopFollowedShops ?? 'Followed Shops'),
      body: FutureBuilder<List<StoreData>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const CustomCircularProgressIndicator();
          }
          // An unfollow on a shop page drops its card here too.
          return ListenableBuilder(
            listenable: StoreFollowController.instance,
            builder: (context, _) {
              final controller = StoreFollowController.instance;
              final stores = (snap.data ?? const <StoreData>[])
                  .where((s) => s.id != null && (controller.stateOf(s.id!)?.isFollowed ?? true))
                  .toList();
              if (stores.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(DsSpace.xl),
                    child: Text(
                      snap.hasError
                          ? (l10n?.somethingWentWrong ?? 'Something went wrong')
                          : (l10n?.shopFollowedShops ?? 'Followed Shops'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              Future<void> refresh() async {
                setState(() => _future = _load());
                await _future;
              }

              if (context.isTablet) return _buildTabletGrid(context, stores, refresh);
              return RefreshIndicator(
                onRefresh: refresh,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: DsSpace.sm, bottom: DsCartBar.reservedHeight),
                  itemCount: stores.length,
                  itemBuilder: (context, i) {
                    final store = stores[i];
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: DsSize.maxFormWidth),
                        child: _card(context, store),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _card(BuildContext context, StoreData store) => StoreBannerCard(
        key: Key(store.slug ?? store.id.toString()),
        store: store,
        onTap: () => GoRouter.of(context).push(
          AppRoutes.nearbyStoreDetails,
          extra: {'store-slug': store.slug, 'store-name': store.name},
        ),
      );

  /// Tablets: the same cards as the Stores tab, in rows of 2 (portrait) / 3 (landscape), equally tall per row,
  /// inside a centred [DsSize.maxPageWidth] column, the last row clear of the floating cart bar.
  Widget _buildTabletGrid(BuildContext context, List<StoreData> stores, Future<void> Function() refresh) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, DsSize.maxPageWidth);
        final columns = FollowedShopsPage.tabletColumns(context, width);
        final rows = TabletRows.rowCount(stores.length, columns);
        final side = (constraints.maxWidth - width) / 2;
        return RefreshIndicator(
          onRefresh: refresh,
          child: ListView.builder(
            key: const ValueKey('followed-shops-tablet-grid'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(side, DsSpace.sm, side, DsCartBar.reservedHeight),
            itemCount: rows,
            // The cards bring their own 16dp side / 8dp vertical margins.
            itemBuilder: (context, row) => TabletRow(
              columns: columns,
              gap: 0,
              children: [for (final store in TabletRows.rowOf(stores, row, columns)) _card(context, store)],
            ),
          ),
        );
      },
    );
  }
}
