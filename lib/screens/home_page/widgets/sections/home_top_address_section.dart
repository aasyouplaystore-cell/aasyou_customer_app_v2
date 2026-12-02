import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/adapters.dart';

import '../../../../config/app_locales.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../model/user_location/user_location_model.dart';
import '../../../../services/location/address_label.dart';
import '../../../../services/location/location_service.dart';
import '../../../address_list_page/bloc/get_address_list_bloc/get_address_list_bloc.dart';
import '../../../address_list_page/model/get_address_list_model.dart';
import '../../../address_list_page/widgets/address_card.dart';
import '../location_bottom_sheet.dart';
import '../../../../config/theme.dart';
import 'home_delivery_label.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Home header's delivery location: "Deliver to HOME ▾" + the address line (customer redesign, Dec 2026).
/// One button that opens the location sheet. Reads the stored location (Hive `userLocationBox`) and the
/// saved addresses ([GetAddressListBloc], fetched by the home page) — see [HomeDeliveryLabel].
class HomeTopAddressSection extends StatelessWidget {
  final Color? textColor;
  final ValueChanged<String?> onLocationChanged;

  const HomeTopAddressSection({
    super.key,
    required this.textColor,
    required this.onLocationChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<dynamic>('userLocationBox').listenable(),
      builder: (context, Box<dynamic> box, _) {
        final storedLocation = box.get('user_location');
        final locationIdentifier = storedLocation == null
            ? null
            : '${storedLocation.latitude}_${storedLocation.longitude}_${storedLocation.fullAddress}_${storedLocation.area}_${storedLocation.city}_${storedLocation.pincode}';

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            onLocationChanged(locationIdentifier);
          }
          // Old saves / offline geocoding left no readable name: try again.
          if (AddressLabel.needsName(storedLocation)) {
            LocationService.refreshNameIfMissing();
          }
        });

        // An admin header colour (textColor other than the default black / white) colours all of it.
        final defaultInk = textColor == null ||
            textColor == AppTheme.lightFontColor ||
            textColor == AppTheme.darkFontColor;

        return BlocBuilder<GetAddressListBloc, GetAddressListState>(
          builder: (context, addressState) {
            final saved = addressState is GetAddressListLoaded
                ? addressState.addressList
                : const <AddressListData>[];
            return HomeDeliveryHeader(
              label: HomeDeliveryLabel.resolve(storedLocation as UserLocation?, saved),
              foreground: defaultInk ? null : textColor,
              onTap: () => showHomeLocationBottomSheet(
                context,
                verticalPadding: 50,
              ),
            );
          },
        );
      },
    );
  }
}

/// The header's look for a resolved [HomeDeliveryLabel]: brand pin, "Deliver to" (muted) + the address type
/// or area (bold) + a brand chevron, the address line under it. "Select Location" when nothing is stored.
class HomeDeliveryHeader extends StatelessWidget {
  const HomeDeliveryHeader({
    super.key,
    required this.label,
    required this.onTap,
    this.foreground,
  });

  final HomeDeliveryLabel label;
  final VoidCallback onTap;

  /// Admin header text colour; null = the design tokens.
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!label.hasLocation) {
      return DsAddressHeader(
        place: l10n?.selectLocation ?? AppLocales.current.selectLocation,
        address: label.address,
        foreground: foreground,
        onTap: onTap,
      );
    }
    return DsAddressHeader(
      label: l10n?.deliverTo ?? 'Deliver to',
      place: label.addressType != null ? addressKindLabel(context, label.addressType) : label.place,
      address: label.address,
      foreground: foreground,
      onTap: onTap,
    );
  }
}

Future<void> showHomeLocationBottomSheet(
  BuildContext context, {
  double verticalPadding = 30,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    useRootNavigator: true,
    builder: (context) => Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          child: Center(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.close,
                  size: 20,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ),
        const Expanded(child: LocationBottomSheet()),
      ],
    ),
  );
}
