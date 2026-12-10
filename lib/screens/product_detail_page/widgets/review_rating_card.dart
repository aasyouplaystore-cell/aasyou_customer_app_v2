import 'package:flutter/material.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// One customer review: green rating pill, date, the review photos and the text.
class ReviewRatingCard extends StatelessWidget {
  final double rating;
  final String date;
  final String reviewText;
  final List<String>? images;
  final int? maxLines;
  final int index;
  const ReviewRatingCard({
    super.key,
    required this.rating,
    required this.date,
    required this.reviewText,
    required this.index,
    this.maxLines,
    this.images,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: DsSpace.xs, horizontal: DsSpace.xs),
      padding: const EdgeInsets.all(DsSpace.md + 2),
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.cardAll,
        border: Border.all(color: ds.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              DsRating(rating: rating, pill: true),
              Text(formatIsoDateToCustomFormat(date), style: DsText.caption(ds)),
            ],
          ),
          if (images != null && images!.isNotEmpty) ...[
            const SizedBox(height: DsSpace.md),
            SizedBox(
              height: 56,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: images!.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsetsDirectional.only(end: DsSpace.sm),
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: DsRadius.tileAll,
                      border: Border.all(color: ds.divider),
                    ),
                    child: ClipRRect(
                      borderRadius: DsRadius.tileAll,
                      child: CustomImageContainer(
                        imagePath: images![index],
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: DsSpace.md),
          Text(
            reviewText,
            style: TextStyle(fontSize: 14, color: ds.text, height: 1.4),
            maxLines: maxLines ?? 100,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
