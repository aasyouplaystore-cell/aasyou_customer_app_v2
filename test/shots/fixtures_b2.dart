// B2 (browse, search and lists) fixtures: market detail, wishlists, save for later, the search keyword list.
// Registered from registerShotFixtures in fixtures.dart (one line); later registrations win.
import '../support/shot_http.dart';
import 'fixtures.dart';
import 'fixtures_catalog.dart';

/// `Image.network` (the wishlist cards) needs an absolute URL; the harness serves `shots/img/*` for any host.
String _url(String name) => 'https://shots.test/${img(name)}';

Map<String, Object?> _ok(Object? data) => {'success': true, 'message': 'Data retrieved successfully', 'data': data};

Map<String, Object?> _page(List<Object?> rows) => {
      'current_page': 1,
      'data': rows,
      'first_page_url': '?page=1',
      'from': rows.isEmpty ? null : 1,
      'last_page': 1,
      'last_page_url': '?page=1',
      'links': const [],
      'next_page_url': null,
      'path': '',
      'per_page': 15,
      'prev_page_url': null,
      'to': rows.length,
      'total': rows.length,
    };

/// `GET market-categories?slug=` (detail mode): the parent in `main_category_data`, its children in `data`.
Map<String, Object?> _marketDetail(String slug) {
  final main = kShotMarkets.firstWhere((m) => m.slug == slug, orElse: () => kShotMarkets.first);
  final subs = kShotMarkets.where((m) => m.parentId == main.id).toList();
  return _ok({
    ..._page([for (final m in subs) marketJson(m)]),
    'main_category_data': {
      ...marketJson(main),
      'description': 'Everything for the kitchen: atta, dal, oil and masala from the shops around you.',
    },
  });
}

const List<ShotProduct> _wishlistProducts = [kAtta, kTea, kOil, kMaggi, kGhee, kDal];

Map<String, Object?> _wishlistItem(ShotProduct p, int wishlistId) => {
      'id': p.id + 500,
      'wishlist_id': wishlistId,
      'product': {
        'id': p.id,
        'title': p.title,
        'slug': p.slug,
        'image': _url(p.image),
        'short_description': '',
        'minimum_order_quantity': 1,
        'quantity_step_size': 1,
        'total_allowed_quantity': 10,
        'estimated_delivery_time': 23,
        'image_fit': 'contain',
        'store_status': {'is_open': true, 'status': 'open'},
        'ratings': p.rating.round(),
        'rating_count': p.ratingCount,
      },
      'variant': {
        'id': p.variantId,
        'sku': 'SKU-${p.id}',
        'image': _url(p.image),
        'price': p.mrp,
        'special_price': p.price,
        'store_id': p.store.id,
        'store_slug': p.store.slug,
        'store_name': p.store.name,
        'stock': p.stock,
      },
      'store': {'id': p.store.id, 'name': p.store.name, 'slug': p.store.slug},
      'created_at': '2026-11-20T09:00:00.000000Z',
      'updated_at': '2026-11-20T09:00:00.000000Z',
    };

Map<String, Object?> _wishlists() => _ok(_page([
      {
        'id': 11,
        'title': 'Monthly ration',
        'slug': 'monthly-ration',
        'items_count': 6,
        'items': [for (final p in _wishlistProducts.take(2)) _wishlistItem(p, 11)],
        'created_at': '2026-11-02T09:00:00.000000Z',
        'updated_at': '2026-11-20T09:00:00.000000Z',
      },
      {
        'id': 12,
        'title': 'Diwali sweets and snacks',
        'slug': 'diwali',
        'items_count': 3,
        'items': [_wishlistItem(kMaggi, 12)],
        'created_at': '2026-10-20T09:00:00.000000Z',
        'updated_at': '2026-10-28T09:00:00.000000Z',
      },
      {
        'id': 13,
        'title': 'Birthday party',
        'slug': 'birthday',
        'items_count': 0,
        'items': const <Object?>[],
        'created_at': '2026-09-02T09:00:00.000000Z',
        'updated_at': '2026-09-02T09:00:00.000000Z',
      },
    ]));

Map<String, Object?> _wishlistProductsJson(int id) => _ok({
      'id': id,
      'title': 'Monthly ration',
      'slug': 'monthly-ration',
      'items_count': _wishlistProducts.length,
      'items': [for (final p in _wishlistProducts) _wishlistItem(p, id)],
      'created_at': '2026-11-02T09:00:00.000000Z',
      'updated_at': '2026-11-20T09:00:00.000000Z',
    });

