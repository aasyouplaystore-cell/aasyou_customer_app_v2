import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/model/user_location/user_location_model.dart';
import 'package:aasyou/screens/address_list_page/bloc/get_address_list_bloc/get_address_list_bloc.dart';
import 'package:aasyou/screens/address_list_page/model/get_address_list_model.dart';
import 'package:aasyou/screens/home_page/widgets/quick_access_widget.dart';
import 'package:aasyou/screens/address_list_page/widgets/address_card.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../../../l10n/app_localizations.dart';
import '../../../router/app_routes.dart';
import '../../../services/location/location_service.dart';

class SavedAddressListWidget extends StatelessWidget {
  final Function(UserLocation)? onLocationSelected;
  final bool showDeleteButton;

  const SavedAddressListWidget({
    super.key,
    this.onLocationSelected,
    this.showDeleteButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetAddressListBloc, GetAddressListState>(
      builder: (context, state) {
        if (state is GetAddressListLoading) {
          return const CustomCircularProgressIndicator();
        }
        if (state is! GetAddressListLoaded || state.addressList.isEmpty) {
          return const RecentLocationsList();
        }

        final addresses = state.addressList;
        final ds = context.ds;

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
                      AppLocalizations.of(context)!.savedAddresses,
                      style: DsText.cardTitle(ds).copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                for (final address in addresses)
                  AddressCard(
                    addressType: address.addressType,
                    address: formatAddress(address),
                    maxLines: 2,
                    onTap: () async {
                      final double? latitude = double.tryParse(address.latitude ?? '');
                      final double? longitude = double.tryParse(address.longitude ?? '');

                      if (latitude == null || longitude == null) {
                        return;
                      }
                      final formattedAddress = formatAddress(address);
                      final userLocation = UserLocation(
                        latitude: latitude,
                        longitude: longitude,
                        fullAddress: formattedAddress,
                        area: address.addressLine1?.trim() ?? '',
                        city: address.city?.trim() ?? '',
                        state: address.state?.trim() ?? '',
                        country: address.country?.trim() ?? '',
                        pincode: address.zipcode?.trim() ?? '',
                        landmark: address.landmark?.trim() ?? '',
                      );

                      await LocationService.storeLocation(userLocation);

                      if (context.mounted) {
                        GoRouter.of(context).pop({
                          'location': userLocation,
                          'address': formattedAddress,
                        });
                      }
                    },
                    onEdit: () => _navigateToEditAddress(address, context),
                    onDelete: () => showDeleteAddressDialog(context, address),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToEditAddress(AddressListData address, BuildContext context) async {
    await GoRouter.of(context).push(
      AppRoutes.locationPicker,
      extra: {
        'isFromAddressPage': true,
        'lat': double.parse(address.latitude!),
        'lng': double.parse(address.longitude!),
        'address': '${address.addressLine1 ?? ''}${address.addressLine2 != null ? ', ${address.addressLine2}' : ''}',
        'isEdit': true,
        'addressId': address.id,
        'addressType': address.addressType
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