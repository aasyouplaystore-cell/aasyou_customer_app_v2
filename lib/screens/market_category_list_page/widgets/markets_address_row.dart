import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../services/location/address_label.dart';
import '../../home_page/widgets/sections/home_top_address_section.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// "Deliver to PLACE, address, Change" card at the top of the markets list. It reads the same saved
/// location as the home header (Hive `userLocationBox`) and opens the same location sheet.
class MarketsAddressRow extends StatelessWidget {
  const MarketsAddressRow({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<dynamic>('userLocationBox').listenable(),
      builder: (context, Box<dynamic> box, _) {
        final label = AddressLabel.forHeader(box.get('user_location'));
        return DsCard(
          padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.sm, DsSpace.xs, DsSpace.sm),
          child: DsAddressChip(
            label: label.title,
            address: label.subtitle,
            icon: Icons.location_on_outlined,
            onChange: () => showHomeLocationBottomSheet(context),
          ),
        );
      },
    );
  }
}
