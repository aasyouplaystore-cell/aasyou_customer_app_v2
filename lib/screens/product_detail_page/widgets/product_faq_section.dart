import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_faq_bloc/product_faq_bloc.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Product FAQ (Q&A) section.
class ProductFaqSection extends StatelessWidget {
  final ProductData product;

  const ProductFaqSection({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ProductFAQBloc, ProductFAQState>(
      builder: (BuildContext context, ProductFAQState state) {
        if (state is ProductFAQLoaded) {
          final faqData = state.productData.first.faqs;
          if (faqData.isEmpty) return const SizedBox.shrink();
          void openAll() {
            GoRouter.of(context).push(
              AppRoutes.faqPage,
              extra: {'productSlug': product.slug},
            );
          }

          return Padding(
            padding: const EdgeInsets.only(top: DsSpace.sm),
            child: DsCard(
              padding: const EdgeInsets.only(top: DsSpace.xs, bottom: DsSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DsSectionHeader(
                    title: l10n.questionAndAnswers,
                    viewAllLabel: l10n.seeAll,
                    padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
                    onViewAll: openAll,
                  ),
                  const SizedBox(height: DsSpace.md),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
                    // The row sits in an unbounded-height parent (the page's scroll column), so the cards are
                    // sized by their content and stretched to the tallest one, never by Expanded.
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var index = 0; index < (faqData.length > 5 ? 5 : faqData.length); index++)
                            Padding(
                              padding: EdgeInsetsDirectional.only(end: index == 4 || index == faqData.length - 1 ? 0 : DsSpace.md),
                              child: GestureDetector(
                                onTap: openAll,
                                child: _QaItem(
                                  question: faqData[index].question,
                                  answer: faqData[index].answer,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _QaItem extends StatelessWidget {
  final String question;
  final String answer;

  const _QaItem({
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      width: 260,
      padding: const EdgeInsets.all(DsSpace.lg),
      decoration: BoxDecoration(
        color: ds.isDark ? ds.surfaceMuted : ds.bg,
        borderRadius: DsRadius.cardAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            question,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: ds.textStrong, height: 1.35),
          ),
          const SizedBox(height: DsSpace.sm),
          Text(
            answer,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: ds.text, height: 1.4),
          ),
        ],
      ),
    );
  }
}
