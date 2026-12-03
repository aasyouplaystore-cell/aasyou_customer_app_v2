import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../bloc/product_review_bloc/product_review_bloc.dart';
import '../../widgets/rating_info_card.dart';
import '../../widgets/review_rating_card.dart';

class ReviewRatingListPage extends StatefulWidget {
  final String productSlug;
  const ReviewRatingListPage({super.key, required this.productSlug});

  @override
  State<ReviewRatingListPage> createState() => _ReviewRatingListPageState();
}

class _ReviewRatingListPageState extends State<ReviewRatingListPage> {
  @override
  void initState() {
    context
        .read<ProductReviewBloc>()
        .add(FetchProductReview(productSlug: widget.productSlug));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return CustomScaffold(
      backgroundColor: ds.bg,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.reviewsRatings),
      ),
      showViewCart: false,
      body: DsContent(
        maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
        child: BlocBuilder<ProductReviewBloc, ProductReviewState>(
          builder: (context, state) {
            if (state is ProductReviewLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ProductReviewLoaded) {
              final reviewData = state.productReview;
              if (reviewData.isEmpty || reviewData.first.data.reviews.isEmpty) {
                return Center(
                  child: Text(
                    AppLocalizations.of(context)!.noReviewsAvailable,
                    style: DsText.subtitle(ds),
                  ),
                );
              }
              final reviews = reviewData.first.data.reviews;
              final hasSummary = reviewData.first.data.totalReviews > 0;
              // One scrolling list: summary card first, then every review.
              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                    DsSpace.md, DsSpace.md, DsSpace.md, DsSpace.xxl),
                itemCount: reviews.length + (hasSummary ? 1 : 0),
                itemBuilder: (context, index) {
                  if (hasSummary && index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: DsSpace.sm),
                      child: DsCard(
                        padding: const EdgeInsets.all(DsSpace.sm),
                        child: RatingInfoCard(reviewModel: reviewData.first),
                      ),
                    );
                  }
                  final i = hasSummary ? index - 1 : index;
                  final review = reviews[i];
                  return ReviewRatingCard(
                    rating: review.rating.toDouble(),
                    date: review.createdAt,
                    reviewText: review.comment,
                    index: i,
                    images: review.reviewImages,
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
      ),
      ),
    );
  }
}
