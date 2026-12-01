import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/config/theme.dart';
import 'package:aasyou/utils/widgets/custom_button.dart';
import 'package:aasyou/utils/widgets/custom_textfield.dart';

/// audit/CROSS-REVIEW-2.md: CustomButton label colour and the focused
/// CustomTextFormField border, checked on the rendered widgets in both themes.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Widget _app(ThemeData theme, Widget child) => ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        theme: theme,
        home: Scaffold(body: Center(child: child)),
      ),
    );

/// Every `CustomButton(...)` call in [src], as source text.
Iterable<String> _customButtonCalls(String src) sync* {
  var from = 0;
  while (true) {
    final start = src.indexOf('CustomButton(', from);
    if (start < 0) return;
    var depth = 0;
    var i = start + 'CustomButton'.length;
    for (; i < src.length; i++) {
      if (src[i] == '(') depth++;
      if (src[i] == ')' && --depth == 0) break;
    }
    yield src.substring(start, i);
    from = i;
  }
}

void main() {
  final themes = {
    'light': AppTheme.lightTheme,
    'dark': AppTheme.darkTheme,
  };

  group('CROSS-REVIEW-2 #1: CustomButton labels', () {
    themes.forEach((name, theme) {
      testWidgets('$name: a label without its own colour renders white',
          (tester) async {
        // Same shape as the "Save Changes" / "Confirm" sheet footers.
        await tester.pumpWidget(_app(
          theme,
          CustomButton(
            onPressed: () {},
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Save Changes',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontFamily: AppTheme.fontFamily)),
                Text('100'),
              ],
            ),
          ),
        ));
        for (final label in ['Save Changes', '100']) {
          final rendered = tester
              .renderObject<RenderParagraph>(find.text(label))
              .text
              .style!
              .color!;
          expect(rendered, Colors.white, reason: label);
          expect(contrast(rendered, AppTheme.primaryColorAA),
              greaterThanOrEqualTo(4.5));
        }
      });
    });

    test('the old onPrimary labels fail on the AA fill (documents the bug)',
        () {
      for (final theme in themes.values) {
        expect(contrast(theme.colorScheme.onPrimary, AppTheme.primaryColorAA),
            lessThan(4.5));
      }
    });

    test('no CustomButton in lib/ colours its label with onPrimary', () {
      final files = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));
      for (final file in files) {
        for (final call in _customButtonCalls(file.readAsStringSync())) {
          expect(call.contains('colorScheme.onPrimary'), isFalse,
              reason: file.path);
        }
      }
    });
  });

  group('CROSS-REVIEW-2 #2: focused text-field border', () {
    Future<Color> focusedBorderColor(
        WidgetTester tester, ThemeData theme, Color? override) async {
      final focus = FocusNode();
      await tester.pumpWidget(_app(
        theme,
        CustomTextFormField(focusNode: focus, focusedBorderColor: override),
      ));
      focus.requestFocus();
      await tester.pump();
      final decorator =
          tester.widget<InputDecorator>(find.byType(InputDecorator));
      expect(decorator.isFocused, isTrue);
      focus.dispose();
      return decorator.decoration.focusedBorder!.borderSide.color;
    }

    testWidgets('light: AA orange, 3:1 on the light field fills',
        (tester) async {
      final c = await focusedBorderColor(tester, AppTheme.lightTheme, null);
      expect(c, AppTheme.primaryColorAA);
      for (final fill in [
        Colors.white,
        AppTheme.mainLightContainerBgColor,
        AppTheme.mainLightBackgroundColor2,
      ]) {
        expect(contrast(c, fill), greaterThanOrEqualTo(3.0), reason: '$fill');
      }
    });

    testWidgets('dark: brand orange kept, 3:1 on the dark field fills',
        (tester) async {
      final c = await focusedBorderColor(tester, AppTheme.darkTheme, null);
      expect(c, AppTheme.primaryColor);
      for (final fill in [
        AppTheme.mainDarkBackgroundColor,
        AppTheme.mainDarkContainerBgColor,
      ]) {
        expect(contrast(c, fill), greaterThanOrEqualTo(3.0), reason: '$fill');
      }
    });

    testWidgets('an explicit focusedBorderColor still wins', (tester) async {
      expect(
          await focusedBorderColor(tester, AppTheme.lightTheme, Colors.teal),
          Colors.teal);
    });
  });
}
