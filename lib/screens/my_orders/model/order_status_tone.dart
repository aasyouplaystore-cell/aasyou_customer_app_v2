import 'package:aasyou/screens/my_orders/model/order_status.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// How an order status reads in the redesigned screens: the pill / hero tone and the step it has reached
/// on the status timeline (see `order_timeline.dart`).
extension OrderStatusTone on OrderStatus {
  DsTone get tone {
    switch (this) {
      case OrderStatus.placed:
      case OrderStatus.partiallyAccepted:
        return DsTone.warning;
      case OrderStatus.confirmed:
      case OrderStatus.preparing:
      case OrderStatus.readyForPickup:
      case OrderStatus.readyForCustomerPickup:
      case OrderStatus.assigned:
      case OrderStatus.shipped:
      case OrderStatus.outForDelivery:
        return DsTone.brand;
      case OrderStatus.delivered:
      case OrderStatus.pickedUpByCustomer:
        return DsTone.success;
      case OrderStatus.cancelled:
      case OrderStatus.failed:
        return DsTone.error;
      case OrderStatus.returned:
      case OrderStatus.unknown:
        return DsTone.neutral;
    }
  }
}
