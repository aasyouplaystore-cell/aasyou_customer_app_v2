import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Money with Indian digit grouping: credits "+₹1,200.00" in green, debits "−₹500.00" in near-black
/// (transaction lists, wallet history).
///
/// ```dart
/// DsAmountText(amount: tx.amount, isCredit: tx.type == 'credit')
/// DsAmountText(amount: -500)            // sign from the value
/// DsAmountText(amount: 12450.5, showSign: false, style: DsText.stat(context.ds))
/// ```
class DsAmountText extends StatelessWidget {
  const DsAmountText({
    super.key,
    required this.amount,
    this.isCredit,
    this.currencySymbol = '₹',
    this.showSign = true,
    this.decimalDigits = 2,
    this.style,
    this.textAlign,
  });

  /// The value; its sign decides credit/debit unless [isCredit] is given.
  final num amount;
  final bool? isCredit;
  final String currencySymbol;

  /// "+" / "−" prefix. Without it the colour is the text colour (balances, totals).
  final bool showSign;
  final int decimalDigits;

  /// Base style (size/weight); the colour is set by credit/debit. Defaults to [DsText.amount].
  final TextStyle? style;
  final TextAlign? textAlign;

  bool get _credit => isCredit ?? amount >= 0;

  /// The amount as shown, e.g. "+₹1,23,456.50" (U+2212 minus for debits).
  static String format(num amount, {bool? isCredit, String currencySymbol = '₹', bool showSign = true, int decimalDigits = 2}) {
    final pattern = decimalDigits > 0 ? '#,##,##0.${'0' * decimalDigits}' : '#,##,##0';
    final digits = NumberFormat(pattern, 'en_IN').format(amount.abs());
    final credit = isCredit ?? amount >= 0;
    final sign = showSign ? (credit ? '+' : '−') : '';
    return '$sign$currencySymbol$digits';
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final text = format(
      amount,
      isCredit: isCredit,
      currencySymbol: currencySymbol,
      showSign: showSign,
      decimalDigits: decimalDigits,
    );
    final color = !showSign ? ds.textStrong : (_credit ? ds.success : ds.textStrong);
    return Semantics(
      // Screen readers say "minus" for an ASCII hyphen more reliably than for U+2212.
      label: text.replaceFirst('−', '-'),
      excludeSemantics: true,
      child: Text(text, textAlign: textAlign, style: (style ?? DsText.amount(ds)).copyWith(color: color)),
    );
  }
}
