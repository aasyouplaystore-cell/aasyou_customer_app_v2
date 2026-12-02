// Fixtures for the Dec 2026 client-bug fixes (order cancel, timeline step, cart shop names): an order that is
// still waiting for the store (awaiting_store_response, COD) and the customer cancel endpoint.
// Registered from registerShotFixtures (one line, fixtures.dart).
import '../support/shot_http.dart';
import 'fixtures.dart';
import 'fixtures_catalog.dart';

/// Placed, the store has not answered yet (the state of the client's order #133).
const ShotOrder kShotPlacedOrder = ShotOrder(30533, 'awaiting_store_response', 'cod', 'live', [(kAtta, 1), (kTea, 2)]);

void registerFixFixtures(ShotBackend backend) {
  backend.on(
    'GET',
    'user/orders/${kShotPlacedOrder.slug}',
    (_) => ShotResponse.json({
      'success': true,
      'message': 'Order retrieved successfully',
      'data': shotOrderJson(kShotPlacedOrder, detail: true),
    }),
  );
  // Add to cart: the server answers with the cart rows (the bloc reads back the new row's id).
  backend.on('POST', 'user/cart/add', (r) {
    final body = r.jsonBody;
    return ShotResponse.json({
      'success': true,
      'message': 'Item added to cart successfully',
      'data': {
        'items': [
          {
            'id': 9001,
            'product_variant_id': body['product_variant_id'],
            'store_id': body['store_id'],
            'quantity': body['quantity'],
          },
        ],
      },
    });
  });
  backend.on(
    'POST',
    r'user/orders/items/\d+/cancel',
    (_) => ShotResponse.json({'success': true, 'message': 'Order item cancelled successfully', 'data': <Object?>[]}),
  );
}
