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
