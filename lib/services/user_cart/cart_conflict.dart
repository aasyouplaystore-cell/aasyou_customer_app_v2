import 'package:equatable/equatable.dart';

import '../../config/helper.dart';
import '../../model/user_cart_model/user_cart.dart';

/// `data.error_code` of a refused add (#94): a pickup-only shop's items cannot
/// share the cart with another shop's items.
const String cartPickupOnlyErrorCode = 'cart_pickup_only_single_store';

/// True when an add-to-cart answer's `data` (or a sync `failed_items[].details`)
/// is the pickup-only refusal.
bool isPickupOnlyCartRefusal(dynamic data) =>
    data is Map && data['error_code']?.toString() == cartPickupOnlyErrorCode;

/// The reason the server gave for the first item `POST user/cart/sync` refused
/// with the pickup-only rule ('' when it gave none), or null when it refused
/// none that way.
String? pickupOnlySyncRefusal(dynamic syncResponse) {
  if (syncResponse is! Map) return null;
  final data = syncResponse['data'];
  if (data is! Map) return null;
  final failed = data['failed_items'];
  if (failed is! List) return null;
  for (final item in failed) {
    if (item is Map && isPickupOnlyCartRefusal(item['details'])) {
      return parseString(item['reason']) ?? '';
    }
  }
  return null;
}

/// The server refused to add [items] (all from one shop) because a pickup-only
/// shop is involved. The app asks "Start a new cart?" and, on yes, clears the
/// cart and adds them again.
class PickupOnlyCartConflict extends Equatable {
  /// The refused items, never synced, ready to be added to an empty cart.
  final List<UserCart> items;

  /// The server's explanation (English).
  final String message;

  /// The pickup-only shop.
  final int? storeId;

  // Cart page pricing context of the add, reused for the retry.
  final int? addressId;
  final String? promoCode;
  final bool? rushDelivery;
  final bool? useWallet;
  final bool? isFromCartPage;

  /// Every conflict is new: two refusals in a row must both reach the UI.
  final int sequence;
  static int _counter = 0;

  PickupOnlyCartConflict({
    required this.items,
    required this.message,
    this.storeId,
    this.addressId,
    this.promoCode,
    this.rushDelivery,
    this.useWallet,
    this.isFromCartPage,
  }) : sequence = ++_counter;

  @override
  List<Object?> get props => [sequence];
}
