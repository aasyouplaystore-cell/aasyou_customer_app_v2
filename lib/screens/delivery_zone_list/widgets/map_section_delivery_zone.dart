import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../config/helper.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../model/delivery_zone_detail_model.dart';
import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/l10n/app_localizations.dart';

Widget buildMapSection({required BuildContext context, required DeliveryZoneDetailData zone}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  // Parse center coordinates
  LatLng? centerPosition;
  if (zone.centerLatitude != null && zone.centerLongitude != null) {
    try {
        centerPosition = LatLng(
          double.parse(zone.centerLatitude!.trim()),
          double.parse(zone.centerLongitude!.trim()),
        );
    } catch (e) {
      log('Error parsing coordinates: $e');
    }
  }

  // Default position if parsing fails
  final position = centerPosition ?? const LatLng(23.1217, 69.9956);

  final ds = context.ds;
  return Container(
    height: 250,
    decoration: BoxDecoration(
      color: ds.surfaceMuted,
      borderRadius: DsRadius.cardAll,
      border: Border.all(color: ds.divider, width: 1),
    ),
    child: ClipRRect(
      borderRadius: DsRadius.cardAll,
      child: _MapWidget(
        zone: zone,
        centerPosition: position,
        isDark: isDark,
      ),
    ),
  );
}

// Separate StatefulWidget for map management
class _MapWidget extends StatefulWidget {
  final DeliveryZoneDetailData zone;
  final LatLng centerPosition;
  final bool isDark;

  const _MapWidget({
    required this.zone,
    required this.centerPosition,
    required this.isDark,
  });

  @override
  State<_MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<_MapWidget> {
  GoogleMapController? _mapController;
  final MapType _currentMapType = MapType.normal;
  final Set<Polygon> _polygons = {};
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _setupMapElements();
  }

  void _setupMapElements() {
    // Add center marker
    _markers.add(
      Marker(
        markerId: const MarkerId('center'),
        position: widget.centerPosition,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: InfoWindow(
          title: widget.zone.name ?? AppLocales.current.cmnZoneCenter,
          snippet: AppLocales.current.cmnZoneCenterPoint,
        ),
      ),
    );


    if (widget.zone.boundaryJson != null) {
      List<LatLng> polygonPoints = [];
      try {
        for (var point in widget.zone.boundaryJson!) {
          polygonPoints.add(LatLng(point.lat!, point.lng!));
        }

        if (polygonPoints.isNotEmpty) {
          _polygons.add(
            Polygon(
              polygonId: const PolygonId('boundary'),
              points: polygonPoints,
              fillColor: DsPalette.light.brand.withValues(alpha: 0.1),
              strokeColor: DsPalette.light.brand,
              strokeWidth: 2,
            ),
          );
        }
      } catch (e) {
        log('Error creating boundary polygon: $e');
      }
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

// void _toggleMapType() {

  void _openFullScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _FullScreenMap(
          zone: widget.zone,
          centerPosition: widget.centerPosition,
          isDark: widget.isDark,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Stack(
      children: [
        GoogleMap(
          onMapCreated: _onMapCreated,
          initialCameraPosition: CameraPosition(
            target: widget.centerPosition,
            zoom: _calculateZoomLevel(widget.zone.radiusKm ?? 10),
          ),
          mapType: _currentMapType,
          markers: _markers,
          polygons: _polygons,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          compassEnabled: true,
          rotateGesturesEnabled: false,
          scrollGesturesEnabled: false,
          tiltGesturesEnabled: false,
          zoomGesturesEnabled: false,
          style: widget.isDark ? darkMapStyle : null,
        ),

// // Map type toggle

        // Fullscreen button
        Positioned(
          bottom: 12,
          right: 12,
          child: Semantics(
            button: true,
            label: AppLocalizations.of(context)?.addrFullScreenMap ?? 'Open full screen map',
            excludeSemantics: true,
            onTap: _openFullScreen,
            child: Container(
              width: DsSize.tapTarget,
              height: DsSize.tapTarget,
              decoration: BoxDecoration(
                color: ds.surface,
                shape: BoxShape.circle,
                boxShadow: DsShadow.floating(ds),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _openFullScreen,
                child: Icon(Icons.fullscreen_rounded, color: ds.textStrong, size: 24),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Calculate appropriate zoom level based on radius
  double _calculateZoomLevel(double radiusKm) {
    if (radiusKm <= 1) return 14;
    if (radiusKm <= 3) return 13;
    if (radiusKm <= 5) return 12;
    if (radiusKm <= 10) return 11;
    if (radiusKm <= 20) return 10;
    return 9;
  }
}

// Full screen map view
class _FullScreenMap extends StatefulWidget {
  final DeliveryZoneDetailData zone;
  final LatLng centerPosition;
  final bool isDark;

  const _FullScreenMap({
    required this.zone,
    required this.centerPosition,
    required this.isDark,
  });

  @override
  State<_FullScreenMap> createState() => _FullScreenMapState();
}

class _FullScreenMapState extends State<_FullScreenMap> {
  GoogleMapController? _mapController;
  final MapType _currentMapType = MapType.normal;
  final Set<Circle> _circles = {};
  final Set<Polygon> _polygons = {};
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _setupMapElements();
  }

  void _setupMapElements() {
    // Add center marker
    _markers.add(
      Marker(
        markerId: const MarkerId('center'),
        position: widget.centerPosition,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: InfoWindow(
          title: widget.zone.name ?? AppLocales.current.cmnZoneCenter,
          snippet: AppLocales.current.cmnZoneCenterPoint,
        ),
      ),
    );

    if (widget.zone.radiusKm != null) {
      _circles.add(
        Circle(
          circleId: const CircleId('coverage'),
          center: widget.centerPosition,
          radius: (widget.zone.radiusKm! * 1000),
          fillColor: DsPalette.light.brand.withValues(alpha: 0.15),
          strokeColor: DsPalette.light.brand,
          strokeWidth: 2,
        ),
      );
    }

    if (widget.zone.boundaryJson != null) {
      List<LatLng> polygonPoints = [];
      try {
        for (var point in widget.zone.boundaryJson!) {
          polygonPoints.add(LatLng(point.lat!, point.lng!));
        }

        if (polygonPoints.isNotEmpty) {
          _polygons.add(
            Polygon(
              polygonId: const PolygonId('boundary'),
              points: polygonPoints,
              fillColor: DsPalette.light.brand.withValues(alpha: 0.1),
              strokeColor: DsPalette.light.brand,
              strokeWidth: 2,
            ),
          );
        }
      } catch (e) {
        log('Error creating boundary polygon: $e');
      }
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: widget.centerPosition,
              zoom: _calculateZoomLevel(widget.zone.radiusKm ?? 10),
            ),
            mapType: _currentMapType,
            markers: _markers,
            // circles: _circles,
            polygons: _polygons,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: true,
            compassEnabled: true,
            style: widget.isDark ? darkMapStyle : null,
          ),

          // Close button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: context.ds.surface,
                      shape: BoxShape.circle,
                      boxShadow: DsShadow.floating(context.ds),
                    ),
                    child: IconButton(
                      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                      icon: Icon(Icons.close, color: context.ds.textStrong),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _calculateZoomLevel(double radiusKm) {
    if (radiusKm <= 1) return 14;
    if (radiusKm <= 3) return 13;
    if (radiusKm <= 5) return 12;
    if (radiusKm <= 10) return 11;
    if (radiusKm <= 20) return 10;
    return 9;
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}