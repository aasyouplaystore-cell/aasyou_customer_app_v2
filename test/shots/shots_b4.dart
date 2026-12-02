// B4 shot support: a stand-in for the Google map (the plugin draws a native platform view, which a widget
// test cannot show) and the list of B4 shots, including the ones that need a tap first (sheet open, form
// open, dialog open).
import 'dart:math' as math;

import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
// ignore: depend_on_referenced_packages
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

import 'shot_app.dart';

/// Replaces the maps platform with one that draws a street-grid stand-in and never talks to a native view,
/// and makes the geocoder name the spot (the harness default answers with no place).
void installB4ShotPlatform() {
  GoogleMapsFlutterPlatform.instance = _FakeMaps();
  GeocodingPlatform.instance = _FakeGeocoding();
}

/// The device geocoder, answering every coordinate with one Jaipur address.
class _FakeGeocoding extends GeocodingPlatform {
  @override
  Future<List<Placemark>> placemarkFromCoordinates(double latitude, double longitude,
          {String? localeIdentifier}) async =>
      const [
        Placemark(
          name: 'Near Hanuman Mandir',
          street: 'B-42, Shanti Nagar',
          isoCountryCode: 'IN',
          country: 'India',
          postalCode: '302001',
          administrativeArea: 'Rajasthan',
          subAdministrativeArea: 'Jaipur',
          locality: 'Jaipur',
          subLocality: 'C-Scheme',
          thoroughfare: 'Shanti Nagar',
          subThoroughfare: 'B-42',
        ),
      ];
}

class _FakeMaps extends MethodChannelGoogleMapsFlutter {
  @override
  Future<void> init(int mapId) async {}

  // The real map reports "idle" once it has settled; the picker checks the delivery zone then.
  @override
  Stream<CameraIdleEvent> onCameraIdle({required int mapId}) =>
      Stream.fromFuture(Future<CameraIdleEvent>.delayed(const Duration(milliseconds: 400), () => CameraIdleEvent(mapId)));

  @override
  void dispose({required int mapId}) {}

  @override
  Future<void> updateMapConfiguration(MapConfiguration configuration, {required int mapId}) async {}

  @override
  Future<void> updateMapOptions(Map<String, dynamic> optionsUpdate, {required int mapId}) async {}

  @override
  Future<void> updateMarkers(MarkerUpdates markerUpdates, {required int mapId}) async {}

  @override
  Future<void> updatePolygons(PolygonUpdates polygonUpdates, {required int mapId}) async {}

  @override
  Future<void> updatePolylines(PolylineUpdates polylineUpdates, {required int mapId}) async {}

  @override
  Future<void> updateCircles(CircleUpdates circleUpdates, {required int mapId}) async {}

  @override
  Future<void> updateHeatmaps(HeatmapUpdates heatmapUpdates, {required int mapId}) async {}

  @override
  Future<void> updateTileOverlays({required Set<TileOverlay> newTileOverlays, required int mapId}) async {}

  @override
  Future<void> updateClusterManagers(ClusterManagerUpdates clusterManagerUpdates, {required int mapId}) async {}

  @override
  Future<void> clearTileCache(TileOverlayId tileOverlayId, {required int mapId}) async {}

  @override
  Future<LatLngBounds> getVisibleRegion({required int mapId}) async =>
      LatLngBounds(southwest: const LatLng(26.90, 75.77), northeast: const LatLng(26.93, 75.80));

  @override
  Future<void> showMarkerInfoWindow(MarkerId markerId, {required int mapId}) async {}

  @override
  Future<void> hideMarkerInfoWindow(MarkerId markerId, {required int mapId}) async {}

  @override
  Future<bool> isMarkerInfoWindowShown(MarkerId markerId, {required int mapId}) async => false;

  @override
  Future<double> getZoomLevel({required int mapId}) async => 17;

  @override
  Future<void> updateGroundOverlays(GroundOverlayUpdates groundOverlayUpdates, {required int mapId}) async {}

  @override
  Future<void> animateCamera(CameraUpdate cameraUpdate, {required int mapId}) async {}

  @override
  Future<void> moveCamera(CameraUpdate cameraUpdate, {required int mapId}) async {}

  @override
  Future<void> setMapStyle(String? mapStyle, {required int mapId}) async {}

  @override
  Future<ScreenCoordinate> getScreenCoordinate(LatLng latLng, {required int mapId}) async =>
      const ScreenCoordinate(x: 206, y: 400);

  @override
  Future<LatLng> getLatLng(ScreenCoordinate screenCoordinate, {required int mapId}) async =>
      const LatLng(26.9124, 75.7873);

  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) {
    return _MapStandIn(
      dark: (mapConfiguration.style ?? '').isNotEmpty,
      zone: mapObjects.polygons.isNotEmpty,
      onCreated: () => onPlatformViewCreated(creationId),
    );
  }
}

