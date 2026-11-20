import '../config/helper.dart';

/// How a shop hands over orders (#94): delivery only, self pickup only, or both.
///
/// Read from a store object's `allow_self_pickup`, `allow_home_delivery` and
/// `fulfilment_mode`. A server older than #94 sends no delivery flag; every
/// shop delivered then, so a missing flag means delivery is allowed.
class StoreFulfilment {
  final bool allowSelfPickup;
  final bool allowHomeDelivery;

  /// 'delivery' | 'pickup' | 'both'.
  final String mode;

  const StoreFulfilment._(this.allowSelfPickup, this.allowHomeDelivery, this.mode);

  static const Set<String> modes = {'delivery', 'pickup', 'both'};

  factory StoreFulfilment.fromJson(Map<String, dynamic> json) {
    final String? sent = parseString(json['fulfilment_mode'])?.trim().toLowerCase();
    final String? serverMode = modes.contains(sent) ? sent : null;
    final bool pickup = parseBool(json['allow_self_pickup']) ??
        (serverMode == 'pickup' || serverMode == 'both');
    final bool delivery = parseBool(json['allow_home_delivery']) ?? (serverMode != 'pickup');
    return StoreFulfilment._(pickup, delivery, serverMode ?? modeFor(pickup: pickup, delivery: delivery));
  }

  /// Same rule as the server's Store::fulfilmentMode().
  static String modeFor({required bool pickup, required bool delivery}) {
    if (pickup && !delivery) return 'pickup';
    return pickup ? 'both' : 'delivery';
  }

  /// The shop never delivers: its items cannot share a cart with another shop.
  bool get isPickupOnly => !allowHomeDelivery;
}
