import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/screens/my_orders/model/delivery_tracking_model.dart';
import 'package:aasyou/screens/my_orders/model/my_order_model.dart';
import 'package:aasyou/screens/my_orders/view/delivery_tracking_page.dart';

// Client, 20 Nov: a self-pickup order opened the delivery tracking page ("Arriving in",
// "We'll assign a delivery partner"). It now goes to the order detail instead.
void main() {
  test('tracked orders read delivery_mode and self pickup is recognised', () {
    final pickup = TrackedOrder.fromJson({'id': 1, 'delivery_mode': 'self_pickup'});
    final delivery = TrackedOrder.fromJson({'id': 2, 'delivery_mode': 'delivery'});
    expect(pickup.deliveryMode, 'self_pickup');
    expect(isSelfPickupOrder(pickup), isTrue);
    expect(isSelfPickupOrder(delivery), isFalse);
    expect(isSelfPickupOrder(TrackedOrder.fromJson({'id': 3})), isFalse);
    expect(isSelfPickupOrder(null), isFalse);
  });

  test('the orders list model reads delivery_mode', () {
    expect(MyOrderData.fromJson({'id': 1, 'delivery_mode': 'self_pickup'}).deliveryMode, 'self_pickup');
  });
}
