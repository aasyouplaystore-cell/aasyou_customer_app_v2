import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';

import '../model/khata_models.dart';
import 'package:aasyou/utils/store_name_display.dart';

const Color _oweColor = Color(0xFFD32F2F);
const Color _advanceColor = Color(0xFF2E7D32);

/// ₹10,000 / ₹1,372.88 — Indian grouping, paise only when there are any.
String khataMoney(double value) =>
    '${AppHelpers.currency}${NumberFormat('#,##,##0.##', 'en_IN').format(value.abs())}';

/// "You owe ₹X" / "Advance ₹X" / "Settled" for a signed balance.
String khataBalanceLabel(AppLocalizations l10n, double balance) {
  if (balance > 0.004) return '${l10n.khataYouOwe} ${khataMoney(balance)}';
  if (balance < -0.004) return '${l10n.khataAdvance} ${khataMoney(balance)}';
  return l10n.khataSettled;
}

Color khataBalanceColor(BuildContext context, double balance) {
  if (balance > 0.004) return _oweColor;
  if (balance < -0.004) return _advanceColor;
  return Theme.of(context).colorScheme.onSurfaceVariant;
}

/// The Mera Khata list: total udhaar, then one row per store.
class KhataSummaryView extends StatelessWidget {
  final KhataSummary summary;
  final void Function(KhataAccountRow account) onOpenAccount;

  const KhataSummaryView({
    super.key,
    required this.summary,
    required this.onOpenAccount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    if (!summary.mobileVerified) {
      return _KhataMessage(
          icon: Icons.phone_iphone, text: l10n.khataVerifyMobile);
    }
    if (summary.accounts.isEmpty) {
      return _KhataMessage(
          icon: Icons.menu_book_outlined, text: l10n.khataEmpty);
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          key: const ValueKey('khata-total'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.khataTotalDue,
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(
                khataMoney(summary.totalBalance),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: summary.totalBalance > 0.004
                          ? _oweColor
                          : scheme.onSurface,
                    ),
              ),
              if (summary.totalAdvance > 0.004) ...[
                const SizedBox(height: 4),
                Text(
                  '${l10n.khataAdvanceTotal}: ${khataMoney(summary.totalAdvance)}',
                  style: const TextStyle(color: _advanceColor),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final account in summary.accounts)
          Card(
            key: ValueKey('khata-account-${account.id}'),
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                child: Text(
                  account.storeName.isNotEmpty
                      ? account.storeName[0].toUpperCase()
                      : '?',
                ),
              ),
              title: Text(account.storeName.toStoreDisplayName(),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                khataBalanceLabel(l10n, account.balance),
                style: TextStyle(
                    color: khataBalanceColor(context, account.balance)),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onOpenAccount(account),
            ),
          ),
      ],
    );
  }
}

/// One passbook line: what happened, how much (+ udhaar / − paid), when, and the balance after it.
class KhataEntryTile extends StatelessWidget {
  final KhataEntryRow entry;

  const KhataEntryTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final adds = entry.amount > 0;

    final title = switch (entry.type) {
      'sale' => entry.orderId != null
          ? '${l10n.khataUdhaar} · #${entry.orderId}'
          : l10n.khataUdhaar,
      'opening_balance' => l10n.khataOpeningBalance,
      'payment' => l10n.khataPayment,
      _ => l10n.khataAdjustment,
    };

    final details = <String>[
      if (entry.createdAt != null)
        DateFormat('d MMM yyyy, h:mm a').format(entry.createdAt!.toLocal()),
      if (entry.items.isNotEmpty)
        entry.items
            .map((i) =>
                '${i.title} ×${i.quantity == i.quantity.roundToDouble() ? i.quantity.toInt() : i.quantity}')
            .join(', '),
      if ((entry.note ?? '').trim().isNotEmpty) entry.note!.trim(),
    ];

    return ListTile(
      key: ValueKey('khata-entry-${entry.id}'),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: details.isEmpty ? null : Text(details.join('\n')),
      isThreeLine: details.length > 1,
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${adds ? '+' : '−'}${khataMoney(entry.amount)}',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: adds ? _oweColor : _advanceColor,
            ),
          ),
          Text(
            l10n.khataBalanceAfter(
                '${entry.balanceAfter < -0.004 ? '−' : ''}${khataMoney(entry.balanceAfter)}'),
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _KhataMessage extends StatelessWidget {
  final IconData icon;
  final String text;

  const _KhataMessage({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 80),
        Icon(icon,
            size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(height: 12),
        Text(text, textAlign: TextAlign.center),
      ],
    );
  }
}
