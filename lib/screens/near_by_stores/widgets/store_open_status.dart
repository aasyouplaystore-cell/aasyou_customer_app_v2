import 'package:flutter/material.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// "Open Now" / "Closed" pill with a coloured dot, shown inside the store info card
/// on the store page. It used to be a pill on top of the banner, where it
/// covered the shop's own photo/name (client, 2026-11-17).
class StoreOpenStatus extends StatelessWidget {
  const StoreOpenStatus({super.key, required this.isOpen});

  final bool isOpen;

  /// Light-theme text colours (WCAG AA on the soft pill fills); dark mode reads them from the tokens.
  static const Color openColor = Color(0xFF15803D);
  static const Color closedColor = Color(0xFFB91C1C);

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final color = isOpen ? ds.success : ds.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isOpen ? ds.successSoft : ds.errorSoft,
        borderRadius: DsRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              isOpen
                  ? (AppLocalizations.of(context)?.shopOpenNow ?? 'Open Now')
                  : (AppLocalizations.of(context)?.storeClosed ?? 'Closed'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
