import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/model/order_status.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:intl/intl.dart';

/// The steps of the order timeline for [status]: placed, confirmed, packed, out for delivery, delivered
/// (self-pickup: placed, confirmed, ready for pickup, picked up). The step the order is in now is current
/// (an order the store has not accepted yet is current on "Order placed", never on "Confirmed"), the steps
/// before it are done (green) and the rest upcoming; a delivered / picked-up order has every step done.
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
  final current = orderTimelineCurrentStep(status, selfPickup: selfPickup);
  if (current == null) return const [];
  final last = labels.length - 1;
  return [
    for (var i = 0; i < labels.length; i++)
      DsTimelineStep(
        title: labels[i],
        // When the order was placed shows from the start; the finish time once the last step is done.
        subtitle: i == 0 ? _time(placedAt) : (i == last && current > last ? _time(doneAt) : null),
        state: i < current
            ? DsStepState.done
            : (i == current ? DsStepState.current : DsStepState.upcoming),
      ),
  ];
}

/// The index of the timeline step [status] is in now (that step is current, the ones before it done):
/// 0 placed, 1 confirmed, 2 packed / ready for pickup, 3 out for delivery (self pickup: picked up).
/// Returns the step count (every step done) for a delivered / picked-up order, and null when the status is
/// off the normal path (cancelled, rejected, failed, returned, unknown) and no timeline is shown.
int? orderTimelineCurrentStep(OrderStatus status, {required bool selfPickup}) {
  final steps = selfPickup ? 4 : 5;
  switch (status) {
    // Waiting for the store: pending / awaiting_store_response, or a store that has answered only some
    // items (partially_accepted) - the order is not confirmed yet.
    case OrderStatus.placed:
    case OrderStatus.partiallyAccepted:
      return 0;
    // Accepted by the store; preparing = still being packed, so "Packed" is not reached yet.
    case OrderStatus.confirmed:
    case OrderStatus.preparing:
      return 1;
    case OrderStatus.readyForCustomerPickup:
      return 2;
    // Delivery: packed and waiting for / handed to the rider. (A self-pickup order never gets these
    // rider statuses; if it does, it is past confirmation but not ready at the counter yet.)
    case OrderStatus.readyForPickup:
    case OrderStatus.assigned:
      return selfPickup ? 1 : 2;
    case OrderStatus.shipped:
    case OrderStatus.outForDelivery:
      return selfPickup ? 1 : 3;
    case OrderStatus.delivered:
    case OrderStatus.pickedUpByCustomer:
      return steps;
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
