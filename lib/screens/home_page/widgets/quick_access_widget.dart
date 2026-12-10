import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/model/user_location/user_location_model.dart';
import 'package:aasyou/screens/address_list_page/model/get_address_list_model.dart';
import '../../../services/location/address_label.dart';
import '../../../services/location/location_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../services/location/user_location_hive.dart';
import 'package:aasyou/l10n/app_localizations.dart';

class RecentLocationsList extends StatelessWidget {
  final Function(UserLocation)? onLocationSelected;
  final bool showDeleteButton;

  const RecentLocationsList({
    super.key,
    this.onLocationSelected,
    this.showDeleteButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<dynamic>(HiveLocationHelper.boxName)
          .listenable(keys: [HiveLocationHelper.recentLocationsKey]),
      builder: (context, box, _) {
        final recentLocations = HiveLocationHelper.getRecentLocations();

        if (recentLocations.isEmpty) {
          return const SizedBox.shrink();
        }

        final ds = context.ds;
        // THIS IS THE FIX: Wrap in PostFrameWidget
        return PostFrameWidget(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: DsSpace.xs, bottom: DsSpace.xs),
                  child: Semantics(
                    header: true,
                    child: Text(
                      AppLocalizations.of(context)?.shopQuickAccess ?? 'Quick access',
                      style: DsText.cardTitle(ds).copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: recentLocations.length,
                  itemBuilder: (context, index) {
                    final location = recentLocations[index];

                    return Semantics(
                      container: true,
                      button: true,
                      label: '${AddressLabel.forHeader(location).title}, ${AddressLabel.cleanAddress(location.fullAddress)}',
                      excludeSemantics: true,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: DsSpace.xs + 2),
                        decoration: BoxDecoration(
                          color: ds.surface,
                          borderRadius: DsRadius.cardAll,
                          boxShadow: DsShadow.card(ds),
                          border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: DsRadius.cardAll,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () async {
                              UserLocation userLocation = UserLocation(
                                latitude: location.latitude,
                                longitude: location.longitude,
                                fullAddress: location.fullAddress.trim(),
                                area: location.area.trim(),
                                city: location.city.trim(),
                                state: location.state.trim(),
                                country: location.country.trim(),
                                pincode: location.pincode.trim(),
                                landmark: location.landmark.trim(),
                              );
                              await LocationService.storeLocation(userLocation);
                              if (context.mounted) {
                                GoRouter.of(context).pop({
                                  'location': location,
                                  'address': location.fullAddress,
                                });
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(DsSpace.md + 2),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(color: ds.surfaceMuted, shape: BoxShape.circle),
                                    child: Icon(TablerIcons.history, color: ds.textMuted, size: 22),
                                  ),
                                  const SizedBox(width: DsSpace.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AddressLabel.forHeader(location).title,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: ds.textStrong,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          AddressLabel.cleanAddress(location.fullAddress),
                                          style: DsText.caption(ds).copyWith(fontSize: 13),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class PostFrameWidget extends StatelessWidget {
  final Widget child;
  const PostFrameWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {});
    return child;
  }
}

String formatAddress(AddressListData address) {
  final parts = [
    address.addressLine1,
    address.addressLine2,
    address.city,
    address.state,
    address.zipcode,
    address.country,
  ].where((part) => part != null && part.trim().isNotEmpty).toList();

  return parts.join(', ');
}


enum AddressStatusType { work, home, other}

Widget statusIcon(AddressStatusType status) {
  switch (status) {
    case AddressStatusType.work:
      return const Icon(TablerIcons.building_skyscraper, color: Colors.grey, size: 20);
    case AddressStatusType.home:
      return const Icon(TablerIcons.home, color: Colors.grey,size: 20,);
    case AddressStatusType.other:
      return const Icon(TablerIcons.map_pin, color: Colors.grey, size: 20,);
  }
}