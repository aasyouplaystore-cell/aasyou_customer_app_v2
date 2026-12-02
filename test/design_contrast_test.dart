import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations_en.dart';
import 'package:aasyou/l10n/app_localizations_hi.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/product_indicator.dart';

/// Phase 4 design batch (audit/FIXLOG-DESIGN.md). Computes the WCAG contrast
/// ratio of every colour that was changed, so a later edit cannot quietly
/// drop it below AA.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  const white = Colors.white;
  const lightTint = Color(0xFFF7FAFC); // AppTheme.mainLightContainerBgColor
  const darkPage = Color(0xFF0D0D0D); // AppTheme.mainDarkBackgroundColor
  const darkCard = Color(0xFF1A1A1A); // AppTheme.mainDarkContainerBgColor
  const darkNav = Color(0xFF111111);

  group('customer-app-04: brand orange', () {
    test('old #FF6A1F really fails with white (documents the finding)', () {
      expect(contrast(AppTheme.primaryColor, white), lessThan(3.0));
    });

    test('AA shade passes 4.5:1 both ways with white', () {
      expect(contrast(AppTheme.primaryColorAA, white),
          greaterThanOrEqualTo(4.5));
    });

    test('brand orange kept for text on dark surfaces passes there', () {
      expect(contrast(AppTheme.primaryColor, darkPage),
          greaterThanOrEqualTo(4.5));
      expect(contrast(AppTheme.primaryColor, darkCard),
          greaterThanOrEqualTo(4.5));
    });

    test('CTA and auth toast use the AA shade', () {
      final button =
          File('lib/utils/widgets/custom_button.dart').readAsStringSync();
      expect(button, contains('backgroundColor: AppTheme.primaryColorAA'));
      final toast =
          File('lib/utils/widgets/custom_toast.dart').readAsStringSync();
      expect(toast, contains('return AppTheme.primaryColorAA;'));
    });

    // audit/CROSS-REVIEW.md #2: every in-cart −/qty/+ stepper has white
    // controls, so none of them may be filled with the bright brand orange.
    test('no in-cart stepper is filled with the bright orange', () {
      final brightFill = RegExp(
          r'BoxDecoration\(\s*(//[^\n]*\n\s*)?color: (isInCart\s*\?\s*)?'
          r'AppTheme\.primaryColor\b(?!AA|\.with)');
      const steppers = {
        // Customer redesign: every product-card variant uses the one ds DsCartStepper (filled with the AA
        // brand #C2410C, ds.brand), counted below with the AppTheme.primaryColorAA fills.
        'lib/utils/widgets/custom_product_card.dart': 1,
        // product-detail bottom bar: one ds DsCartStepper (AA brand fill, ds.brand)
        'lib/screens/product_detail_page/widgets/product_bottom_cart_bar.dart': 1,
        // cart "edit add-ons" sheet footer
        'lib/screens/cart_page/widgets/addon_edit_bottom_sheet.dart': 1,
      };
      steppers.forEach((path, aaFills) {
        final src = File(path).readAsStringSync();
        expect(brightFill.hasMatch(src), isFalse, reason: path);
        expect(
            'AppTheme.primaryColorAA'.allMatches(src).length +
                'DsCartStepper('.allMatches(src).length,
            greaterThanOrEqualTo(aaFills),
            reason: path);
      });
    });
  });

  group('customer-app-05: toast backgrounds with white text', () {
    test('success and info pass 4.5:1', () {
      expect(contrast(ToastManager.successBackground, white),
          greaterThanOrEqualTo(4.5));
      expect(contrast(ToastManager.infoBackground, white),
          greaterThanOrEqualTo(4.5));
    });
  });

  group('customer-app-09: text fields', () {
    test('light label / hint (55% black) passes 4.5:1 on white and tint', () {
      final label = Colors.black.withValues(alpha: 0.55);
      expect(contrast(Color.alphaBlend(label, white), white),
          greaterThanOrEqualTo(4.5));
      expect(contrast(Color.alphaBlend(label, lightTint), lightTint),
          greaterThanOrEqualTo(4.5));
    });

    test('light border passes 3:1 on white and tint fills', () {
      expect(contrast(AppTheme.lightInputBorder, white),
          greaterThanOrEqualTo(3.0));
      expect(contrast(AppTheme.lightInputBorder, lightTint),
          greaterThanOrEqualTo(3.0));
    });

    test('dark border passes 3:1 on the dark page and card fills', () {
      for (final bg in [darkPage, darkCard]) {
        final border = Color.alphaBlend(AppTheme.darkInputBorder, bg);
        expect(contrast(border, bg), greaterThanOrEqualTo(3.0));
      }
    });

    test('dark theme hint passes 4.5:1 on the dark input fill', () {
      expect(contrast(AppTheme.darkInputHint, darkCard),
          greaterThanOrEqualTo(4.5));
    });
  });

  group('customer-app-15: dark bottom navigation', () {
    test('unselected label passes 4.5:1 on #111111', () {
      expect(contrast(AppTheme.darkNavUnselected, darkNav),
          greaterThanOrEqualTo(4.5));
    });

    test('theme and dashboard use the same token', () {
      final theme = File('lib/config/theme.dart').readAsStringSync();
      expect(theme, contains('unselectedItemColor: darkNavUnselected'));
      final dash =
          File('lib/screens/dashboard/view/dashboard.dart').readAsStringSync();
      expect(dash, contains('AppTheme.darkNavUnselected'));
      expect(dash.contains('0xFF6B6B6B'), isFalse);
    });
  });

  group('customer-app-08: veg / non-veg differ by shape', () {
    test('veg is a circle box, non-veg is a painted triangle', () {
      expect(productIndicatorMark(isVeg: true, color: Colors.green),
          isA<DecoratedBox>());
      expect(productIndicatorMark(isVeg: false, color: Colors.red),
          isA<CustomPaint>());
    });
  });

  group('customer-app-07: wishlist toggle tooltip strings', () {
    test('all three locales name the list', () {
      expect(AppLocalizationsEn().a11yAddToWishlist('Party'), 'Add to Party');
      expect(AppLocalizationsEn().a11yRemoveFromWishlist('Party'),
          'Remove from Party');
      expect(AppLocalizationsHi().a11yAddToWishlist('Party'), contains('Party'));
      expect(AppLocalizationsHiLatn().a11yRemoveFromWishlist('Party'),
          contains('Party'));
    });
  });
}
