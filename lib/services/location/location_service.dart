import 'dart:async';
import 'dart:developer';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'address_label.dart';
import 'user_location_hive.dart';
import '../../model/user_location/user_location_model.dart';

class LocationService {
  
  /// Zepto/Blinkit-style "silent" auto-locate.
  ///
  /// Use this on first-load splash. It tries to fetch + store the device's
  /// current location BUT:
  ///   * Never opens the system Location settings screen
  ///   * Never opens the app settings screen
  ///   * Only triggers the OS permission prompt the FIRST time (when
  ///     status is `denied`, not `deniedForever`)
  ///
  /// Returns the resolved [UserLocation] when GPS was successfully read,
  /// or `null` for every "we can't get a location right now" case (service
  /// off, permission denied/deniedForever, timeout, geocoding failure).
  /// Callers can then fall back to the admin's default lat/lng.
  static Future<UserLocation?> tryAutoLocateSilent() async {
    try {
      // Bail if device-level Location services are off — we don't push
      // the user into the system settings on first launch.
      if (!await Geolocator.isLocationServiceEnabled()) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        // One-time native prompt; if user denies we silently fall back.
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 0,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final userLocation =
          await buildLocation(position.latitude, position.longitude);

      await HiveLocationHelper.setCurrentUserLocation(userLocation);
      return userLocation;
    } catch (e) {
      log('tryAutoLocateSilent failed: $e');
      return null;
    }
  }

  // In lib/utils/location/location_service.dart
  static Future<bool> ensureServiceAndPermission() async {
    bool servicesOn = await Geolocator.isLocationServiceEnabled();
    if (!servicesOn) {
      await Geolocator.openLocationSettings();
      servicesOn = await Geolocator.isLocationServiceEnabled();
      if (!servicesOn) return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      await openAppSettings();
      permission = await Geolocator.checkPermission();
    }

    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  static Future<UserLocation?> requestAndStoreLocationWithRetry() async {
    bool ready = await ensureServiceAndPermission();
    if (!ready) return null;

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 0,
          timeLimit: Duration(seconds: 10)
        ),
      );

      final userLocation =
          await buildLocation(position.latitude, position.longitude);

      await HiveLocationHelper.setCurrentUserLocation(userLocation);
      return userLocation;
    } catch (_) {
      // One controlled retry
      final readyAgain = await ensureServiceAndPermission();
      if (!readyAgain) return null;
      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 0,
            timeLimit: Duration(seconds: 15),
          ),
        );
        final userLocation =
            await buildLocation(position.latitude, position.longitude);

        await HiveLocationHelper.setCurrentUserLocation(userLocation);
        return userLocation;
      } catch (_) {
        return null;
      }
    }
  }

  static Future<UserLocation?> storeLocationFromCoordinates(
      {required String latitude, required String longitude}) async {
    try {
      final double lat = double.tryParse(latitude) ?? 0.0;
      final double lng = double.tryParse(longitude) ?? 0.0;

      // Empty names (geocoding failed) are retried by the home header.
      final userLocation = await buildLocation(lat, lng);

      // Store the determined location
      await HiveLocationHelper.setCurrentUserLocation(userLocation);
      return userLocation;

    } catch (e) {
      // Handle any errors during parsing or geocoding
      log("Error storing location from coordinates: $e");
      return null;
    }
  }

  /// Reverse-geocodes [lat]/[lng] into a [UserLocation] with readable names
  /// (area, city, one-line address). Plus codes and coordinates are dropped.
  /// Never throws: if geocoding fails the names are left empty so the
  /// coordinates are still kept and the header can retry later.
  static Future<UserLocation> buildLocation(double lat, double lng) async {
    Placemark p = const Placemark();
    try {
      p = AddressLabel.best(await placemarkFromCoordinates(lat, lng));
    } catch (e) {
      log('Reverse geocoding failed: $e');
    }
    return UserLocation(
      latitude: lat,
      longitude: lng,
      fullAddress: AddressLabel.fullAddressOf(p),
      area: AddressLabel.areaOf(p),
      city: p.locality ?? '',
      state: p.administrativeArea ?? '',
      country: p.country ?? '',
      pincode: p.postalCode ?? '',
      landmark: AddressLabel.isJunkToken(p.name) ? '' : (p.name ?? ''),
    );
  }

  static final Set<String> _renameTried = {};

  /// If the stored location has no readable name (old builds saved plus
  /// codes / coordinates, or geocoding failed offline), geocode it again
  /// once per coordinate pair and store the result.
  static Future<void> refreshNameIfMissing() async {
    final loc = getStoredLocation();
    if (!AddressLabel.needsName(loc)) return;
    final key = '${loc!.latitude},${loc.longitude}';
    if (!_renameTried.add(key)) return;
    final fresh = await buildLocation(loc.latitude, loc.longitude);
    if (AddressLabel.needsName(fresh)) return;
    final current = getStoredLocation();
    // User may have picked another place meanwhile.
    if (current == null ||
        current.latitude != loc.latitude ||
        current.longitude != loc.longitude) {
      return;
    }
    await HiveLocationHelper.setCurrentUserLocation(fresh);
  }

  /// Get stored location from Hive
  static UserLocation? getStoredLocation() {
    return HiveLocationHelper.getCurrentUserLocation();
  }

  /// Check if location is stored
  static bool hasStoredLocation() {
    return getStoredLocation() != null;
  }

  /// Store a specific location in Hive
  static Future<void> storeLocation(UserLocation location) async {
    await HiveLocationHelper.setCurrentUserLocation(location);
    await HiveLocationHelper.addToRecentLocations(location);
  }
} 