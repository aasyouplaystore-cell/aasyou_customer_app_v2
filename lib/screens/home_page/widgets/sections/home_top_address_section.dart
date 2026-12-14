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

  /// One line - pin, the bold "City, State" and a ▾ - under the logo (owner's home design, 15 Dec 2026).
  final bool compact;

  const HomeTopAddressSection({
    super.key,
    required this.textColor,
    required this.onLocationChanged,
    this.compact = false,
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
              compact: compact,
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

/// The header's look for a resolved [HomeDeliveryLabel] (owner's home reference, 2 Dec 2026): brand pin, a
/// small first line - the saved address's type ("HOME") or the area - and the bold "City, State ▾" under it.
/// "Select Location" when nothing is stored. One button (opens the location sheet).
class HomeDeliveryHeader extends StatelessWidget {
  const HomeDeliveryHeader({
    super.key,
    required this.label,
    required this.onTap,
    this.foreground,
    this.compact = false,
  });

  final HomeDeliveryLabel label;
  final VoidCallback onTap;

  /// Single line (pin, bold main line, ▾) instead of the two-line look; see [HomeTopAddressSection.compact].
  final bool compact;

  /// Admin header text colour; null = the design tokens.
  final Color? foreground;

  /// (small first line, bold second line) for [label].
  static ({String top, String main}) linesFor(BuildContext context, HomeDeliveryLabel label) {
    final l10n = AppLocalizations.of(context);
    final deliverTo = l10n?.deliverTo ?? 'Deliver to';
    if (!label.hasLocation) {
      return (top: deliverTo, main: l10n?.selectLocation ?? AppLocales.current.selectLocation);
    }
    final main = label.cityLine.isNotEmpty ? label.cityLine : label.place;
    var top = label.addressType != null ? addressKindLabel(context, label.addressType) : label.place;
    // Nothing more specific than the city (or the place IS the bold line): say what the line is for.
    final lowerMain = main.toLowerCase();
    final lowerTop = top.toLowerCase();
    if (top.isEmpty || lowerTop == lowerMain || lowerMain.startsWith('$lowerTop,')) top = deliverTo;
    return (top: top, main: main);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final lines = linesFor(context, label);
    final strong = foreground ?? ds.textStrong;
    final muted = foreground ?? ds.textMuted;
    return Semantics(
      container: true,
      button: true,
      label: [
        l10n?.deliverTo ?? 'Deliver to',
        if (lines.top != (l10n?.deliverTo ?? 'Deliver to')) lines.top,
        lines.main,
        if (label.address.isNotEmpty) label.address,
        l10n?.change ?? 'Change',
      ].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: DsRadius.tileAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: DsSpace.xs),
            child: compact ? _compactLine(ds, lines.main, strong) : Row(
              children: [
                Icon(Icons.location_on_rounded, color: foreground ?? ds.brandText, size: 28),
                const SizedBox(width: DsSpace.sm - 2),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        lines.top,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: muted, height: 1.25),
                      ),
                      const SizedBox(height: 1),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              lines.main,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: strong, height: 1.2),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.keyboard_arrow_down_rounded, color: muted, size: 22),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension on HomeDeliveryHeader {
  /// The [compact] look: pin, the bold main line, ▾.
  Widget _compactLine(DsPalette ds, String main, Color strong) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.location_on_rounded, color: foreground ?? ds.brandAccent, size: 24),
        const SizedBox(width: DsSpace.xs + 2),
        Flexible(
          child: Text(
            main,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: strong, height: 1.2),
          ),
        ),
        const SizedBox(width: DsSpace.xs),
        Icon(Icons.keyboard_arrow_down_rounded, color: strong, size: 24),
      ],
    );
  }
}

Future<void> showHomeLocationBottomSheet(
  BuildContext context, {
  double verticalPadding = 30,
}) {
  // Tablets: a centred dialog with its own close button (the sheet's floating close is phone-only).
  if (dsSheetAsDialog(context)) {
    return showDsDialogSheet<void>(
      context,
      useRootNavigator: true,
      showClose: true,
      builder: (_) => const LocationBottomSheet(),
    );
  }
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
