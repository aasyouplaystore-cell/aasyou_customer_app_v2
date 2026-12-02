import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// One row of the rating breakdown: "5 ★", a green bar and the share of reviews.
class RatingBarWidget extends StatelessWidget {
  final int score;
  final double percentage;
  const RatingBarWidget(
      {required this.score, required this.percentage, super.key});
  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final share = (percentage / 100).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            child: Text(
              '$score',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ds.textMuted),
            ),
          ),
          const SizedBox(width: DsSpace.sm),
          Expanded(
            child: ClipRRect(
              borderRadius: DsRadius.pillAll,
              child: Stack(
                children: [
                  Container(height: 6, color: ds.divider),
                  FractionallySizedBox(
                    widthFactor: share,
                    child: Container(height: 6, color: ds.success),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: DsSpace.sm),
          SizedBox(
            width: 36,
            child: Text(
              '${percentage.toInt()}%',
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 13, color: ds.textStrong),
            ),
          ),
        ],
      ),
    );
  }
}
