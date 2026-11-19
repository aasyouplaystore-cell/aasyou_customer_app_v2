import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/screens/cart_page/widgets/cart_product_item.dart';
import 'package:aasyou/screens/my_orders/bloc/create_order/create_order_bloc.dart';
import 'package:aasyou/screens/my_orders/repo/order_repo.dart';

/// Client, 20 Nov 12:14 am: a self-pickup order went to the delivery app. The
/// bloc dropped deliveryMode, so every order reached the server as a delivery.
class _RecordingRepo extends OrderRepository {
  String? sentMode;

  @override
  Future<Map<String, dynamic>> createOrder({
    required String paymentType,
    required String promoCode,
    required String giftCard,
    required int addressId,
    required bool rushDelivery,
    required bool useWallet,
    required String orderNote,
    String deliveryMode = 'delivery',
    String? customerGstin,
    String? customerLegalName,
    Map<String, dynamic>? paymentDetails,
    required Map<int, List<CartItemAttachment>>? attachments,
  }) async {
    sentMode = deliveryMode;
    return {'success': true, 'message': 'ok', 'data': {'slug': 'order-1'}};
  }
}

Future<String?> _place(String? mode) async {
  final repo = _RecordingRepo();
  final bloc = CreateOrderBloc(repository: repo);
  bloc.add(CreateOrderRequest(paymentType: 'cod', addressId: 1, attachments: const {}, deliveryMode: mode));
  await bloc.stream.firstWhere((s) => s is CreateOrderSuccess || s is CreateOrderFailure);
  await bloc.close();
  return repo.sentMode;
}

void main() {
  test('a self-pickup order is sent as self_pickup', () async {
    expect(await _place('self_pickup'), 'self_pickup');
  });

  test('a delivery order, or one without a mode, is sent as delivery', () async {
    expect(await _place('delivery'), 'delivery');
    expect(await _place(null), 'delivery');
  });
}
