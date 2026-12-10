import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../model/khata_models.dart';
import 'package:aasyou/utils/store_name_display.dart';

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
  final ds = context.ds;
  if (balance > 0.004) return ds.error;
  if (balance < -0.004) return ds.success;
  return ds.textMuted;
}

/// The Mera Khata list: total udhaar, then one row per store.
class KhataSummaryView extends StatelessWidget {
  final KhataSummary summary;
  final void Function(KhataAccountRow account) onOpenAccount;

  /// Opens the OTP mobile verification; shown as a button when the mobile is not verified yet
  /// (#209: a shop's khata only shows once the customer has proved the number is theirs).
  final VoidCallback? onVerifyMobile;

  const KhataSummaryView({
    super.key,
    required this.summary,
    required this.onOpenAccount,
    this.onVerifyMobile,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;

    if (!summary.mobileVerified) {
      return _KhataMessage(
          icon: Icons.phone_iphone,
          text: l10n.khataVerifyMobile,
          actionLabel: onVerifyMobile == null ? null : l10n.verify,
          onAction: onVerifyMobile);
    }
    if (summary.accounts.isEmpty) {
      return _KhataMessage(
          icon: Icons.menu_book_outlined, text: l10n.khataEmpty);
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: DsLayout.pageInsets(context,
          top: DsSpace.lg, bottom: DsSpace.xxl),
      children: [
        DsCard(
          key: const ValueKey('khata-total'),
          padding: const EdgeInsets.all(DsSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.khataTotalDue, style: DsText.subtitle(ds)),
              const SizedBox(height: DsSpace.xs),
              Text(
                khataMoney(summary.totalBalance),
                style: DsText.stat(ds).copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: summary.totalBalance > 0.004
                      ? ds.error
                      : ds.textStrong,
                ),
              ),
              if (summary.totalAdvance > 0.004) ...[
                const SizedBox(height: DsSpace.sm),
                DsStatusPill(
                  label:
                      '${l10n.khataAdvanceTotal}: ${khataMoney(summary.totalAdvance)}',
                  tone: DsTone.success,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: DsSpace.lg),
        for (final account in summary.accounts)
          DsCard(
            key: ValueKey('khata-account-${account.id}'),
            margin: const EdgeInsets.only(bottom: DsSpace.sm),
            padding: const EdgeInsets.symmetric(
                horizontal: DsSpace.lg, vertical: DsSpace.md),
            onTap: () => onOpenAccount(account),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: ds.brandSoft,
                  child: Text(
                    account.storeName.isNotEmpty
                        ? account.storeName[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ds.onBrandSoft,
                    ),
                  ),
                ),
                const SizedBox(width: DsSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(account.storeName.toStoreDisplayName(),
                          style: DsText.cardTitle(ds)),
                      const SizedBox(height: 2),
                      Text(
                        khataBalanceLabel(l10n, account.balance),
                        style: DsText.subtitle(ds).copyWith(
                          fontWeight: FontWeight.w600,
                          color: khataBalanceColor(context, account.balance),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: ds.textMuted),
              ],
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
    final ds = context.ds;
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

    return Padding(
      key: ValueKey('khata-entry-${entry.id}'),
      padding: const EdgeInsets.symmetric(
          horizontal: DsSpace.lg, vertical: DsSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: adds ? ds.errorSoft : ds.successSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              adds ? Icons.north_east_rounded : Icons.south_west_rounded,
              size: 20,
              color: adds ? ds.error : ds.success,
            ),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: DsText.cardTitle(ds).copyWith(fontSize: 15)),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(details.join('\n'), style: DsText.caption(ds)),
                ],
              ],
            ),
          ),
          const SizedBox(width: DsSpace.md),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${adds ? '+' : '−'}${khataMoney(entry.amount)}',
                style: DsText.amount(ds).copyWith(
                  color: adds ? ds.error : ds.success,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.khataBalanceAfter(
                    '${entry.balanceAfter < -0.004 ? '−' : ''}${khataMoney(entry.balanceAfter)}'),
                style: DsText.caption(ds),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KhataMessage extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _KhataMessage({required this.icon, required this.text, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    // A scrollable, so pull-to-refresh still works on an empty khata.
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: constraints.maxHeight,
            child: DsEmptyState(icon: icon, title: text, actionLabel: actionLabel, onAction: onAction),
          ),
        ],
      ),
    );
  }
}
