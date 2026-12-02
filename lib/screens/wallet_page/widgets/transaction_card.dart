import 'package:flutter/material.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:intl/intl.dart';

import '../model/prepare_wallet_recharge_model.dart';
import 'package:aasyou/l10n/app_localizations.dart';

/// One wallet transaction: arrow tile (green for money in, grey for money out), description, "time · method",
/// the amount (credits green with "+", debits dark with "−") and a status pill unless it is completed.
class TransactionCard extends StatelessWidget {
  final Transaction transaction;

  const TransactionCard({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    final type = transaction.transactionType?.toLowerCase();
    final isCredit = type == 'deposit' || type == 'refund';
    final status = transaction.status?.toLowerCase() ?? '';
    final showStatus = transaction.status != null &&
        status != 'completed' &&
        status != 'success';

    final subtitle = [
      _formatDate(l10n, transaction.createdAt),
      if (transaction.paymentMethod != null)
        _formatPaymentMethod(l10n, transaction.paymentMethod),
    ].join(' · ');

    return DsCard(
      margin: const EdgeInsets.only(bottom: DsSpace.sm),
      padding: const EdgeInsets.symmetric(
          horizontal: DsSpace.lg, vertical: DsSpace.md),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isCredit ? ds.successSoft : ds.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? Icons.south_west_rounded : Icons.north_east_rounded,
              size: 22,
              color: isCredit ? ds.success : ds.textStrong,
            ),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatDescription(l10n, transaction.description),
                  style: DsText.cardTitle(ds).copyWith(fontSize: 15),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: DsText.caption(ds),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: DsSpace.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              DsAmountText(
                amount: double.tryParse(transaction.amount ?? '') ?? 0,
                isCredit: isCredit,
                currencySymbol: AppHelpers.currency,
              ),
              if (showStatus) ...[
                const SizedBox(height: DsSpace.xs),
                DsStatusPill(
                  label: _formatStatus(
                      l10n, removeUnderscores(transaction.status!)),
                  tone: _statusTone(status),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  DsTone _statusTone(String status) {
    switch (status) {
      case 'pending':
        return DsTone.warning;
      case 'failed':
      case 'cancelled':
        return DsTone.error;
      default:
        return DsTone.neutral;
    }
  }

  String _formatStatus(AppLocalizations l10n, String? status) {
    if (status == null || status.isEmpty) return l10n.na;
    switch (status.toLowerCase()) {
      case 'completed':
        return l10n.ordPayStatusCompleted;
      case 'success':
        return l10n.ordPayStatusSuccess;
      case 'pending':
        return l10n.ordStatusPending;
      case 'failed':
        return l10n.failed;
      case 'cancelled':
        return l10n.ordStatusCancelled;
      case 'refunded':
        return l10n.ordStatusRefunded;
    }
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  String _formatDescription(AppLocalizations l10n, String? description) {
    if (description == null || description == 'string') {
      return l10n.ordWalletTransaction;
    }
    return description;
  }

  String _formatPaymentMethod(AppLocalizations l10n, String? method) {
    if (method == null) return '';

    // Handle specific payment methods
    final lower = method.toLowerCase();
    if (lower.contains('razorpay')) {
      return 'Razorpay';
    }
    if (lower.contains('upi')) return 'UPI';
    if (lower.contains('card')) return l10n.ordPayMethodCard;
    if (lower.contains('wallet')) return l10n.wallet;

    // Convert snake_case or camelCase to Title Case
    return method
        .replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(0)}')
        .split(RegExp(r'[_\s]+'))
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ')
        .trim();
  }

  String _formatDate(AppLocalizations l10n, String? dateStr) {
    if (dateStr == null) return l10n.na;
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        if (difference.inHours < 1) {
          if (difference.inMinutes < 1) return l10n.ordJustNow;
          return l10n.ordMinutesAgo(difference.inMinutes);
        }
        return l10n.ordHoursAgo(difference.inHours);
      } else if (difference.inDays == 1) {
        return l10n.ordYesterday;
      } else if (difference.inDays < 7) {
        return l10n.ordDaysAgo(difference.inDays);
      } else if (difference.inDays < 30) {
        return l10n.ordWeeksAgo((difference.inDays / 7).floor());
      } else {
        return DateFormat('dd MMM').format(date);
      }
    } catch (e) {
      return dateStr;
    }
  }

}
