import 'package:flutter/material.dart';
import 'package:aasyou/config/payment_config.dart';
import 'package:aasyou/screens/cart_page/widgets/cart_shops_note.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import '../../../config/helper.dart';

class PaymentOptionsPage extends StatefulWidget {
  final double totalAmount;
  final bool? isFromAddMoney;

  /// The shops the order goes to (checkout only): shown under the amount so the customer sees them
  /// before paying.
  final List<String> shopNames;

  const PaymentOptionsPage({
    super.key,
    required this.totalAmount,
    this.isFromAddMoney = false,
    this.shopNames = const [],
  });

  @override
  State<PaymentOptionsPage> createState() => _PaymentOptionsPageState();
}

class _PaymentOptionsPageState extends State<PaymentOptionsPage> {

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ds = context.ds;
    return CustomScaffold(
      showViewCart: false,
      backgroundColor: ds.bg,
      appBar: DsSubPageBar(
        title: l10n.ordPaymentOptions,
        onBack: () => Navigator.pop(context),
      ),
      body: ListView(
        padding: DsLayout.pageInsets(context,
            top: DsSpace.lg, bottom: DsSpace.xxl),
        children: [
          // Payment Summary
          _buildPaymentSummary(),
          if (widget.shopNames.isNotEmpty && widget.isFromAddMoney != true) ...[
            const SizedBox(height: DsSpace.md),
            CartShopsNote(shops: widget.shopNames, boxed: true),
          ],
          const SizedBox(height: DsSpace.xl),
          // Payment Options
          Padding(
            padding: const EdgeInsets.only(bottom: DsSpace.md),
            child: Semantics(
              header: true,
              child: Text(l10n.acctPaymentSelectHint,
                  style: DsText.sectionTitle(ds)),
            ),
          ),
          for (final method in PaymentConfig.allPaymentMethods)
            _buildPaymentOption(method: method),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary() {
    final l10n = context.l10n;
    final ds = context.ds;
    final isFromAddMoney = widget.isFromAddMoney ?? false;
    return DsCard(
      padding: const EdgeInsets.all(DsSpace.xl),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.toPay, style: DsText.subtitle(ds)),
                const SizedBox(height: DsSpace.xs),
                DsAmountText(
                  amount: widget.totalAmount,
                  showSign: false,
                  currencySymbol: AppHelpers.currency,
                  style: DsText.stat(ds).copyWith(
                      fontSize: 30, fontWeight: FontWeight.w800),
                ),
                if (isFromAddMoney) ...[
                  const SizedBox(height: DsSpace.xs),
                  Text(l10n.acctPaymentAddMoneyFor,
                      style: DsText.caption(ds)),
                ],
              ],
            ),
          ),
          const SizedBox(width: DsSpace.md),
          Container(
            width: 52,
            height: 52,
            decoration:
                BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
            child: Icon(Icons.account_balance_wallet_outlined,
                size: 26, color: ds.onBrandSoft),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({required PaymentMethod method}) {
    final ds = context.ds;
    final isEnabled = PaymentConfig.isPaymentMethodEnabledInSettings(method.id);
    final isFromAddMoney = widget.isFromAddMoney ?? false;
    if (!isEnabled) return const SizedBox.shrink();
    if (method.type == PaymentMethodType.cod && isFromAddMoney) {
      return const SizedBox.shrink();
    }
    return DsCard(
      margin: const EdgeInsets.only(bottom: DsSpace.md),
      padding: const EdgeInsets.symmetric(
          horizontal: DsSpace.lg, vertical: DsSpace.md),
      semanticLabel: method.name,
      onTap: () {
        Navigator.pop(context, method.type);
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(DsSpace.sm),
              decoration: BoxDecoration(
                color: ds.surfaceMuted,
                borderRadius: DsRadius.tileAll,
              ),
              child: ExcludeSemantics(child: method.getDisplayWidget(size: 28)),
            ),
            const SizedBox(width: DsSpace.lg),
            Expanded(
              child: Text(method.name, style: DsText.cardTitle(ds)),
            ),
            Icon(Icons.chevron_right_rounded, color: ds.textMuted),
          ],
        ),
      ),
    );
  }
}
