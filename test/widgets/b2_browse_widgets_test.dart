// Widget tests for the B2 browse pieces: the sort sheet, the filter / sort pill, the floating sheet close
// button and the search voice dialog - labels, 48dp targets and contrast in light and dark.
import 'package:aasyou/model/sorting_model/sorting_model.dart';
import 'package:aasyou/screens/product_listing_page/widgets/custom_filter_sort_btn_widget.dart';
import 'package:aasyou/screens/search_page/view/search_page.dart';
import 'package:aasyou/utils/widgets/custom_sorting_bottom_sheet.dart';
import 'package:aasyou/widgets/ds/ds_b2_sheet_close.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ds/ds_test_support.dart';

void main() {
  for (final b in Brightness.values) {
    final mode = b == Brightness.dark ? 'dark' : 'light';

    group('Filter / sort pill ($mode)', () {
      testWidgets('plain pill, then the soft brand pill with a tick when a filter is active', (tester) async {
        var taps = 0;
        await pumpKit(tester, b,
            child: Wrap(spacing: 8, children: [
              CustomFilterSortBtnWidget(iconData: Icons.tune, buttonName: 'Filter', onTap: () => taps++),
              CustomFilterSortBtnWidget(
                  iconData: Icons.swap_vert, buttonName: 'Price (low to high)', selected: true, onTap: () {}),
            ]));
        expect(find.text('Filter'), findsOneWidget);
        expect(find.byIcon(Icons.check), findsOneWidget);
        await tester.tap(find.text('Filter'));
        expect(taps, 1);
        await expectKitAccessible(tester);
      });
    });

    group('Sort sheet ($mode)', () {
      testWidgets('lists every option, marks the current one and reports the pick', (tester) async {
        SortOption? picked;
        await pumpKit(
          tester,
          b,
          home: LaunchPage(
            onPressed: (context) => CustomSortBottomSheet.show(
              context: context,
              currentSortType: SortType.relevance,
              onSortSelected: (o) => picked = o,
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.text('Sort by'), findsOneWidget);
        expect(find.text('Relevance (default)'), findsOneWidget);
        expect(find.text('Price (low to high)'), findsOneWidget);
        expect(find.byTooltip('Close'), findsOneWidget);
        final close = tester.getSize(find.byType(DsFloatingCloseButton));
        expect(close.height, greaterThanOrEqualTo(48));
        await expectKitAccessible(tester);

        await tester.tap(find.text('Price (low to high)'));
        await tester.pumpAndSettle();
        expect(picked?.type, SortType.priceLowToHigh);
        expect(find.text('Sort by'), findsNothing);
      });
    });

    group('Voice search dialog ($mode)', () {
      testWidgets('listening shows only Close; silence offers Retry and Close', (tester) async {
        final listening = ValueNotifier<bool>(true);
        var retried = 0;
        var closed = 0;
        await pumpKit(
          tester,
          b,
          home: Scaffold(
            body: SearchPopUp(isListening: listening, onRetry: () => retried++, onClose: () => closed++),
          ),
        );
        expect(find.text('Close'), findsOneWidget);
        expect(find.text('Retry'), findsNothing);

        listening.value = false;
        await tester.pump();
        expect(find.text('Retry'), findsOneWidget);
        await tester.tap(find.text('Retry'));
        await tester.tap(find.text('Close'));
        expect(retried, 1);
        expect(closed, 1);
      });
    });
  }
}
