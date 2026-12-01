import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/utils/widgets/custom_textfield.dart';

/// audit/CROSS-REVIEW.md #4: a tappable suffix icon must be a *named* button.
void main() {
  testWidgets('suffix button carries the label of its current action',
      (tester) async {
    final handle = tester.ensureSemantics();
    var submitted = false;
    var taps = 0;

    // Same shape as the store-detail search bar: the suffix runs the search,
    // then clears it once a search is submitted.
    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CustomTextFormField(
              suffixIcon: submitted ? Icons.close : Icons.search,
              suffixIconSemanticLabel: submitted ? 'Clear text' : 'Search',
              onSuffixIconTap: () => setState(() {
                taps++;
                submitted = !submitted;
              }),
            ),
          ),
        ),
      ),
    ));

    final search = find.bySemanticsLabel('Search');
    expect(search, findsOneWidget);
    expect(
      tester.getSemantics(search),
      matchesSemantics(label: 'Search', isButton: true, hasTapAction: true),
    );

    await tester.tap(find.byIcon(Icons.search));
    await tester.pump();
    expect(taps, 1);

    final clear = find.bySemanticsLabel('Clear text');
    expect(clear, findsOneWidget);
    expect(
      tester.getSemantics(clear),
      matchesSemantics(label: 'Clear text', isButton: true, hasTapAction: true),
    );

    handle.dispose();
  });

  test('a tappable suffix without a label is rejected', () {
    expect(
      () =>
          CustomTextFormField(suffixIcon: Icons.close, onSuffixIconTap: () {}),
      throwsAssertionError,
    );
    expect(
      () => CustomTextFormField(
          suffixIcon: Icons.close,
          suffixIconSemanticLabel: '',
          onSuffixIconTap: () {}),
      throwsAssertionError,
    );
    // Not tappable, or no icon: no label needed.
    expect(() => const CustomTextFormField(suffixIcon: Icons.search),
        returnsNormally);
    expect(() => CustomTextFormField(onSuffixIconTap: () {}), returnsNormally);
  });

  test('every caller with a tappable suffix passes a label', () {
    final callers = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => f.readAsStringSync().contains('onSuffixIconTap:'));
    for (final file in callers) {
      final src = file.readAsStringSync();
      if (file.path.endsWith('custom_textfield.dart')) continue;
      expect('onSuffixIconTap:'.allMatches(src).length,
          'suffixIconSemanticLabel:'.allMatches(src).length,
          reason: file.path);
    }
  });
}
