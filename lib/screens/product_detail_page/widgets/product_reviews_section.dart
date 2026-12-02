import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_review_bloc/product_review_bloc.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_detail_page/widgets/rating_info_card.dart';
import 'package:aasyou/screens/product_detail_page/widgets/review_rating_card.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Customer reviews section for the product detail page: summary card and the latest reviews side by side.
class ProductReviewsSection extends StatelessWidget {
  final ProductData product;

  const ProductReviewsSection({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ProductReviewBloc, ProductReviewState>(
      builder: (BuildContext context, ProductReviewState state) {
        if (state is ProductReviewLoaded) {
          final data = state.productReview.first.data;
          if (data.totalReviews > 0 || data.reviews.isNotEmpty) {
            return Padding(
              padding: const EdgeInsets.only(top: DsSpace.sm),
              child: DsCard(
                padding: const EdgeInsets.only(top: DsSpace.xs, bottom: DsSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DsSectionHeader(
                      title: l10n.customerReviews,
                      viewAllLabel: l10n.seeAll,
                      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
                      onViewAll: () {
                        GoRouter.of(context).push(
                          AppRoutes.reviewRatingPage,
                          extra: {'productSlug': product.slug},
                        );
                      },
                    ),
                    if (data.totalReviews > 0)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            DsSpace.lg, DsSpace.md, DsSpace.lg, 0),
                        child: RatingInfoCard(
                          reviewModel: state.productReview.first,
                        ),
                      ),
                    const SizedBox(height: DsSpace.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: DsSpace.md),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: data.reviews
                              .take(5)
                              .toList()
                              .asMap()
                              .entries
                              .map((entry) {
                            final review = entry.value;
                            return SizedBox(
                              width: 280,
                              child: ReviewRatingCard(
                                rating: review.rating.toDouble(),
                                date: review.createdAt,
                                reviewText: review.comment,
                                index: entry.key,
                                images: review.reviewImages,
                                maxLines: 10,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        }
        return const SizedBox.shrink();
      },
    );
  }
}
