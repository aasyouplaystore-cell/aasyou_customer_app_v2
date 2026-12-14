import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/config/global.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/home_page/widgets/saved_address_list_widget.dart';
import '../../../config/constant.dart';
import '../../../services/location/places_search_session.dart';
import '../../../utils/widgets/custom_toast.dart';
import '../../address_list_page/bloc/get_address_list_bloc/get_address_list_bloc.dart';
import 'package:aasyou/config/app_locales.dart';

class LocationBottomSheet extends StatefulWidget {
  const LocationBottomSheet({super.key});

  @override
  State<LocationBottomSheet> createState() => _LocationBottomSheetState();
}

class _LocationBottomSheetState extends State<LocationBottomSheet>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  List<dynamic> _locationSuggestions = [];
  bool _isSearching = false;
  // One Places session per search + typing debounce (map bill).
  final PlacesSearchSession _placesSession = PlacesSearchSession();
  bool _isLoadingCurrentLocation = false;
  String? _currentLocationAddress;
  LatLng? _currentLocation;

  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _animationController.forward();
    _getCurrentLocation();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Ensure latest addresses are available for quick access section
      context.read<GetAddressListBloc>().add(FetchUserAddressList());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _placesSession.dispose();
    _searchFocusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    // The user can close the sheet while GPS / geocoding is still running (up to 25s): every step after an
    // await checks [mounted] first - setState on a closed sheet is a null-check crash in release builds.
    setState(() {
      _isLoadingCurrentLocation = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return;
      if (!serviceEnabled) {
        setState(() {
          _isLoadingCurrentLocation = false;
        });
        _showErrorSnackBar(AppLocalizations.of(context)!.enableLocation);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (!mounted) return;

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        setState(() {
          _isLoadingCurrentLocation = false;
        });
        _showErrorSnackBar(AppLocalizations.of(context)!.permissionDenied);
        return;
      }

      // Resilient fetch: try fresh GPS first with a generous timeout, and
      // fall back to the last-known position if the GPS cold-start times out
      // (common indoors / weak signal). Either way we return SOMETHING so the
      // user isn't left staring at a broken button.
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 0,
            timeLimit: Duration(seconds: 25),
          ),
        );
      } catch (_) {
        position = await Geolocator.getLastKnownPosition();
        if (position == null) rethrow;
      }

      _currentLocation = LatLng(position.latitude, position.longitude);

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        _currentLocationAddress = [
          place.street,
          place.subLocality,
          place.locality,
          place.administrativeArea,
        ].where((element) => element != null && element.isNotEmpty).join(', ');
      } else {
        _currentLocationAddress = AppLocales.current.currentLocation;
      }

      if (!mounted) return;
      setState(() {
        _isLoadingCurrentLocation = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingCurrentLocation = false;
      });
      _showErrorSnackBar(AppLocales.current.shopFailedToGetCurrentLocation);
    }
  }

  /// Search field typing: the spinner shows and old suggestions go at once,
  /// as before, but the request waits until typing pauses.
  void _onSearchChanged(String value) {
    if (value.length < PlacesSearchSession.minChars) {
      _placesSession.cancel();
      setState(() {
        _locationSuggestions.clear();
        _isSearching = false;
      });
      return;
    }
    setState(() {
      _isSearching = true;
      _locationSuggestions.clear();
    });
    _placesSession.debounced(() => _searchPlaces(value));
  }

  Future<void> _searchPlaces(String query) async {
    if (query.isEmpty || !mounted) return;

    final ticket = _placesSession.startRequest();
    setState(() {
      _isSearching = true;
      _locationSuggestions.clear();
    });

    try {
      final dio = Dio();

      final response = await dio.post(
        'https://places.googleapis.com/v1/places:autocomplete',
        data: {
          'input': query,
          'sessionToken': _placesSession.autocompleteToken,
          "includeQueryPredictions": true,
          // #168: includedRegionCodes is a top-level field; inside locationRestriction Google answers 400 and no
          // suggestion ever showed while country validation was on.
          if (AppHelpers.countryValidationEnable)
            "includedRegionCodes": AppHelpers.allowedCountries.map((c) => c.toLowerCase()).toList()
        },
        options: Options(
          headers: {
            'X-Goog-Api-Key': Platform.isAndroid
                ? AppConstant.androidMapKey
                : AppConstant.iosMapKey,
            'X-Goog-FieldMask': 'suggestions.placePrediction.text,suggestions.placePrediction.placeId,suggestions.placePrediction.structuredFormat',
            'Content-Type': 'application/json',
            if (Platform.isIOS)
              'X-IOS-Bundle-Identifier': AppConstant.packageName,
          },
        ),
      );

      // A newer request (or a cleared field) owns the list now.
      if (!mounted || !_placesSession.isCurrent(ticket)) return;

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        final rawSuggestions = data['suggestions'] as List<dynamic>? ?? [];

        final List<LocationSuggestion> parsedSuggestions = [];

        for (final item in rawSuggestions) {
          final pred = item['placePrediction'] as Map<String, dynamic>?;
          if (pred == null) continue;

          final textMap = pred['text'] as Map<String, dynamic>?;
          final fullText = textMap?['text'] as String? ?? '';

          // Better: use structuredFormat when available (more reliable for main + secondary)
          final structured = pred['structuredFormat'] as Map<String, dynamic>?;
          final mainText = structured?['mainText']?['text'] as String? ?? '';
          final secondaryText = structured?['secondaryText']?['text'] as String? ?? '';

          final display = mainText.isNotEmpty ? mainText : fullText;
          final address = secondaryText.isNotEmpty
              ? '$mainText, $secondaryText'
              : fullText;

          parsedSuggestions.add(LocationSuggestion(
            placeId: pred['placeId'] as String?,
            displayName: display,
            address: address,
            latLng: const LatLng(0, 0),
          ));
        }

        setState(() {
          _locationSuggestions = parsedSuggestions;
          _isSearching = false;
        });
      }
    } catch (e) {
      log('No Result Found ${e.toString()}');
      if (!mounted || !_placesSession.isCurrent(ticket)) return;
      setState(() {
        _isSearching = false;
      });
      _showErrorSnackBar(AppLocales.current.shopNoResultFound);
    }
  }

  Future<void> _getPlaceDetails(String placeId, String fallbackAddress) async {
    // This pick ends the Places session: no more suggestions for it, and its
    // token goes on the details call, then a new search starts a new one.
    _placesSession.cancel();
    final String? sessionToken = _placesSession.takeDetailsToken();
    setState(() {
      _isSearching = true;
    });

    try {
      final dio = Dio();

      final response = await dio.get(
        'https://places.googleapis.com/v1/places/$placeId',  // ← modern endpoint + placeId in path
        queryParameters: {
          if (sessionToken != null) 'sessionToken': sessionToken,
        },
        options: Options(
          headers: {
            'X-Goog-Api-Key': Platform.isAndroid
                ? AppConstant.androidMapKey
                : AppConstant.iosMapKey,
            'X-Goog-FieldMask': 'location,formattedAddress',  // only request what you need
            'Content-Type': 'application/json',
            // Optional: 'Referer': 'com.aasyou.user',  // usually not required for server-side calls
          },
        ),
      );

      // The sheet may have been closed while the request ran.
      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // In Places API (New), there's no "status" field like legacy → success = 200 + data present
        final locationMap = data['location'] as Map<String, dynamic>?;
        final formattedAddress = data['formattedAddress'] as String? ?? fallbackAddress;

        if (locationMap != null) {
          final double latitude = (locationMap['latitude'] as num?)?.toDouble() ?? 0.0;
          final double longitude = (locationMap['longitude'] as num?)?.toDouble() ?? 0.0;

          setState(() {
            _isSearching = false;
          });

          _selectLocation(latitude, longitude, formattedAddress);
        } else {
          setState(() {
            _isSearching = false;
          });
          _showErrorSnackBar(AppLocales.current.shopLocationDataNotAvailable);
        }
      } else {
        setState(() {
          _isSearching = false;
        });
        _showErrorSnackBar(AppLocales.current.shopFailedToFetchLocationDetails(response.statusCode ?? 0));
      }
    } catch (e) {
      log('Place details error: $e');
      if (!mounted) return;
      setState(() {
        _isSearching = false;
      });
      _showErrorSnackBar(AppLocales.current.shopErrorFetchingDetails('$e'));
    }
  }

  void _selectLocation(double latitude, double longitude, String address) {
    Navigator.of(context).pop();

    GoRouter.of(context).push(
      AppRoutes.locationPicker,
      extra: {
        'lat': latitude,
        'lng': longitude,
        'address': address,
        'isFromAddressPage': false,
        'isEdit': false
      },
    );
  }

  void _useCurrentLocation() {
    if (_currentLocation != null && _currentLocationAddress != null) {
      _selectLocation(
        _currentLocation!.latitude,
        _currentLocation!.longitude,
        _currentLocationAddress!,
      );
    }
  }

  /// User-tap handler — always fetch fresh location (the init-time fetch
  /// may have timed out / been denied / not yet completed). After fetch
  /// succeeds, use the resolved address.
  Future<void> _handleUseCurrentLocationTap() async {
    if (_isLoadingCurrentLocation) return; // prevent double-fire while fetching
    await _getCurrentLocation();
    if (!mounted) return;
    if (_currentLocation != null && _currentLocationAddress != null) {
      _useCurrentLocation();
    }
  }

  void _showErrorSnackBar(String message) {
    ToastManager.show(
        context: context,
        message: message,
        type: ToastType.error
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1 - _slideAnimation.value) * 300),
          child: Container(
            decoration: BoxDecoration(
              color: context.ds.bg,
              borderRadius: DsRadius.sheetTop,
            ),
            child: Column(
              children: [
                _buildHeader(),
                _buildSearchSection(),
                const SizedBox(height: DsSpace.md),

                if(AppHelpers.isDemo)
                  demoModeLocationNote(),

                // Scrollable content:
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        if (_searchController.text.isNotEmpty && _locationSuggestions.isNotEmpty)
                          _buildSearchResults()
                        else
                          _buildCurrentLocationSection(),

                        const SizedBox(height: DsSpace.lg),
                        const SavedAddressListWidget(),
                        const SizedBox(height: DsSpace.xxl),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    final ds = context.ds;
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: const EdgeInsets.fromLTRB(DsSpace.xl, DsSpace.xl, DsSpace.xl, DsSpace.md),
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(
          header: true,
          child: Text(
            AppLocalizations.of(context)!.selectDeliveryLocation,
            style: DsText.sectionTitle(ds),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    final ds = context.ds;
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
        child: DsSearchField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          hint: AppLocalizations.of(context)!.searchForAreaStreet,
          trailing: _isSearching
              ? const Padding(
                  padding: EdgeInsets.all(DsSpace.md + 2),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                )
              : _searchController.text.isNotEmpty
                  ? IconButton(
                      tooltip: AppLocalizations.of(context)?.a11yClearText,
                      icon: Icon(Icons.close, color: ds.textMuted),
                      onPressed: () {
                        _searchController.clear();
                        _placesSession.cancel();
                        setState(() {
                          _locationSuggestions.clear();
                        });
                      },
                    )
                  : null,
          onChanged: _onSearchChanged,
        ),
      ),
    );
  }

  Widget demoModeLocationNote() {
    final ds = context.ds;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: DsSpace.md),
      color: ds.errorSoft,
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.sm),
      child: Text(
        AppHelpers.demoModeLocationMessage,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12.5, color: ds.error, height: 1.3),
      ),
    );
  }

  Widget _buildSearchResults() {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.lg, DsSpace.lg, 0),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 400),
        decoration: BoxDecoration(
          color: ds.surface,
          borderRadius: DsRadius.cardAll,
          boxShadow: DsShadow.card(ds),
          border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: _locationSuggestions.length,
          separatorBuilder: (context, index) => Divider(height: 1, indent: 64, color: ds.divider),
          itemBuilder: (context, index) {
            final suggestion = _locationSuggestions[index];
            return InkWell(
              onTap: () {
                if (suggestion.placeId != null) {
                  _getPlaceDetails(suggestion.placeId!, suggestion.address);
                }
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 60),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.md),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: ds.surfaceMuted, shape: BoxShape.circle),
                        child: Icon(TablerIcons.map_pin, color: ds.textMuted, size: 18),
                      ),
                      const SizedBox(width: DsSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              suggestion.displayName,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: ds.textStrong,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              suggestion.address,
                              style: DsText.caption(ds),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: ds.textMuted, size: 22),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCurrentLocationSection() {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    Widget row({
      required IconData icon,
      required String label,
      required VoidCallback? onTap,
      Widget? trailing,
    }) {
      return Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.sm),
              child: Row(
                children: [
                  Icon(icon, color: ds.brandText, size: 24),
                  const SizedBox(width: DsSpace.md),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ds.brandText),
                    ),
                  ),
                  trailing ?? Icon(Icons.chevron_right_rounded, size: 22, color: ds.textMuted),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
        child: DsCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              row(
                icon: TablerIcons.focus_2,
                label: l10n.useCurrentLocation,
                onTap: _isLoadingCurrentLocation ? null : _handleUseCurrentLocationTap,
                trailing: _isLoadingCurrentLocation
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: ds.brandText),
                      )
                    : null,
              ),
              if (Global.userData != null) ...[
                Divider(height: 1, indent: DsSpace.lg, endIndent: DsSpace.lg, color: ds.divider),
                row(
                  icon: TablerIcons.plus,
                  label: l10n.addNewAddress,
                  onTap: () {
                    GoRouter.of(context).push(
                      AppRoutes.locationPicker,
                      extra: {
                        'isFromAddressPage': true,
                        'isEdit': false
                      },
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class LocationSuggestion {
  final LatLng? latLng;
  final String address;
  final String displayName;
  final String? placeId;

  LocationSuggestion({
    this.latLng,
    required this.address,
    required this.displayName,
    this.placeId,
  });
}