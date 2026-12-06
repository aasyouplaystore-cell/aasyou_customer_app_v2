import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../model/user_location/user_location_model.dart';
import 'user_location_hive.dart';

/// The ONE delivery location the whole customer app runs off (owner bug #196, Dec 2026: "sab ek hi header
/// se operate chahiye"): the "Deliver to" pick of the home header, stored in Hive `userLocationBox` under
/// `user_location`. Home, Markets, Stores, search and the market pages read it from here, send its
/// latitude / longitude with every location-scoped list request, and show the "choose your location" state
/// while it is missing, instead of calling an endpoint that answers with every place's data when the
/// coordinates are left out (`GET market-categories` does).
class HeaderLocation {
  HeaderLocation._();

  /// The chosen location, or null when none is chosen yet (or the box is not open).
  static UserLocation? current() {
    if (!Hive.isBoxOpen(HiveLocationHelper.boxName)) return null;
    final value = Hive.box<dynamic>(HiveLocationHelper.boxName).get(HiveLocationHelper.currentLocationKey);
    return value is UserLocation ? value : null;
  }

  static bool get isSet => current() != null;

  /// What decides "the location changed, fetch again": the coordinates only, so a name refresh of the same
  /// point (LocationService.refreshNameIfMissing) does not refetch every tab.
  static String? keyOf(UserLocation? location) =>
      location == null ? null : '${location.latitude},${location.longitude}';

  /// The query every location-scoped list request carries.
  static Map<String, String> queryOf(UserLocation location) => {
        'latitude': location.latitude.toString(),
        'longitude': location.longitude.toString(),
      };

  /// [queryOf] the chosen location. Throws [NoHeaderLocation] when none is chosen, so a repository never
  /// sends a request without coordinates.
  static Map<String, String> requireQuery() {
    final location = current();
    if (location == null) throw const NoHeaderLocation();
    return queryOf(location);
  }

  /// Notifies when the stored location is written (the header's sheet, the map picker, a saved address).
  static ValueListenable<Box<dynamic>> listenable() => Hive.box<dynamic>(HiveLocationHelper.boxName)
      .listenable(keys: [HiveLocationHelper.currentLocationKey]);
}

/// Thrown by a repository asked for location-scoped data while no delivery location is chosen (the request
/// is not sent).
class NoHeaderLocation implements Exception {
  const NoHeaderLocation();

  @override
  String toString() => 'No delivery location chosen';
}
