import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/screens/my_orders/widgets/feedback_sheet_parts.dart';

/// "Rate your experience" card with the average star rating so far; opens the rating page.
class RateExperienceTile extends StatelessWidget {
  final int orderId;
  final String orderSlug;
  final Future<void> Function() onRated;
  final double avgRating;

  const RateExperienceTile({
    super.key,
    required this.orderId,
    required this.orderSlug,
    required this.onRated,
    required this.avgRating,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final amber = ds.isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
    return DsCard(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.md),
      onTap: () => _openRatingPage(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: DsSize.tapTarget - DsSpace.sm),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n?.ratingExperience ?? 'Rate your experience',
                style: DsText.label(ds),
              ),
            ),
            ...List.generate(5, (i) {
              final starIndex = i + 1;
              IconData icon;
              Color color;
              if (avgRating >= starIndex) {
                icon = TablerIcons.star_filled;
                color = amber;
              } else if (avgRating >= starIndex - 0.5) {
                icon = TablerIcons.star_half_filled;
                color = amber;
              } else {
                icon = TablerIcons.star;
                color = unratedStarColor(ds);
              }
              return Padding(
                padding: const EdgeInsets.only(left: DsSpace.xs),
                child: Icon(icon, size: 22, color: color),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _openRatingPage(BuildContext context) async {
    final result = await GoRouter.of(context).push(
      AppRoutes.rateYourExp,
      extra: {
        'orderSlug': orderSlug,
        'orderId': orderId,
      },
    );
    if (result == true) {
      await onRated();
    }
  }
}
