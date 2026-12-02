import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../address_list_page/model/get_address_list_model.dart';
import 'package:aasyou/widgets/ds/ds.dart';

class DeliveryAddressWidget extends StatefulWidget {
  final VoidCallback? onTap;
  final AddressListData? selectedAddress;

  const DeliveryAddressWidget({
    super.key,
    this.onTap,
    this.selectedAddress,
  });

  @override
  State<DeliveryAddressWidget> createState() => _DeliveryAddressWidgetState();
}

class _DeliveryAddressWidgetState extends State<DeliveryAddressWidget> {

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final displayAddress = widget.selectedAddress != null 
        ? formatAddressFromModel(widget.selectedAddress!)
        : null;
    
    final type = (widget.selectedAddress?.addressType ?? '').trim();
    final icon = switch (type.toLowerCase()) {
      'home' => Icons.home_outlined,
      'work' => Icons.work_outline_rounded,
      _ => Icons.location_on_outlined,
    };
    // Customer redesign: "Deliver to HOME / address / Change" (DsAddressChip); the whole row opens the sheet.
    return InkWell(
      onTap: widget.onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 4),
        child: DsAddressChip(
          label: type.toUpperCase(),
          address: displayAddress ?? (l10n?.deliverTo ?? ''),
          icon: icon,
          onChange: widget.onTap ?? () {},
        ),
      ),
    );
  }
}


String formatAddressFromModel(AddressListData address) {
  List<String> addressParts = [];

  if (address.addressLine1?.isNotEmpty == true) {
    addressParts.add(address.addressLine1!);
  }
  if (address.addressLine2?.isNotEmpty == true) {
    addressParts.add(address.addressLine2!);
  }
  if (address.city?.isNotEmpty == true) {
    addressParts.add(address.city!);
  }
  if (address.state?.isNotEmpty == true) {
    addressParts.add(address.state!);
  }
  if (address.zipcode?.isNotEmpty == true) {
    addressParts.add(address.zipcode!);
  }
  if (address.country?.isNotEmpty == true) {
    addressParts.add(address.country!);
  }

  return addressParts.join(', ');
}