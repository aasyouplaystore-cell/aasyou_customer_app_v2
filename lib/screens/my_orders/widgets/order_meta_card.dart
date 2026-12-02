import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/date_formatter.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../model/payment_label.dart';

/// Order id (with copy), payment, placed-on date and the invoice link, as label / value rows.
class OrderMetaCard extends StatelessWidget {
  final String orderId;
  final String paymentMethod;
  final String? createdAt;
  final String? invoiceUrl;
  final VoidCallback? onDownloadInvoice;

  const OrderMetaCard({
    super.key,
    required this.orderId,
    required this.paymentMethod,
    this.createdAt,
    this.invoiceUrl,
    this.onDownloadInvoice,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final placedOn = createdAt != null ? DateFormatter.fullDate(createdAt!) : null;
    final divider = Divider(height: 1, thickness: 1, color: ds.divider);

    return DsCard(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
      child: Column(
        children: [
          _row(
            context: context,
            label: l10n?.orderId ?? 'Order ID',
            value: '#$orderId',
            trailing: IconButton(
              tooltip: l10n?.ordCopyOrderId ?? 'Copy order ID',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: DsSize.tapTarget, minHeight: DsSize.tapTarget),
              padding: EdgeInsets.zero,
              onPressed: () => _copyOrderId(context, l10n),
              icon: Icon(TablerIcons.copy, size: 18, color: ds.textMuted),
            ),
          ),
          divider,
          _row(
            context: context,
            label: l10n?.payment ?? 'Payment',
            value: _paymentLabel(l10n),
          ),
          if (placedOn != null) ...[
            divider,
            _row(
              context: context,
              label: l10n?.placedOn ?? 'Placed on',
              value: placedOn,
            ),
          ],
          if (invoiceUrl != null && invoiceUrl!.isNotEmpty) ...[
            divider,
            _row(
              context: context,
              label: l10n?.invoiceLabel ?? 'Invoice',
              value: l10n?.downloadLabel ?? 'Download',
              valueColor: ds.brandText,
              trailing: Padding(
                padding: const EdgeInsets.only(left: DsSpace.xs),
                child: Icon(TablerIcons.download, size: 18, color: ds.brandText),
              ),
              onTap: onDownloadInvoice,
            ),
          ],
        ],
      ),
    );
  }

  Widget _row({
    required BuildContext context,
    required String label,
    required String value,
    Color? valueColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final ds = context.ds;
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
      child: Row(
        children: [
          Text(label, style: DsText.subtitle(ds)),
          const SizedBox(width: DsSpace.md),
          // Label keeps its width; a long value shrinks and ellipsises instead of overflowing the row.
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: valueColor ?? ds.textStrong,
                    ),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }

  String _paymentLabel(AppLocalizations? l10n) => friendlyPaymentLabel(paymentMethod, l10n);

  void _copyOrderId(BuildContext context, AppLocalizations? l10n) {
    Clipboard.setData(ClipboardData(text: orderId));
    ToastManager.show(
      context: context,
      message: l10n?.orderIdCopied ?? 'Order ID copied!',
      type: ToastType.success,
      duration: const Duration(seconds: 1),
    );
  }
}
