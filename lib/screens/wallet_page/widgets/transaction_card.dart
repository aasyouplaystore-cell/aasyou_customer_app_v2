import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/theme.dart';
import 'package:intl/intl.dart';

import '../model/prepare_wallet_recharge_model.dart';
import 'package:aasyou/l10n/app_localizations.dart';

class TransactionCard extends StatelessWidget {
  final Transaction transaction;

  const TransactionCard({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDeposit = transaction.transactionType?.toLowerCase() == 'deposit';
    final isWithdrawal = transaction.transactionType?.toLowerCase() == 'withdrawal';
    final isRefund = transaction.transactionType?.toLowerCase() == 'refund';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode(context) ? AppTheme.darkProductCardColor : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon Container
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _getIconBackgroundColor(isDeposit, isWithdrawal, isRefund),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getTransactionIcon(isDeposit, isWithdrawal, isRefund),
              color: _getIconColor(isDeposit, isWithdrawal, isRefund),
              size: 24,
            ),
          ),

          const SizedBox(width: 14),

          // Transaction Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Description
                Text(
                  _formatDescription(l10n, transaction.description),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 5),

                // Date and Payment Method
                Row(
                  children: [
                    Icon(
                      TablerIcons.clock,
                      size: 13,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(l10n, transaction.createdAt),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 3),

                // Payment Method
                if (transaction.paymentMethod != null)
                  Row(
                    children: [
                      Icon(
                        _getPaymentMethodIcon(transaction.paymentMethod),
                        size: 13,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatPaymentMethod(l10n, transaction.paymentMethod),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Amount and Status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Amount
              Text(
                '${isDeposit || isRefund ? '+' : '-'} ${_formatAmount(transaction.amount, transaction.currencyCode)}',
                style: TextStyle(
                  color: isDeposit || isRefund ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusBackgroundColor(transaction.status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _formatStatus(l10n, removeUnderscores(transaction.status!)),
                  style: TextStyle(
                    color: _getStatusTextColor(transaction.status),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper methods
  IconData _getTransactionIcon(bool isDeposit, bool isWithdrawal, bool isRefund) {
    if (isDeposit) return TablerIcons.coins;
    if (isWithdrawal) return TablerIcons.coins;
    if (isRefund) return TablerIcons.coins;
    return TablerIcons.coins;
  }

  Color _getIconColor(bool isDeposit, bool isWithdrawal, bool isRefund) {
    if (isDeposit || isRefund) return const Color(0xFF10B981);
    if (isWithdrawal) return const Color(0xFFEF4444);
    return const Color(0xFF6B7280);
  }

  Color _getIconBackgroundColor(bool isDeposit, bool isWithdrawal, bool isRefund) {
    if (isDeposit || isRefund) return const Color(0xFF10B981).withValues(alpha: 0.1);
    if (isWithdrawal) return const Color(0xFFEF4444).withValues(alpha: 0.1);
    return const Color(0xFF6B7280).withValues(alpha: 0.1);
  }

  Color _getStatusBackgroundColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
      case 'success':
        return const Color(0xFF10B981).withValues(alpha: 0.15);
      case 'pending':
        return const Color(0xFFF59E0B).withValues(alpha: 0.15);
      case 'failed':
      case 'cancelled':
        return const Color(0xFFEF4444).withValues(alpha: 0.15);
      default:
        return Colors.grey.withValues(alpha: 0.15);
    }
  }

  Color _getStatusTextColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
      case 'success':
        return const Color(0xFF059669);
      case 'pending':
        return const Color(0xFFD97706);
      case 'failed':
      case 'cancelled':
        return const Color(0xFFDC2626);
      default:
        return Colors.grey.shade700;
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

  IconData _getPaymentMethodIcon(String? method) {
    if (method == null) return TablerIcons.credit_card;

    final lowercaseMethod = method.toLowerCase();
    if (lowercaseMethod.contains('razorpay')) return TablerIcons.brand_stripe;
    if (lowercaseMethod.contains('upi')) return TablerIcons.qrcode;
    if (lowercaseMethod.contains('card')) return TablerIcons.credit_card;
    if (lowercaseMethod.contains('wallet')) return TablerIcons.wallet;

    return TablerIcons.credit_card;
  }

  String _formatAmount(String? amount, String? currencyCode) {
    if (amount == null) return '0';

    final double amountValue = double.tryParse(amount) ?? 0;


    return '${AppHelpers.currency}${amountValue.toStringAsFixed(2)}';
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