import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/screens/product_detail_page/widgets/qa_card.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../../../../utils/widgets/custom_scaffold/custom_scaffold.dart';
import '../../bloc/product_faq_bloc/product_faq_bloc.dart';
import 'package:aasyou/l10n/app_localizations.dart';

class FaqListPage extends StatefulWidget {
  final String productSlug;
  const FaqListPage({super.key, required this.productSlug});

  @override
  State<FaqListPage> createState() => _FaqListPageState();
}

class _FaqListPageState extends State<FaqListPage> {

  @override
  void initState() {
    context.read<ProductFAQBloc>().add(FetchProductFAQ(productSlug: widget.productSlug));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      title: AppLocalizations.of(context)?.frequentlyAskedQuestions ?? 'Frequently asked questions',
      showAppBar: true,
      showViewCart: false,
      backgroundColor: context.ds.bg,
      body: DsContent(
        maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
        child: BlocBuilder<ProductFAQBloc, ProductFAQState>(
          builder: (context, state) {
            if (state is ProductFAQLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ProductFAQLoaded) {
              final faqData = state.productData;
              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
                itemCount: faqData.first.faqs.length,
                itemBuilder: (context, index) {
                  final faq = faqData.first.faqs[index];
                  return QaCard(
                    question: faq.question,
                    answer: faq.answer,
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
