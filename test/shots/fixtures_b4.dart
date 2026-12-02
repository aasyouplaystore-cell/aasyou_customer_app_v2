// Fixtures of the B4 batch (stores, location, addresses): the delivery-zone list and detail.
// Registered from registerShotFixtures in fixtures.dart (one line).
import '../support/shot_http.dart';

Map<String, Object?> _zone(int id, String name, String lat, String lng, double radius,
        {bool rush = true, String status = 'active', int fee = 20, int free = 299}) =>
    {
      'id': id,
      'name': name,
      'slug': name.toLowerCase().replaceAll(' ', '-'),
      'center_latitude': lat,
      'center_longitude': lng,
      'radius_km': radius,
      'boundary_json': [
        for (var i = 0; i < 6; i++)
          {
            'lat': double.parse(lat) + 0.03 * (i.isEven ? 1 : -1) * (1 + i % 3 * 0.2),
            'lng': double.parse(lng) + 0.04 * (i < 3 ? 1 : -1) * (1 + i % 2 * 0.3),
          },
      ],
      'rush_delivery_enabled': rush,
      'delivery_time_per_km': 4,
      'rush_delivery_time_per_km': 2,
      'rush_delivery_charges': 40,
      'regular_delivery_charges': fee,
      'free_delivery_amount': free,
      'distance_based_delivery_charges': 6,
      'per_store_drop_off_fee': 10,
      'handling_charges': 5,
      'buffer_time': 10,
      'status': status,
      'created_at': '2026-09-01T08:00:00.000000Z',
      'updated_at': '2026-11-20T08:00:00.000000Z',
    };

final List<Map<String, Object?>> kShotZones = [
  _zone(3, 'Jaipur Central', '26.9124', '75.7873', 8.0),
  _zone(4, 'Malviya Nagar', '26.8530', '75.8040', 6.0, rush: false, fee: 25, free: 349),
  _zone(5, 'Vaishali Nagar', '26.9110', '75.7430', 7.0, fee: 30),
  _zone(6, 'Sanganer', '26.8200', '75.7900', 5.0, rush: false, status: 'inactive', fee: 35, free: 399),
];

void registerB4Fixtures(ShotBackend backend) {
  backend.on(
      'GET',
      'delivery-zone',
      (_) => ShotResponse.json({
            'success': true,
            'message': 'Delivery zones retrieved successfully',
            'data': {
              'current_page': 1,
              'last_page': 1,
              'per_page': 15,
              'total': kShotZones.length,
              'data': kShotZones,
            },
          }));
  backend.on(
      'GET',
      r'delivery-zone/\d+',
      (r) {
        final id = int.tryParse(r.apiPath.split('/').last) ?? 3;
        final zone = kShotZones.firstWhere((z) => z['id'] == id, orElse: () => kShotZones.first);
        return ShotResponse.json({'success': true, 'message': 'Delivery zone retrieved', 'data': zone});
      });
  backend.on(
      'GET',
      'seller-feedback',
      (_) => ShotResponse.json({
            'success': true,
            'message': 'Reviews retrieved',
            'data': {
              'current_page': 1,
              'data': [
                {
                  'rating': 5,
                  'title': 'Fresh stock, quick packing',
                  'description': 'Atta and dal were packed well and reached within 30 minutes.',
                  'user': {'id': 41, 'name': 'Rohit Sharma'},
                  'created_at': '2026-11-28 18:20:00',
                },
                {
                  'rating': 4,
                  'title': 'Good prices',
                  'description': 'Prices are the same as the shop. One item was missing, refunded the same day.',
                  'user': {'id': 42, 'name': 'Anita Gupta'},
                  'created_at': '2026-11-25 11:05:00',
                },
                {
                  'rating': 5,
                  'title': '',
                  'description': 'Always reliable for monthly ration.',
                  'user': {'id': 43, 'name': 'Mahesh Jain'},
                  'created_at': '2026-11-19 09:40:00',
                },
              ],
            },
          }));
}
