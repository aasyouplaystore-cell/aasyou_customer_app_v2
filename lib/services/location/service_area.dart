import 'package:flutter/foundation.dart';

import '../../model/user_location/user_location_model.dart';
import '../../screens/address_list_page/repo/check_delivery_zone_repo.dart';
import 'header_location.dart';

/// Whether the shops deliver to a location at all (`GET delivery-zone/check` -> `is_deliverable`), asked once
/// per coordinate pair and remembered for the session (#196). Product search needs it: `delivery-zone/products`
/// answers an empty list both for "no product matches" and for "nothing serves this place", and only the
/// second must show "We're not here yet".
///
/// null = not known (not asked yet, or the check failed): callers then show their normal content.
class ServiceArea {
  ServiceArea._();

  static final Map<String, bool> _known = {};

  /// Replaces the network check in tests.
  @visibleForTesting
  static Future<bool?> Function(UserLocation location)? checker;

  /// The remembered answer for [location], without asking.
  static bool? cachedFor(UserLocation? location) {
    final key = HeaderLocation.keyOf(location);
    return key == null ? null : _known[key];
  }

  /// The answer for [location]: the remembered one, else asks the backend (never throws).
  static Future<bool?> check(UserLocation location) async {
    final key = HeaderLocation.keyOf(location)!;
    final known = _known[key];
    if (known != null) return known;
    bool? served;
    try {
      served = await (checker ?? _ask)(location);
    } catch (_) {
      served = null;
    }
    if (served != null) _known[key] = served;
    return served;
  }

  static Future<bool?> _ask(UserLocation location) async {
    final result = await CheckDeliveryZoneRepository().checkDeliveryZone(
      latitude: location.latitude.toString(),
      longitude: location.longitude.toString(),
    );
    if (result.isEmpty) return null;
    return result.first.data?.isDeliverable;
  }

  @visibleForTesting
  static void reset() {
    _known.clear();
    checker = null;
  }
}
