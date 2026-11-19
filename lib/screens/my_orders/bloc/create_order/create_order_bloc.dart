import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../cart_page/widgets/cart_product_item.dart';
import '../../repo/order_repo.dart';

part 'create_order_event.dart';
part 'create_order_state.dart';

class CreateOrderBloc extends Bloc<CreateOrderEvent, CreateOrderState> {
  CreateOrderBloc({OrderRepository? repository})
      : repository = repository ?? OrderRepository(),
        super(CreateOrderInitial()) {
    on<CreateOrderRequest>(_onCreateOrderRequest);
  }
  final OrderRepository repository;

  bool isLoading = false;

  Future<void> _onCreateOrderRequest(CreateOrderRequest event, Emitter<CreateOrderState> emit) async {
    emit(CreateOrderProgress());
    isLoading = true;
    try{
      final response = await repository.createOrder(
        paymentType: event.paymentType,
        promoCode: event.promoCode ?? '',
        giftCard: event.giftCard ?? '',
        addressId: event.addressId,
        rushDelivery: event.rushDelivery ?? false,
        useWallet: event.useWallet ?? false,
        orderNote: event.orderNote ?? '',
        // Self pickup must reach the server, or the order is placed as a
        // delivery and goes to the riders (client, 20 Nov 12:14 am).
        deliveryMode: event.deliveryMode ?? 'delivery',
        customerGstin: event.customerGstin,
        customerLegalName: event.customerLegalName,
        paymentDetails: event.paymentDetails,
        attachments: event.attachments!
      );

      if(response['success'] == true) {
        isLoading = false;
        emit(CreateOrderSuccess(
          message:  response['message'],
          orderSlug: response['data']['slug'],
          paymentUrl: event.paymentType == 'flutterwave' ? response['data']['payment_response']['link'] : ''
        ));
      } else {
        emit(CreateOrderFailure(error: response['message']));
      }
    } catch(e) {
      isLoading = false;
      emit(CreateOrderFailure(error: e.toString()));
    }
  }
}
