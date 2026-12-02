import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';

class EmptyTransactionsState extends StatelessWidget {
  final VoidCallback onRetry;

  const EmptyTransactionsState({
    super.key,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return DsEmptyState(
      icon: Icons.receipt_long_outlined,
      title: l10n.noTransactionYet,
      message: "${l10n.noTransactionDescriptionMsg}\n"
          "${l10n.noTransactionDescriptionSecondaryMsg}",
      actionLabel: l10n.retry,
      onAction: onRetry,
    );
  }
}
