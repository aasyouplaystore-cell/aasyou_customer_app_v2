// Home redesign (Dec 2026) fixtures: the local-markets endpoint behind "Popular Markets", and the data
// variants of the home shots (few categories, one category, empty sections), picked by
// ShotWorld.currentScreen. Handlers answer null to fall through to the default fixtures.
import '../support/shot_http.dart';
import 'fixtures.dart';
import 'fixtures_catalog.dart';
import 'shot_app.dart';

Map<String, Object?> _ok(Object? data) => {'success': true, 'message': 'Data retrieved successfully', 'data': data};

Map<String, Object?> _page(List<Object?> rows, {int perPage = 20}) => {
      'current_page': 1,
      'data': rows,
      'first_page_url': '?page=1',
      'from': rows.isEmpty ? null : 1,
      'last_page': 1,
      'last_page_url': '?page=1',
      'links': const <Object?>[],
      'next_page_url': null,
      'path': '',
      'per_page': perPage,
      'prev_page_url': null,
      'to': rows.length,
      'total': rows.length,
    };

/// Top-level market categories, as `GET market-categories` really answers (no local markets in it).
List<ShotMarket> get _roots => kShotMarkets.where((m) => m.parentId == null).toList();

/// Local markets (`GET market-categories/sub-categories`).
List<ShotMarket> get _localMarkets => kShotMarkets.where((m) => m.parentId != null).toList();

ShotScreen? get _screen => ShotWorld.currentScreen;

/// A featured section whose products carry no discount (price == MRP), for the empty-sections shot.
Map<String, Object?> _noDealSection(int id, String title, String type, List<ShotProduct> products) => {
      'id': id,
      'title': title,
      'slug': title.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-'),
      'short_description': '',
      'style': 'with_background',
      'section_type': type,
      'sort_order': id,
      'status': 'active',
      'scope_type': 'global',
      'scope_id': null,
      'scope_category_slug': null,
      'scope_category_title': null,
      'background_type': 'none',
      'background_color': '',
      'desktop_4k_background_image': '',
      'desktop_fdh_background_image': '',
      'tablet_background_image': '',
      'mobile_background_image': '',
      'text_color': '',
      'categories': <Object?>[],
      'scope_category': null,
      'products': [
        for (final p in products)
          {
            ...productJson(p),
            'variants': [
              for (final v in (productJson(p)['variants'] as List).cast<Map<String, Object?>>())
                {...v, 'special_price': v['price']},
            ],
          },
      ],
      'products_count': products.length,
      'created_at': '2026-10-05T09:00:00.000000Z',
      'updated_at': '2026-12-01T08:00:00.000000Z',
    };

void registerHomeFixtures(ShotBackend backend) {
  backend.on('GET', 'market-categories/sub-categories', (r) {
    final markets = _screen == ShotScreen.homeEmptySections ? const <ShotMarket>[] : _localMarkets;
    return ShotResponse.json(_ok(_page([for (final m in markets) marketJson(m)])));
  });

  // The categories list (no slug) for the variant shots; the detail mode (slug) falls through to B2.
  backend.on('GET', 'market-categories', (r) {
    if ((r.uri.queryParameters['slug'] ?? '').isNotEmpty) return null;
    final List<ShotMarket> markets;
    switch (_screen) {
      case ShotScreen.homeFewCategories:
        markets = _roots.take(3).toList();
      case ShotScreen.homeOneCategory:
        markets = _roots.take(1).toList();
      case ShotScreen.homeEmptySections:
        markets = const [];
      default:
        return null;
    }
    return ShotResponse.json(_ok(_page([for (final m in markets) marketJson(m)])));
  });

  // Empty sections: no nearby shops (no Featured Stores / Followed Shops) and no discounts (no Best Deals).
  backend.on('GET', 'delivery-zone/stores', (r) {
    if (_screen != ShotScreen.homeEmptySections) return null;
    if ((r.uri.queryParameters['market_category_slug'] ?? '').isNotEmpty) return null;
    return ShotResponse.json(_ok(_page(const [], perPage: 15)));
  });
  backend.on('GET', 'featured-sections', (r) {
    if (_screen != ShotScreen.homeEmptySections) return null;
    return ShotResponse.json(_ok({
      'current_page': 1,
      'last_page': 1,
      'per_page': 10,
      'total': 2,
      'data': [
        _noDealSection(2, 'Kirana bestsellers', 'featured', [kSalt, kParleG, kAtta, kOil]),
        _noDealSection(3, 'Top rated near you', 'top_rated', [kMaggi, kSalt]),
      ],
    }));
  });
}
