import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:intl/intl.dart';
import '../model/order_transaction_model.dart';
import 'package:aasyou/l10n/app_localizations.dart';

/// One payment made for an order: status tile, label with order and method, the amount and a status pill,
/// then date and method, and copyable payment / order ids.
class OrderTransactionCard extends StatelessWidget {
  final OrderTransactionsDetail transaction;

  const OrderTransactionCard({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    final bool isCredit = _isCreditTransaction();
    final status = transaction.paymentStatus?.toLowerCase() ?? '';
    final tone = _statusTone(status);
    final toneColors = dsToneColors(ds, tone);
    final amount = double.tryParse(transaction.amount ?? '') ?? 0;
    final hasPaymentId = transaction.transactionId != null &&
        transaction.transactionId!.isNotEmpty;

    return DsCard(
      margin: const EdgeInsets.only(bottom: DsSpace.md),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top Section ──
          Padding(
            padding: const EdgeInsets.all(DsSpace.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Status Icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tone == DsTone.neutral
                        ? ds.surfaceMuted
                        : toneColors.background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getTransactionIcon(isCredit, status),
                    color: tone == DsTone.neutral
                        ? ds.textStrong
                        : toneColors.foreground,
                    size: 22,
                  ),
                ),

                const SizedBox(width: DsSpace.md),

                // Label + Order context
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getTransactionLabel(l10n, isCredit, status),
                        style: DsText.cardTitle(ds).copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _buildSubtitle(l10n),
                        style: DsText.caption(ds),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: DsSpace.sm),

                // Amount + Status badge
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${_amountPrefix(isCredit, status)}${AppHelpers.currency}${NumberFormat('#,##,##0.00', 'en_IN').format(amount)}',
                      style: DsText.amount(ds).copyWith(
                        color: _amountColor(ds, tone, isCredit),
                      ),
                    ),
                    const SizedBox(height: DsSpace.xs),
                    if (transaction.paymentStatus != null)
                      DsStatusPill(
                        label: _formatStatus(l10n, transaction.paymentStatus),
                        tone: tone,
                      ),
                  ],
                ),
              ],
            ),
          ),

          // ── Divider ──
          Divider(height: 1, thickness: 1, color: ds.divider),

          // ── Details Grid ──
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: DsSpace.lg, vertical: DsSpace.md),
            child: Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    context,
                    label: l10n.ordDateAndTime,
                    value: _formatDate(l10n, transaction.createdAt),
                  ),
                ),
                Expanded(
                  child: _buildDetailItem(
                    context,
                    label: l10n.paymentMethod,
                    value: transaction.paymentMethod == null ||
                            transaction.paymentMethod!.isEmpty
                        ? l10n.ordUnknown
                        : _formatPaymentMethod(
                            l10n, transaction.paymentMethod!),
                  ),
                ),
              ],
            ),
          ),

          // ── IDs Section ──
          if (hasPaymentId || transaction.orderId != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  DsSpace.lg, 0, DsSpace.lg, DsSpace.lg),
              child: Column(
                children: [
                  if (hasPaymentId)
                    _buildIdRow(
                      context,
                      label: l10n.ordPaymentId,
                      value: transaction.transactionId!,
                    ),
                  if (hasPaymentId && transaction.orderId != null)
                    const SizedBox(height: DsSpace.sm),
                  if (transaction.orderId != null)
                    _buildIdRow(
                      context,
                      label: l10n.orderId,
                      value: transaction.orderId.toString(),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── Detail Item (label + value) ──
  Widget _buildDetailItem(BuildContext context,
      {required String label, required String value}) {
    final ds = context.ds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: DsText.caption(ds)),
        const SizedBox(height: 2),
        Text(value, style: DsText.body(ds).copyWith(color: ds.textStrong)),
      ],
    );
  }

  // ── Copyable ID Row ──
  Widget _buildIdRow(BuildContext context,
      {required String label, required String value}) {
    final ds = context.ds;
    return Container(
      padding: const EdgeInsetsDirectional.only(
          start: DsSpace.md, top: DsSpace.xs, bottom: DsSpace.xs),
      decoration: BoxDecoration(
        color: ds.surfaceMuted,
        borderRadius: DsRadius.tileAll,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: DsText.caption(ds)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: DsText.body(ds).copyWith(
                    fontWeight: FontWeight.w600,
                    color: ds.textStrong,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: DsSpace.xs),
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      AppLocalizations.of(context)!.copiedToClipboard(label)),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text(AppLocalizations.of(context)!.ordCopy),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────── Helpers ──────────────────────────────

  bool _isCreditTransaction() {
    final status = transaction.paymentStatus?.toLowerCase() ?? '';
    final method = transaction.paymentMethod?.toLowerCase() ?? '';
    if (['captured', 'completed', 'success'].contains(status)) return true;
    if (method.contains('refund')) return true;
    return false;
  }

  String _getTransactionLabel(
      AppLocalizations l10n, bool isCredit, String status) {
    if (status == 'pending') return l10n.ordPaymentPending;
    if (status == 'failed' || status == 'cancelled') return l10n.paymentFailed;
    if (isCredit) return l10n.ordPaymentReceived;
    return l10n.ordPaymentAttempted;
  }

  String _buildSubtitle(AppLocalizations l10n) {
    final parts = <String>[];
    if (transaction.orderId != null) {
      parts.add(l10n.ordOrderNumber('${transaction.orderId}'));
    }
    final rawMethod = transaction.paymentMethod;
    if (rawMethod != null && rawMethod.isNotEmpty) {
      parts.add(_formatPaymentMethod(l10n, rawMethod));
    }
    return parts.join(' · ');
  }

  String _amountPrefix(bool isCredit, String status) {
    if (status == 'pending') return '';
    return isCredit ? '+' : '−';
  }

  IconData _getTransactionIcon(bool isCredit, String status) {
    if (status == 'pending') return Icons.schedule_rounded;
    if (status == 'failed' || status == 'cancelled') {
      return Icons.north_east_rounded;
    }
    return isCredit ? Icons.south_west_rounded : Icons.north_east_rounded;
  }

  DsTone _statusTone(String status) {
    switch (status) {
      case 'captured':
      case 'completed':
      case 'success':
        return DsTone.success;
      case 'pending':
        return DsTone.warning;
      case 'failed':
      case 'cancelled':
        return DsTone.error;
      default:
        return DsTone.neutral;
    }
  }

  /// Credits green, pending amber, failed red, anything else the strong text colour.
  Color _amountColor(DsPalette ds, DsTone tone, bool isCredit) {
    switch (tone) {
      case DsTone.warning:
        return ds.warning;
      case DsTone.error:
        return ds.error;
      case DsTone.success:
        return isCredit ? ds.success : ds.textStrong;
      default:
        return isCredit ? ds.success : ds.textStrong;
    }
  }

  String _formatDate(AppLocalizations l10n, String? dateStr) {
    if (dateStr == null) return l10n.na;
    try {
      final date = DateTime.parse(dateStr);
      final diff = DateTime.now().difference(date);

      if (diff.inDays == 0) {
        final time = DateFormat('h:mm a').format(date);
        return l10n.ordTodayAt(time);
      } else if (diff.inDays == 1) {
        final time = DateFormat('h:mm a').format(date);
        return l10n.ordYesterdayAt(time);
      } else if (diff.inDays < 7) {
        return l10n.ordDaysAgo(diff.inDays);
      }
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatPaymentMethod(AppLocalizations l10n, String method) {
    final lower = method.toLowerCase();
    if (lower.contains('razorpay')) return 'Razorpay';
    if (lower.contains('upi')) return 'UPI';
    if (lower.contains('card')) return l10n.ordPayMethodCard;
    if (lower.contains('wallet')) return l10n.wallet;
    if (lower.contains('stripe')) return 'Stripe';
    return method
        .replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(0)}')
        .split(RegExp(r'[_\s]+'))
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() + w.substring(1).toLowerCase() : '')
        .join(' ')
        .trim();
  }

  String _formatStatus(AppLocalizations l10n, String? status) {
    if (status == null) return l10n.na;
    final s = status.toLowerCase();
    if (s.isEmpty) return l10n.na;
    switch (s) {
      case 'captured':
      case 'success':
        return l10n.ordPayStatusSuccess;
      case 'completed':
        return l10n.ordPayStatusCompleted;
      case 'pending':
        return l10n.ordStatusPending;
      case 'failed':
        return l10n.failed;
      case 'cancelled':
        return l10n.ordStatusCancelled;
      case 'refunded':
        return l10n.ordStatusRefunded;
    }
    return s[0].toUpperCase() + s.substring(1);
  }
}
