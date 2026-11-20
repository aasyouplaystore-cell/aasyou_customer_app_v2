import '../bloc/cart_ui_bloc/cart_ui_state.dart' show FulfillmentMode;
import 'get_cart_model.dart';

/// Which ways of getting the order the cart can offer (#18, #94).
///
/// - Delivery: every shop in the cart delivers (a pickup-only shop never does).
/// - Self pickup: the whole cart is from one shop and that shop allows pickup.
///
/// A pickup-only shop therefore leaves Self pickup as the only choice. A cart
/// that mixes a pickup-only shop with another shop (left over from before the
/// server refused such mixes, or the shop switched mode later) can offer
/// neither, and the cart page explains how to fix it instead of failing at
/// checkout.
class CartFulfilmentOptions {
  final bool delivery;
  final bool selfPickup;

  /// The pickup-only shop that rules out delivery, for the explanation.
  final String? pickupOnlyStoreName;

  /// No items: nothing to offer, and nothing to explain either.
  final bool empty;

  const CartFulfilmentOptions({
    required this.delivery,
    required this.selfPickup,
    this.pickupOnlyStoreName,
    this.empty = false,
  });

  factory CartFulfilmentOptions.forItems(List<CartItem> items) {
    if (items.isEmpty) {
      return const CartFulfilmentOptions(
          delivery: false, selfPickup: false, empty: true);
    }
    Store? pickupOnly;
    for (final item in items) {
      if (item.store?.isPickupOnly == true) {
        pickupOnly = item.store;
        break;
      }
    }
    return CartFulfilmentOptions(
      delivery: pickupOnly == null,
      selfPickup: cartAllowsSelfPickup(items),
      pickupOnlyStoreName: pickupOnly?.name,
    );
  }

  bool get both => delivery && selfPickup;

  /// The cart has items but can be neither delivered nor collected.
  bool get none => !empty && !delivery && !selfPickup;

  /// Self pickup is the only way to get this cart.
  bool get pickupOnly => selfPickup && !delivery;

  /// The mode the cart is priced and ordered with: the customer's choice when
  /// it is offered, otherwise the only option left; null when there is none.
  FulfillmentMode? resolve(FulfillmentMode chosen) {
    final bool chosenOffered =
        chosen == FulfillmentMode.selfPickup ? selfPickup : delivery;
    if (chosenOffered) return chosen;
    if (delivery) return FulfillmentMode.delivery;
    if (selfPickup) return FulfillmentMode.selfPickup;
    return null;
  }
}

extension FulfillmentModeApi on FulfillmentMode {
  /// `delivery_mode` value the cart and order APIs take.
  String get apiValue =>
      this == FulfillmentMode.selfPickup ? 'self_pickup' : 'delivery';
}
