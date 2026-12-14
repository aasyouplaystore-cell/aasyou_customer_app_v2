// What the redesigned home's sections show, picked from data the home page already loads (customer
// redesign, Dec 2026). Pure functions, unit-tested in test/home_redesign_test.dart.
import '../../../near_by_stores/model/near_by_store_model.dart';
import '../../model/market_category_model.dart';

/// Sorts [items] by [score] (highest first) and keeps the incoming order between equal scores.
List<T> _stableByScoreDesc<T>(Iterable<T> items, num Function(T) score) {
  final indexed = items.toList().asMap().entries.toList()
    ..sort((a, b) {
      final byScore = score(b.value).compareTo(score(a.value));
      return byScore != 0 ? byScore : a.key.compareTo(b.key);
    });
  return [for (final e in indexed) e.value];
}

/// Market Categories grid: the top-level categories. `GET market-categories` only returns those; the filter
/// keeps a payload that also lists local markets from showing them twice (they belong to Popular Markets).
List<MarketCategoryData> homeRootMarkets(List<MarketCategoryData> categories) {
  final roots = categories.where((m) => m.parentId == null).toList();
  return roots.isEmpty ? categories : roots;
}

/// Popular Markets: the local markets inside the categories (`market-categories/sub-categories`, plus any
/// the categories list itself carries), the ones with the most shops first, at most [max]. Markets without
/// a slug cannot be opened and are left out.
List<MarketCategoryData> homePopularMarkets({
  required List<MarketCategoryData> categories,
  required List<MarketCategoryData> subMarkets,
  int max = 10,
}) {
  final seen = <Object>{};
  final markets = <MarketCategoryData>[];
  for (final m in [...subMarkets, ...categories.where((c) => c.parentId != null)]) {
    final slug = m.slug ?? '';
    if (slug.isEmpty) continue;
    if (!seen.add(m.id ?? slug)) continue;
    markets.add(m);
  }
  return _stableByScoreDesc(markets, (m) => m.storeCount ?? 0).take(max).toList();
}

/// Featured Stores: shops the admin marked "recommended" first, then open shops, then the rest; inside each
/// group the server's order (followed shops first, then nearest). At most [max].
List<StoreData> homeFeaturedStores(List<StoreData> stores, {int max = 8}) {
  int rank(StoreData s) => (s.isRecommended == true ? 2 : 0) + (s.status?.isOpen == true ? 1 : 0);
  return _stableByScoreDesc(stores.where((s) => (s.slug ?? '').isNotEmpty), rank).take(max).toList();
}

/// Most shop cards the home "Followed Shops" section shows (client, 15 Dec 2026: at least 10-15, 4 was too
/// few). The home page loads 15 nearby shops, so this is all of them.
const int kHomeShopsMax = 15;

/// Home "Followed Shops" (owner's home design, 15 Dec 2026): the shops the customer follows, in the server's
/// order, then topped up to [max] with the other nearby shops - open ones first, nearest first (the server's
/// order) - each shop once. When they follow none, the nearby shops in the same cards ([homeFeaturedStores]
/// order) under a "Nearby Shops" heading ([followed] false). [isFollowed] reads the live follow state (taps
/// this session win over the server's snapshot). Shops without a slug cannot be opened and are left out.
({bool followed, List<StoreData> stores}) homeShopsPick(
  List<StoreData> stores, {
  required bool Function(StoreData store) isFollowed,
  int max = kHomeShopsMax,
}) {
  final seen = <Object>{};
  final openable = [
    for (final s in stores)
      if ((s.slug ?? '').isNotEmpty && seen.add(s.id ?? s.slug!)) s,
  ];
  final followed = openable.where(isFollowed).take(max).toList();
  if (followed.isEmpty) return (followed: false, stores: homeFeaturedStores(openable, max: max));
  final others = openable.where((s) => !followed.contains(s));
  final fill = _stableByScoreDesc(others, (s) => s.status?.isOpen == true ? 1 : 0);
  return (followed: true, stores: [...followed, ...fill].take(max).toList());
}

/// What one home list (nearby shops, market categories) has said so far.
enum HomeListStatus {
  /// Not fetched for this build (single-vendor apps have no nearby shops).
  unused,
  loading,
  failed,
  empty,
  some,
}

/// What the home page shows under the search bar.
enum HomeAvailability {
  /// The banner and sections (each hides itself while empty).
  served,

  /// Still waiting for the lists that say whether anything serves this place.
  loading,

  /// "We're not here yet": the zone-scoped lists answered and none has anything here.
  notServed,
}

/// The zone check of the 15 Dec 2026 home. The old home asked `featured-sections` (the only endpoint that
/// failed outside a delivery zone); that call is gone, so the two zone-scoped lists the home still loads
/// decide: anything in either = served; nothing yet but one still loading = loading; one answered empty and
/// none has anything = not served (the same rule as the Stores and Markets tabs). Failures alone (network)
/// never claim "not here": the page stays up and pull-to-refresh tries again.
HomeAvailability homeAvailability({required HomeListStatus stores, required HomeListStatus markets}) {
  final both = [stores, markets];
  if (both.contains(HomeListStatus.some)) return HomeAvailability.served;
  if (both.contains(HomeListStatus.loading)) return HomeAvailability.loading;
  if (both.contains(HomeListStatus.empty)) return HomeAvailability.notServed;
  return HomeAvailability.served;
}
