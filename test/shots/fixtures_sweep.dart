// Fixtures for the tablet sweep (Dec 2026, docs/TABLET-SWEEP-2026-12-11.md): a wishlist someone shared.
// Registered from registerShotFixtures (one line, fixtures.dart). Unknown share tokens and POS bills get the
// harness's 404, so those screens show their "not found" state.
import '../support/shot_http.dart';
import 'fixtures_catalog.dart';

/// The token of the shared list the `shared-wishlist` shot opens.
const String kSweepShareToken = 'sweepSharedList000000001';

Map<String, Object?> _sharedItem(ShotProduct p, {bool inStock = true}) => {
      'product': {'title': p.title, 'slug': p.slug, 'image': img(p.image)},
      'variant': {'title': p.unit},
      'store': {'name': p.store.name},
      'price': '${p.mrp}',
      'special_price': '${p.price}',
      'in_stock': inStock,
      'status': inStock ? null : 'out_of_stock',
    };

void registerSweepFixtures(ShotBackend backend) {
  backend.on(
    'GET',
    'wishlists/shared/$kSweepShareToken',
    (_) => ShotResponse.json({
      'success': true,
      'message': 'Wishlist retrieved successfully',
      'data': {
        'title': 'Diwali groceries',
        'items': [
          _sharedItem(kAtta),
          _sharedItem(kGhee),
          _sharedItem(kTea),
          _sharedItem(kMaggi, inStock: false),
          _sharedItem(kDal),
        ],
      },
    }),
  );
}
