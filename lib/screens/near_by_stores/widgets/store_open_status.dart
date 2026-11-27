import 'package:flutter/material.dart';
import 'package:aasyou/l10n/app_localizations.dart';

/// "Open Now" / "Closed" with a coloured dot, shown inside the store info card
/// on the store page. It used to be a pill on top of the banner, where it
/// covered the shop's own photo/name (client, 2026-11-17).
class StoreOpenStatus extends StatelessWidget {
  const StoreOpenStatus({super.key, required this.isOpen});

  final bool isOpen;

  static const Color openColor = Color(0xFF1E9E4A);
  static const Color closedColor = Color(0xFFD32F2F);

  @override
  Widget build(BuildContext context) {
    final color = isOpen ? openColor : closedColor;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          isOpen
              ? (AppLocalizations.of(context)?.shopOpenNow ?? 'Open Now')
              : (AppLocalizations.of(context)?.storeClosed ?? 'Closed'),
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
