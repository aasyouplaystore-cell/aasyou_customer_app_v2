// Store page redesign (Dec 2026, client mockup "dukan") fixtures: a store's product list holds only that
// store's products (as the real `delivery-zone/products?store=` does), filtered by `categories`, and
// `products/sidebar-filters?type=store` answers that store's categories, so the category tabs and their
// filtering show real data. Handlers answer null for every other request (falls through to fixtures.dart).
import '../support/shot_http.dart';
import 'fixtures.dart';
import 'fixtures_catalog.dart';

Map<String, Object?> _ok(Object? data, String message) => {'success': true, 'message': message, 'data': data};

List<ShotProduct> _storeProducts(String storeSlug) =>
    kShotProducts.where((p) => p.store.slug == storeSlug).toList();

/// The store's categories, by title like the server (ProductSidebarApiController orders by title).
List<ShotCategory> storeCategories(String storeSlug) {
  final slugs = {for (final p in _storeProducts(storeSlug)) p.categorySlug};
  return kShotCategories.where((c) => slugs.contains(c.slug)).toList()..sort((a, b) => a.title.compareTo(b.title));
}

void registerStore3Fixtures(ShotBackend backend) {
  backend.on('GET', 'delivery-zone/products', (r) {
    final q = r.uri.queryParameters;
    final store = q['store'] ?? '';
    if (store.isEmpty || (q['search'] ?? '').isNotEmpty) return null;
    final categories = (q['categories'] ?? '').split(',').where((s) => s.isNotEmpty).toSet();
    final products = _storeProducts(store)
        .where((p) => categories.isEmpty || categories.contains(p.categorySlug))
        .toList();
    return ShotResponse.json(_ok({
      'current_page': 1,
      'last_page': 1,
      'per_page': 30,
      'total': products.length,
      'data': [for (final p in products) productJson(p)],
      'category_ids': {for (final p in products) shotCategoryBySlug(p.categorySlug).id}.toList(),
      'brand_ids': {for (final p in products) 60 + p.id % 8}.toList(),
      'keywords': const <String>[],
    }, 'Products retrieved successfully'));
  });

  backend.on('GET', 'products/sidebar-filters', (r) {
    final q = r.uri.queryParameters;
    if (q['type'] != 'store' || (q['value'] ?? '').isEmpty) return null;
    final categories = storeCategories(q['value']!);
    final brands = {for (final p in _storeProducts(q['value']!)) p.brand};
    return ShotResponse.json(_ok({
      'categories_count': categories.length,
      'brands_count': brands.length,
      'attributes_count': 0,
      'categories': [for (final c in categories) {...categoryJson(c), 'enabled': true}],
      'brands': [
        for (final (id, title, slug, logo) in kShotBrands)
          if (brands.contains(title))
            {
              'id': id,
              'title': title,
              'slug': slug,
              'logo': 'https://shots.test/${img(logo)}',
              'status': 'active',
              'total_products': 1,
              'enabled': true,
            },
      ],
      'attributes': const <Object?>[],
    }, 'Filters retrieved successfully'));
  });
}
