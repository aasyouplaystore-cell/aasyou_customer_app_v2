import 'package:flutter/material.dart';
import 'package:aasyou/screens/my_orders/model/delivery_tracking_model.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/utils/store_name_display.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// The rider's route as a status timeline: each shop to collect from (done once collected), then the
/// customer's address (current once every shop is collected, done when delivered).
class DeliveryDetailsSection extends StatelessWidget {
  final List<RouteDetail> stops;
  final String destTitle;
  final String destSubtitle;
  final bool isDelivered;

  const DeliveryDetailsSection({
    super.key,
    required this.stops,
    required this.destTitle,
    required this.destSubtitle,
    required this.isDelivered,
  });

  /// Timeline step states for [stops]: collected stops are done, the first one that is not is current,
  /// the rest upcoming; everything is done once the order is delivered.
  static List<DsStepState> stepStates(List<RouteDetail> stops, {required bool isDelivered}) {
    var currentTaken = false;
    return [
      for (final stop in stops)
        if (isDelivered || stop.isCollected == true)
          DsStepState.done
        else if (!currentTaken)
          () {
            currentTaken = true;
            return DsStepState.current;
          }()
        else
          DsStepState.upcoming,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (stops.isEmpty) return const SizedBox.shrink();
    final states = stepStates(stops, isDelivered: isDelivered);

    final steps = <DsTimelineStep>[
      for (final (index, stop) in stops.indexed)
        () {
          final isDestination = stop.storeName == 'Customer Location' || index == stops.length - 1;
          final title = isDestination
              ? destTitle
              : (stop.storeName?.toStoreDisplayName() ?? l10n.store);
          final subtitle = isDestination
              ? destSubtitle
              : [stop.address, stop.landmark, stop.city]
                  .whereType<String>()
                  .where((s) => s.trim().isNotEmpty)
                  .join(', ');
          return DsTimelineStep(
            title: title,
            subtitle: subtitle.trim().isEmpty ? null : subtitle,
            state: states[index],
          );
        }(),
    ];

    return DsCard(child: DsOrderTimeline(steps: steps));
  }
}
