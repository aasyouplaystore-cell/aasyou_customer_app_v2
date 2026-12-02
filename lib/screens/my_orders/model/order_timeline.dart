import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/model/order_status.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:intl/intl.dart';

/// The steps of the order timeline for [status]: placed, confirmed, packed, out for delivery, delivered
/// (self-pickup: placed, confirmed, ready for pickup, picked up). Done steps are green, the next one is
/// current, the rest upcoming.
///
/// Returns an empty list for orders that left the normal path (cancelled, failed, returned, unknown) -
/// the status pill and headline already say what happened to them.
///
/// [placedAt] and [doneAt] (ISO strings from the API) become the time under "Order placed" and under the
/// last step.
List<DsTimelineStep> buildOrderTimelineSteps(
  AppLocalizations l10n,
  OrderStatus status, {
  required bool selfPickup,
  String? placedAt,
  String? doneAt,
}) {
  final labels = selfPickup
      ? [l10n.ordRdStepPlaced, l10n.ordRdStepConfirmed, l10n.ordRdStepReadyForPickup, l10n.ordRdStepPickedUp]
      : [
          l10n.ordRdStepPlaced,
          l10n.ordRdStepConfirmed,
          l10n.ordRdStepPacked,
          l10n.ordRdStepOutForDelivery,
          l10n.ordRdStepDelivered,
        ];
  final done = orderTimelineDoneCount(status, selfPickup: selfPickup);
  if (done == null) return const [];
  return [
    for (var i = 0; i < labels.length; i++)
      DsTimelineStep(
        title: labels[i],
        subtitle: i == 0 && i < done
            ? _time(placedAt)
            : (i == labels.length - 1 && i < done ? _time(doneAt) : null),
        state: i < done
            ? DsStepState.done
            : (i == done ? DsStepState.current : DsStepState.upcoming),
      ),
  ];
}

/// How many timeline steps [status] has finished (the next one is current); null when the status is off
/// the normal path and no timeline is shown.
int? orderTimelineDoneCount(OrderStatus status, {required bool selfPickup}) {
  switch (status) {
    case OrderStatus.placed:
    case OrderStatus.partiallyAccepted:
      return 1;
    case OrderStatus.confirmed:
    case OrderStatus.preparing:
      return 2;
    case OrderStatus.readyForCustomerPickup:
      return 3;
    case OrderStatus.readyForPickup:
    case OrderStatus.assigned:
    case OrderStatus.shipped:
    case OrderStatus.outForDelivery:
      return selfPickup ? 2 : 3;
    case OrderStatus.delivered:
      return selfPickup ? 4 : 5;
    case OrderStatus.pickedUpByCustomer:
      return selfPickup ? 4 : 5;
    case OrderStatus.cancelled:
    case OrderStatus.failed:
    case OrderStatus.returned:
    case OrderStatus.unknown:
      return null;
  }
}

String? _time(String? raw) {
  final parsed = raw == null ? null : DateTime.tryParse(raw);
  return parsed == null ? null : DateFormat('d MMM, h:mm a').format(parsed.toLocal());
}
