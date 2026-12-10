import 'package:flutter/material.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../../../l10n/app_localizations.dart';
import '../model/product_review_model.dart';
import '../view/product_detail_page.dart';

/// Rating summary: the average in big type with stars and the review count, and the 5-to-1 breakdown.
class RatingInfoCard extends StatelessWidget {
  final ProductReviewData reviewModel;
  const RatingInfoCard({super.key, required this.reviewModel});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final reviewData = reviewModel.data;

    // Safe parsing with fallbacks
    final rating = double.tryParse(reviewData.averageRating) ?? 0.0;
    final totalReviews = reviewData.totalReviews;

    // Safe rating breakdown parsing
    final ratingsMap = {
      5: double.tryParse(reviewData.ratingsBreakdown.star5) ?? 0.0,
      4: double.tryParse(reviewData.ratingsBreakdown.star4) ?? 0.0,
      3: double.tryParse(reviewData.ratingsBreakdown.star3) ?? 0.0,
      2: double.tryParse(reviewData.ratingsBreakdown.star2) ?? 0.0,
      1: double.tryParse(reviewData.ratingsBreakdown.star1) ?? 0.0,
    };

    return Container(
      padding: const EdgeInsets.all(DsSpace.lg),
      decoration: BoxDecoration(
        color: ds.isDark ? ds.surfaceMuted : ds.bg,
        borderRadius: DsRadius.cardAll,
      ),
      child: Row(
        children: [
          // Left side - Rating display
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Text(
                  rating.toStringAsFixed(1),
                  style: TextStyle(
                    color: ds.textStrong,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: DsSpace.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _buildDynamicStarRating(ds, rating),
                ),
                const SizedBox(height: DsSpace.xs),
                Text(
                  AppLocalizations.of(context)!.nReviews(totalReviews),
                  textAlign: TextAlign.center,
                  style: DsText.caption(ds),
                ),
              ],
            ),
          ),
          const SizedBox(width: DsSpace.lg),

          // Right side - Rating breakdown
          Expanded(
            flex: 3,
            child: Column(
              children: [
                for (int i = 5; i >= 1; i--)
                  RatingBarWidget(
                    score: i,
                    percentage: totalReviews > 0
                        ? (ratingsMap[i]! / totalReviews) * 100
                        : 0.0,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDynamicStarRating(DsPalette ds, double rating) {
    final empty = ds.isDark ? ds.divider : const Color(0xFFD1D5DB);
    List<Widget> stars = [];
    for (int i = 1; i <= 5; i++) {
      if (i <= rating) {
        stars.add(const Icon(AppTheme.ratingStarIconFilled, color: AppTheme.ratingStarColor, size: 18));
      } else if (i - 0.5 <= rating) {
        stars.add(const Icon(AppTheme.ratingStarIconHalfFilled, color: AppTheme.ratingStarColor, size: 18));
      } else {
        stars.add(Icon(AppTheme.ratingStarIconFilled, color: empty, size: 18));
      }
    }
    return stars;
  }
}