class _MapStandIn extends StatefulWidget {
  const _MapStandIn({required this.dark, required this.zone, required this.onCreated});

  final bool dark;
  final bool zone;
  final VoidCallback onCreated;

  @override
  State<_MapStandIn> createState() => _MapStandInState();
}

class _MapStandInState extends State<_MapStandIn> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onCreated());
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _MapPainter(dark: widget.dark, zone: widget.zone),
        child: const SizedBox.expand(),
      );
}

/// A calm made-up city map: blocks, streets, a park, a river and (for delivery zones) a coverage polygon.
class _MapPainter extends CustomPainter {
  _MapPainter({required this.dark, required this.zone});

  final bool dark;
  final bool zone;

  @override
  void paint(Canvas canvas, Size size) {
    final ground = dark ? const Color(0xFF1B2230) : const Color(0xFFEFF0EC);
    final block = dark ? const Color(0xFF232C3B) : const Color(0xFFE6E8E1);
    final street = dark ? const Color(0xFF3A4455) : Colors.white;
    final park = dark ? const Color(0xFF1E3A2C) : const Color(0xFFCFE8C9);
    final water = dark ? const Color(0xFF1F3A57) : const Color(0xFFBFD9EE);
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final rng = math.Random(7);
    const step = 62.0;
    for (var x = 0.0; x < size.width; x += step) {
      for (var y = 0.0; y < size.height; y += step) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 6, y + 6, step - 12 - rng.nextInt(8), step - 12 - rng.nextInt(8)),
              const Radius.circular(4)),
          Paint()..color = block,
        );
      }
    }
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width * 0.58, size.height * 0.18, size.width * 0.34, size.height * 0.16),
            const Radius.circular(10)),
        Paint()..color = park);
    final river = Path()
      ..moveTo(0, size.height * 0.62)
      ..cubicTo(size.width * 0.3, size.height * 0.52, size.width * 0.6, size.height * 0.72, size.width,
          size.height * 0.6);
    canvas.drawPath(
        river,
        Paint()
          ..color = water
          ..style = PaintingStyle.stroke
          ..strokeWidth = 26
          ..strokeCap = StrokeCap.round);
    final road = Paint()
      ..color = street
      ..strokeWidth = 7;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), road);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), road);
    }
    canvas.drawLine(Offset(0, size.height * 0.3), Offset(size.width, size.height * 0.45), road..strokeWidth = 12);
    if (zone) {
      final c = Offset(size.width / 2, size.height / 2);
      final poly = Path()
        ..moveTo(c.dx - 120, c.dy - 20)
        ..lineTo(c.dx - 60, c.dy - 90)
        ..lineTo(c.dx + 70, c.dy - 80)
        ..lineTo(c.dx + 130, c.dy + 10)
        ..lineTo(c.dx + 60, c.dy + 90)
        ..lineTo(c.dx - 80, c.dy + 80)
        ..close();
      canvas.drawPath(poly, Paint()..color = const Color(0x22C2410C));
      canvas.drawPath(
          poly,
          Paint()
            ..color = const Color(0xFFC2410C)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) => old.dark != dark || old.zone != zone;
}

/// One B4 shot: the [screen] it starts from, its file name and what the test does before the picture.
class B4Shot {
  const B4Shot(this.name, this.screen, {this.prepare});

  final String name;
  final ShotScreen screen;
  final Future<void> Function(WidgetTester tester)? prepare;
}

/// Every B4 picture. The plain ones are also [ShotScreen] values (so the generic shot test takes them too).
final List<B4Shot> kB4Shots = [
  const B4Shot('store', ShotScreen.store),
  const B4Shot('store-full', ShotScreen.storeFull),
  const B4Shot('store-closed', ShotScreen.storeClosed),
  B4Shot('store-reviews', ShotScreen.store, prepare: (tester) async {
    await tester.tap(find.textContaining('Reviews').first, warnIfMissed: false);
  }),
  const B4Shot('stores-tab', ShotScreen.storesTab),
  const B4Shot('checkout-address', ShotScreen.checkoutAddress),
  B4Shot('address-delete', ShotScreen.checkoutAddress, prepare: (tester) async {
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Delete').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }),
  B4Shot('location-sheet', ShotScreen.home, prepare: (tester) async {
    await tester.tap(find.text('C-Scheme').first, warnIfMissed: false);
  }),
  const B4Shot('location-picker', ShotScreen.locationPicker),
  const B4Shot('address-add', ShotScreen.addressAdd),
  B4Shot('address-form', ShotScreen.addressAdd, prepare: (tester) async {
    final redesigned = find.byType(DsButton);
    await tester.tap((redesigned.evaluate().isNotEmpty ? redesigned : find.byType(ElevatedButton)).first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 1000));
  }),
  const B4Shot('delivery-zones', ShotScreen.deliveryZones),
  const B4Shot('delivery-zone-detail', ShotScreen.deliveryZoneDetail),
];
