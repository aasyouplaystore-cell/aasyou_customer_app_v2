import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:hive_flutter/adapters.dart';

import '../../../../config/app_locales.dart';
import '../../../../services/location/address_label.dart';
import '../../../../services/location/location_service.dart';
import '../location_bottom_sheet.dart';
import '../../../../config/theme.dart';
import 'package:aasyou/widgets/ds/ds.dart';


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

        final label = AddressLabel.forHeader(storedLocation);
        // Customer redesign: strong place name + muted address, brand pin. An admin header colour
        // (textColor other than the default black / white) still colours all of it.
        final ds = context.ds;
        final defaultInk = textColor == null ||
            textColor == AppTheme.lightFontColor ||
            textColor == AppTheme.darkFontColor;
        final ink = defaultInk ? ds.textStrong : textColor;
        final subInk = defaultInk ? ds.textMuted : textColor;
        final pinInk = defaultInk ? ds.brandText : textColor;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            onLocationChanged(locationIdentifier);
          }
          // Old saves / offline geocoding left no readable name: try again.
          if (AddressLabel.needsName(storedLocation)) {
            LocationService.refreshNameIfMissing();
          }
        });

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => showHomeLocationBottomSheet(
                  context,
                  verticalPadding: 50,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 180.w,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Icon(
                            TablerIcons.map_pin_filled,
                            size: 22,
                            color: pinInk,
                          ),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              label.title.isNotEmpty
                                  ? label.title
                                  : AppLocales.current.selectLocation,
                              style: TextStyle(
                                fontSize: 17,
                                color: ink,
                                fontWeight: FontWeight.w800,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            TablerIcons.chevron_down,
                            size: 20,
                            color: ink,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    SizedBox(
                      width: 230.w,
                      child: Text(
                        label.subtitle,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12.5,
                          overflow: TextOverflow.ellipsis,
                          fontWeight: FontWeight.w400,
                          color: subInk,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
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
