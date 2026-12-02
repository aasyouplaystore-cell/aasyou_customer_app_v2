// A product with Q&A cards blanked the whole product page in a debug build: each card held an Expanded in a
// Column whose height is unbounded inside the horizontal scroller ("RenderFlex children have non-zero flex but
// incoming height constraints are unbounded"). The section must lay out inside the page's scrolling column.
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_faq_bloc/product_faq_bloc.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_detail_page/model/product_faq_model.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_faq_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _LoadedFaqBloc extends ProductFAQBloc {
  _LoadedFaqBloc(List<ProductFAQ> faqs) {
    // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
    emit(ProductFAQLoaded(message: 'ok', productData: [ProductFAQData(faqs: faqs)]));
  }
}

void main() {
  final faqs = [
    ProductFAQ(id: 1, question: 'Is this atta 100% whole wheat?', answer: 'Yes. It is made from whole wheat grains with no maida added.'),
    ProductFAQ(id: 2, question: 'How long does it stay fresh?', answer: 'Best before 3 months from packing; keep it in an airtight container.'),
    ProductFAQ(id: 3, question: 'A short one?', answer: 'Yes.'),
  ];

  for (final brightness in Brightness.values) {
    testWidgets('Q&A cards lay out inside the product page column (${brightness.name})', (tester) async {
      tester.view.physicalSize = const Size(412, 915) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final bloc = _LoadedFaqBloc(faqs);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              // The same nesting as the product page: a Column in a sliver, so its height is unbounded.
              body: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: BlocProvider<ProductFAQBloc>.value(
                      value: bloc,
                      child: Column(children: [ProductFaqSection(product: ProductData())]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Is this atta 100% whole wheat?'), findsOneWidget);
      expect(find.text('How long does it stay fresh?'), findsOneWidget);
      expect(find.text('A short one?'), findsOneWidget);
    });
  }
}
