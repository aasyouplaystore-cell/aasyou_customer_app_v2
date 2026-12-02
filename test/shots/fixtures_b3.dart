// Fixtures for the B3 (orders and tracking) shots: the delivery-boy-location response of the tracking page
// and the public parcel tracking response. Registered from registerShotFixtures (one line, fixtures.dart).
import 'dart:convert';

import '../support/shot_http.dart';
import 'fixtures.dart';
import 'fixtures_catalog.dart';

Map<String, Object?> _trackingJson(ShotOrder o) => {
      'success': true,
      'message': 'Delivery boy location retrieved successfully',
      'data': {
        'delivery_boy': o.rider
            ? {
                'success': true,
                'message': 'ok',
                'data': {
                  'id': 5,
                  'delivery_boy_id': 77,
                  'delivery_boy': {
                    'id': 77,
                    'user_id': 301,
                    'delivery_zone_id': 3,
                    'status': 'active',
                    'full_name': 'Ravi Kumar',
                    'address': 'Jaipur',
                    'driver_license': <String>[],
                    'driver_license_number': 'RJ14 2021 0012345',
                    'vehicle_type': 'bike',
                    'vehicle_registration': <String>[],
                    'verification_status': 'verified',
                    'verification_remark': null,
                    'created_at': '2026-09-01T10:00:00.000000Z',
                  },
                  'latitude': 26.9150,
                  'longitude': 75.7900,
                  'recorded_at': 1764666000,
                  'created_at': '2026-12-02T08:00:00.000000Z',
                  'updated_at': '2026-12-02T08:00:00.000000Z',
                },
              }
            : null,
        'route': {
          'total_distance': 2.4,
          'route': [kSharmaKirana.id, kGuptaGeneral.id],
          'route_details': [
            for (final (i, s) in [kSharmaKirana, kGuptaGeneral].indexed)
              {
                'store_id': s.id,
                'store_name': s.name,
                'distance_from_customer': s.distanceKm,
                'address': s.address,
                'city': 'Jaipur',
                'landmark': 'C-Scheme',
                'state': 'Rajasthan',
                'zipcode': '302001',
                'country': 'India',
                'country_code': 'IN',
                'latitude': 26.9124 + 0.004 * (i + 1),
                'longitude': 75.7873 - 0.004 * (i + 1),
                'distance_from_previous': i == 0 ? 0 : 0.8,
                'is_collected': i == 0,
              },
          ],
        },
        // The app shows the rider picture from an absolute URL (a relative one resolves to a file path).
        'order': {...shotOrderJson(o), 'delivery_boy_profile': o.rider ? 'https://seller.aasyou.com/${img('avatar-rider')}' : null},
      },
    };

/// A 256 px map tile (pale streets and a park), served for the tracking map's ArcGIS tile requests.
final List<int> _mapTile = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAQAAAAEACAIAAADTED8xAAADiklEQVR42u3bMQqEMBRF0ex/b7ZiZWGVwsIdRCELiIKGyD+P206T8cCAk7QfWc3Wbbkqz1c/6ACHLTkCAAAQAAAIAAAEAAACAAABAIAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAMwQAAAEAgAAAQAAAIAAAEAAACAAABAAAAgAAAQCAAABAAAAgAAAQAAAIAAAEAAACAAABAIAAGB9AsVEHAAAACAAABAAAAgAAAQCAAABA3gN4DyAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADAAQIAgAAAQAAAIAAAEAAACAAABAAAAgAAAQCAAABAAAAgAAAQAAAIAAAEAAACAAABAIAAAEAAACAAABAAAAgAAAQAAAIAAAEAgAAAQAAAIAAAEAAACAAABAAAADgFAAAQAAAIAAAEAAACAAABAIAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAMwQAAAEAgAAAQAAAIAAAEAAACAAABAAAAgAAAQCAAABAAAAgAAAQAAAIAAAEAAACAAABAIAAAEAAACAAABAAAAgAAAQAAAIAAAEAgAAAQAAAIAAAEAAACAAAABAAAAgAAAQAAAIAAAEAQKs5T0ECAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPGoAACAAABAAAAgAAAQAAAIAAAEAgAAAQAAAIAAAEAAACAAABAAAAgAAvQ+gfkNSzABQbADFbv+S6flB6zMAAADAAADAAADAAADAAADAAADAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAXwPwj3C5ECNFBeBOsDvBLsUDAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACARw0AAAQAAAIAAAEAgAAAQAAAIAAAEAAACAAABAAAAgAAAQCAAABAIwKIEwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOAMAQBAAAAgAAAQAAAIAAAEAAACAAABAIAAAEAAACAAANDXnQ6CN9cTuZ/jAAAAAElFTkSuQmCC');

void registerB3Fixtures(ShotBackend backend) {
  backend.on('GET', r'ArcGIS/rest/services/.+/tile/.+',
      (_) => ShotResponse(200, _mapTile, contentType: 'image/png'));
  backend.on(
    'GET',
    r'user/orders/[^/]+/delivery-boy-location',
    (r) {
      final slug = r.apiPath.split('/')[2];
      return ShotResponse.json(
          _trackingJson(kShotOrders.firstWhere((o) => o.slug == slug, orElse: () => kShotOrders.first)));
    },
  );
  backend.getJson(
    r'parcels/track/[^/]+',
    () => {
      'success': true,
      'data': {
        'status': 'picked_up',
        'direction': 'send',
        'store': {'name': kSharmaKirana.name, 'logo': null},
        'rider': {'first_name': 'Ravi'},
        'eta_minutes': 14,
        'cod': {'amount': 450, 'paid': false},
        'created_at': '2026-12-02T08:10:00.000000Z',
        'assigned_at': '2026-12-02T08:16:00.000000Z',
        'picked_up_at': '2026-12-02T08:32:00.000000Z',
        'delivered_at': null,
        'cancelled_at': null,
      },
    },
  );
}
