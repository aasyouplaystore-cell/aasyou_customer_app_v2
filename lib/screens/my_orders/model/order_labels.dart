import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';

/// Customer-facing labels for codes the server sends (order / item status,
/// date-range filter, billing filter, address type). Unknown codes fall back
/// to the old behaviour: underscores removed, first letter capitalised.

String _humanize(String raw) => capitalizeFirstLetter(removeUnderscores(raw));

/// Title-case label for an order or order-item status code
/// (e.g. `out_for_delivery` -> "Out for delivery").
String orderStatusLabel(AppLocalizations? l10n, String? raw) {
  final code = (raw ?? '').trim();
  if (code.isEmpty) return '';
  if (l10n == null) return _humanize(code);
  switch (code.toLowerCase()) {
    case 'pending':
      return l10n.ordStatusPending;
    case 'awaiting_store_response':
    case 'awaiting_confirmation':
      return l10n.ordStatusAwaitingStoreResponse;
    case 'placed':
      return l10n.ordStatusPlaced;
    case 'partially_accepted':
      return l10n.ordStatusPartiallyAccepted;
    case 'confirmed':
      return l10n.ordStatusConfirmed;
    case 'accepted':
      return l10n.ordStatusAccepted;
    case 'accepted_by_seller':
      return l10n.ordStatusAcceptedBySeller;
    case 'rejected':
      return l10n.ordStatusRejected;
    case 'rejected_by_seller':
      return l10n.ordStatusRejectedBySeller;
    case 'preparing':
      return l10n.ordStatusPreparing;
    case 'processing':
      return l10n.refundProcessing;
    case 'packed':
      return l10n.ordStatusPacked;
    case 'collected':
      return l10n.ordStatusCollected;
    case 'ready_for_pickup':
    case 'ready_for_customer_pickup':
      return l10n.ordStatusReadyForPickup;
    case 'picked_up_by_customer':
      return l10n.ordStatusPickedUp;
    case 'assigned':
      return l10n.ordStatusAssigned;
    case 'shipped':
      return l10n.ordStatusShipped;
    case 'out_for_delivery':
      return l10n.ordStatusOutForDelivery;
    case 'delivered':
      return l10n.delivered;
    case 'cancelled':
    case 'canceled':
      return l10n.ordStatusCancelled;
    case 'returned':
      return l10n.ordStatusReturned;
    case 'refunded':
      return l10n.ordStatusRefunded;
    case 'failed':
      return l10n.failed;
    default:
      return _humanize(code);
  }
}

/// Label for a date-range filter code from the settings API
/// (e.g. `last_7_days`).
String orderDateRangeLabel(AppLocalizations? l10n, String raw) {
  if (l10n == null) return _humanize(raw);
  switch (raw.toLowerCase().trim()) {
    case 'last_30_minutes':
      return l10n.ordDateLast30Minutes;
    case 'last_1_hour':
      return l10n.ordDateLast1Hour;
    case 'last_5_hours':
      return l10n.ordDateLast5Hours;
    case 'last_1_day':
      return l10n.ordDateLast1Day;
    case 'last_7_days':
      return l10n.ordDateLast7Days;
    case 'last_30_days':
      return l10n.ordDateLast30Days;
    case 'last_365_days':
      return l10n.ordDateLast365Days;
    default:
      return _humanize(raw);
  }
}

/// Label for the billing-type filter (`online` | `offline` | `khata`).
String orderBillingLabel(AppLocalizations? l10n, String raw) {
  if (l10n == null) return _humanize(raw);
  switch (raw) {
    case 'online':
      return l10n.ordBillingOnline;
    case 'offline':
      return l10n.ordBillingOffline;
    case 'khata':
      return l10n.ordBillingKhata;
    default:
      return _humanize(raw);
  }
}

/// Upper-case address type shown on the order success / delivered pages.
String orderAddressTypeLabel(AppLocalizations l10n, String type) {
  switch (type.toLowerCase().trim()) {
    case 'home':
      return l10n.addressTypeHome;
    case 'work':
    case 'office':
      return l10n.addressTypeWork;
    case 'other':
      return l10n.addressTypeOther;
    default:
      return type.toUpperCase();
  }
}
