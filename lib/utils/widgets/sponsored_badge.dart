import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/ds/ds.dart';

enum SponsoredBadgeStyle { ribbon, chip }

/// "Ad" marker on sponsored products: a quiet grey chip (text 4.5:1) or the dark ribbon on a picture corner.
class SponsoredBadge extends StatelessWidget {
  final SponsoredBadgeStyle style;
  const SponsoredBadge({super.key, this.style = SponsoredBadgeStyle.ribbon});

  @override
  Widget build(BuildContext context) {
    final String label =
        AppLocalizations.of(context)?.sponsored ?? 'Sponsored';

    final bool isChip = style == SponsoredBadgeStyle.chip;

    if (isChip) return _buildChip(context, label);
    return _buildRibbon(context, label);
  }

  Widget _buildRibbon(BuildContext context, String label) {
    final ds = context.ds;
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          color: ds.textStrong,
          borderRadius: const BorderRadiusDirectional.only(
            topEnd: Radius.circular(6),
            bottomStart: Radius.circular(6),
          ),
        ),
        child: ExcludeSemantics(
          child: Icon(TablerIcons.ad, size: 14, color: ds.surface),
        ),
      ),
    );
  }

  Widget _buildChip(BuildContext context, String label) {
    final ds = context.ds;
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: ds.surfaceMuted,
          borderRadius: BorderRadius.circular(6),
        ),
        child: ExcludeSemantics(
          child: Text(
            AppLocalizations.of(context)?.cmnAdBadge ?? 'Ad',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: ds.textMuted,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
