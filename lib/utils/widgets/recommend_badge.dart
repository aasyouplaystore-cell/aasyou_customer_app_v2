import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/ds/ds.dart';

enum RecommendBadgeStyle { pill, chip }

/// "Recommended" badge: filled brand (white text 5.2:1) with a sparkle.
class RecommendBadge extends StatelessWidget {
  final RecommendBadgeStyle style;
  const RecommendBadge({super.key, this.style = RecommendBadgeStyle.pill});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final Color bg = ds.brand;
    final Color fg = ds.onBrand;
    final String label =
        AppLocalizations.of(context)?.recommended ?? 'Recommended';

    final bool isChip = style == RecommendBadgeStyle.chip;
    final EdgeInsets padding = isChip
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
        : const EdgeInsets.symmetric(horizontal: 8, vertical: 3);
    final BorderRadius radius =
        isChip ? BorderRadius.circular(6) : DsRadius.pillAll;
    final double iconSize = isChip ? 11 : 12;
    final double fontSize = isChip ? 10 : 11;
    final double gap = isChip ? 3 : 4;

    return Semantics(
      label: label,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(color: bg, borderRadius: radius),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(TablerIcons.sparkles, size: iconSize, color: fg),
              SizedBox(width: gap),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    color: fg,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