Map<String, Object?> _savedItem(ShotProduct p, int i) => {
      'id': 900 + i,
      'cart_id': 77,
      'product_id': p.id,
      'product_variant_id': p.variantId,
      'store_id': p.store.id,
      'quantity': 1,
      'save_for_later': true,
      'product': {
        'id': p.id,
        'name': p.title,
        'slug': p.slug,
        'minimum_order_quantity': 1,
        'quantity_step_size': 1,
        'total_allowed_quantity': 10,
        'image': img(p.image),
        'estimated_delivery_time': '23',
        'image_fit': 'contain',
        'store_status': {'is_open': true, 'status': 'open'},
        'ratings': p.rating,
        'rating_count': p.ratingCount,
      },
      'variant': {
        'id': p.variantId,
        'title': p.unit,
        'slug': p.slug,
        'image': img(p.image),
        'price': p.mrp,
        'special_price': p.price,
        'stock': p.stock,
        'sku': 'SKU-${p.id}',
      },
      'store': {'id': p.store.id, 'name': p.store.name, 'slug': p.store.slug, 'total_products': p.store.products},
      'created_at': '2026-11-25T09:00:00.000000Z',
      'updated_at': '2026-11-25T09:00:00.000000Z',
    };

Map<String, Object?> _saved() => _ok({
      'id': 77,
      'uuid': 'shot-cart',
      'user_id': kShotUserId,
      'items_count': 3,
      'total_quantity': 3,
      'items': [for (var i = 0; i < 3; i++) _savedItem([kTea, kGhee, kButter][i], i)],
      'created_at': '2026-11-25T09:00:00.000000Z',
      'updated_at': '2026-11-25T09:00:00.000000Z',
    });

/// `GET products/sidebar-filters`: the brands, categories and attribute values of the filter sheet.
Map<String, Object?> _filters() => _ok({
      'categories_count': 2,
      'brands_count': kShotBrands.length,
      'attributes_count': 2,
      'categories': [
        for (final c in kShotCategories.take(4)) {...categoryJson(c), 'enabled': true},
      ],
      'brands': [
        for (final (id, title, slug, logo) in kShotBrands)
          {
            'id': id,
            'title': title,
            'slug': slug,
            'logo': _url(logo),
            'status': 'active',
            'total_products': 4 + id % 5,
            'enabled': id != 66,
          },
      ],
      'attributes': [
        {
          'title': 'Pack size',
          'slug': 'pack-size',
          'values': [
            for (final (i, v) in ['500 g', '1 kg', '5 kg', '10 kg'].indexed)
              {'id': 700 + i, 'title': v, 'swatche_value': '', 'enabled': true},
          ],
        },
        {
          'title': 'Type',
          'slug': 'type',
          'values': [
            {'id': 710, 'title': 'Whole wheat', 'swatche_value': '', 'enabled': true},
            {'id': 711, 'title': 'Multigrain', 'swatche_value': '', 'enabled': true},
          ],
        },
      ],
    });

/// `GET products/search-by-keywords?keywords=a,b`: one block of matching products per keyword (shopping list).
Map<String, Object?> _shoppingList(String keywords) {
  final blocks = <Object?>[];
  for (final keyword in keywords.split(',').map((k) => k.trim()).where((k) => k.isNotEmpty)) {
    final words = keyword.toLowerCase().split(RegExp(r'\s+')).where((w) => w.length > 2 && !RegExp(r'^\d+$').hasMatch(w));
    var hits = kShotProducts
        .where((p) => words.any((w) => '${p.title} ${p.brand} ${p.category}'.toLowerCase().contains(w)))
        .take(6)
        .toList();
    if (hits.isEmpty) hits = kShotProducts.take(4).toList();
    blocks.add({
      'keyword': keyword,
      'total_products': hits.length,
      'current_page': 1,
      'last_page': 1,
      'per_page': 40,
      'products': [for (final p in hits) productJson(p)],
    });
  }
  return _ok(blocks);
}

void registerB2Fixtures(ShotBackend backend) {
  backend.on('GET', 'market-categories', (r) {
    final slug = r.uri.queryParameters['slug'] ?? '';
    if (slug.isEmpty) return null;
    return ShotResponse.json(_marketDetail(slug));
  });
  backend.getJson('products/sidebar-filters', _filters);
  backend.on('GET', 'products/search-by-keywords',
      (r) => ShotResponse.json(_shoppingList(r.uri.queryParameters['keywords'] ?? '')));
  backend.getJson('user/wishlists', _wishlists);
  backend.on('GET', r'user/wishlists/\d+', (r) => ShotResponse.json(_wishlistProductsJson(int.parse(r.apiPath.split('/')[2]))));
  backend.getJson('user/cart/item/save-for-later', _saved);
}
