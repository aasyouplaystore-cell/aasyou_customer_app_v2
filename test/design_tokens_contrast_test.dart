import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/config/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Vendor redesign (docs/VENDOR-APP-REDESIGN-2026-12.md): every text / icon / border pair the tokens,
// the theme and lib/widgets/ds use meets WCAG AA - 4.5:1 for text, 3:1 for icons, large text and
// meaningful borders - in light and dark.
double ratio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

String hex(Color c) => '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

void expectAtLeast(Color fg, Color bg, double min, String what) {
  expect(ratio(fg, bg), greaterThanOrEqualTo(min), reason: '$what: ${hex(fg)} on ${hex(bg)}');
}

void main() {
  for (final ds in [DsPalette.light, DsPalette.dark]) {
    final mode = ds.isDark ? 'dark' : 'light';
    final pages = {'bg': ds.bg, 'surface': ds.surface, 'surfaceTint': ds.surfaceTint};

    group('$mode tokens', () {
      test('titles, body and muted text pass 4.5:1 on every page / card / promo background', () {
        pages.forEach((name, bg) {
          expectAtLeast(ds.textStrong, bg, 4.5, 'textStrong on $name');
          expectAtLeast(ds.text, bg, 4.5, 'text on $name');
          expectAtLeast(ds.textMuted, bg, 4.5, 'textMuted on $name');
        });
        // Muted captions and grid labels also sit on brandSoft icon tiles / selected chips.
        expectAtLeast(ds.textMuted, ds.brandSoft, 4.5, 'textMuted on brandSoft');
        expectAtLeast(ds.textStrong, ds.brandSoft, 4.5, 'textStrong on brandSoft');
      });

      test('brand links / active nav text pass 4.5:1 on bg and surface', () {
        expectAtLeast(ds.brandText, ds.surface, 4.5, 'brandText on surface');
        expectAtLeast(ds.brandText, ds.bg, 4.5, 'brandText on bg');
        expectAtLeast(ds.brandText, ds.surfaceTint, 4.5, 'brandText on surfaceTint');
      });

      test('labels on filled brand (buttons, action circles, FAB, badge) pass 4.5:1', () {
        expectAtLeast(ds.onBrand, ds.brand, 4.5, 'onBrand on brand');
      });

      test('selected chip / icon tile content passes 4.5:1 on brandSoft', () {
        expectAtLeast(ds.onBrandSoft, ds.brandSoft, 4.5, 'onBrandSoft on brandSoft');
      });

      test('filled brand shapes and brand line icons stand out 3:1 from their background', () {
        expectAtLeast(ds.brand, ds.surface, 3, 'brand circle on surface');
        expectAtLeast(ds.brand, ds.bg, 3, 'brand circle on bg');
        expectAtLeast(ds.brandText, ds.brandSoft, 3, 'brand icon on brandSoft tile');
        expectAtLeast(ds.brandText, ds.surface, 3, 'selected chip border on surface');
      });

      test('status colours pass 4.5:1 as text on surface, bg and their soft pills', () {
        for (final (name, fg, soft) in [
          ('success', ds.success, ds.successSoft),
          ('warning', ds.warning, ds.warningSoft),
          ('error', ds.error, ds.errorSoft),
        ]) {
          expectAtLeast(fg, ds.surface, 4.5, '$name on surface');
          expectAtLeast(fg, ds.bg, 4.5, '$name on bg');
          expectAtLeast(fg, soft, 4.5, '$name on ${name}Soft');
        }
      });

      test('focus and error outlines of fields pass 3:1 on the field surfaces', () {
        final focus = ds.isDark ? ds.brandText : ds.brand;
        for (final bg in [ds.surface, ds.bg]) {
          expectAtLeast(focus, bg, 3, 'focus outline');
          expectAtLeast(ds.error, bg, 3, 'error outline');
        }
      });

      test('filled status surfaces (toasts, destructive buttons) keep white text at 4.5:1', () {
        for (final (name, fill) in [
          ('successFill', ds.successFill),
          ('warningFill', ds.warningFill),
          ('errorFill', ds.errorFill),
        ]) {
          expectAtLeast(ds.onBrand, fill, 4.5, 'onBrand on $name');
        }
      });

      test('soft upload tile: hint text and dashed brand outline on surfaceTint', () {
        expectAtLeast(ds.text, ds.surfaceTint, 4.5, 'text on surfaceTint');
        expectAtLeast(ds.brandText, ds.surfaceTint, 3, 'dashed outline on surfaceTint');
      });

      test('snackbar text and action pass 4.5:1', () {
        final bg = AppTheme.snackBarBackground(ds.brightness);
        expectAtLeast(AppTheme.snackBarForeground(ds.brightness), bg, 4.5, 'snackbar text');
        expectAtLeast(AppTheme.brandPrimaryDark, bg, 4.5, 'snackbar action');
      });

      // POS rebuild T1 (docs/POS-REQUIREMENTS-2026-12.md): the pairs the POS screens draw through
      // PosTheme (lib/screen/pos/view/widgets/pos_theme.dart).
      group('POS', () {
        final cards = {'bg': ds.bg, 'surface': ds.surface};

        test('text on the quiet fill (steppers, chips, #id tile) passes 4.5:1', () {
          expectAtLeast(ds.textStrong, ds.surfaceMuted, 4.5, 'textStrong on surfaceMuted');
          expectAtLeast(ds.text, ds.surfaceMuted, 4.5, 'text on surfaceMuted');
          expectAtLeast(ds.textMuted, ds.surfaceMuted, 4.5, 'textMuted on surfaceMuted');
        });

        test('tender / status tags pass 4.5:1 on their soft pill and on the cards', () {
          for (final (name, fg, soft) in [
            ('info (UPI, wallet)', ds.info, ds.infoSoft),
            ('accent (khata, store credit)', ds.accent, ds.accentSoft),
            ('success (cash, stock left)', ds.success, ds.successSoft),
            ('warning (split, offline)', ds.warning, ds.warningSoft),
            ('error (refund, out of stock)', ds.error, ds.errorSoft),
          ]) {
            expectAtLeast(fg, soft, 4.5, '$name on its soft fill');
            cards.forEach((card, bg) => expectAtLeast(fg, bg, 4.5, '$name on $card'));
          }
        });

        test('selected tender tile: content on brandSoft, outline on surface', () {
          expectAtLeast(ds.onBrandSoft, ds.brandSoft, 4.5, 'onBrandSoft on brandSoft');
          expectAtLeast(ds.brandText, ds.surface, 3, 'selected outline on surface');
        });

        test('white on the filled success / error shapes passes 4.5:1, the shapes stand out 3:1', () {
          for (final fill in [ds.successFill, ds.errorFill]) {
            expectAtLeast(ds.onBrand, fill, 4.5, 'white on ${hex(fill)}');
            expectAtLeast(fill, ds.bg, 3, 'fill on bg');
          }
        });

        test('product monogram tiles: ink passes 4.5:1 on its tint', () {
          for (final (bg, ink) in DsTileTints.of(ds)) {
            expectAtLeast(ink, bg, 4.5, 'monogram ink');
          }
          expect(DsTileTints.light.length, DsTileTints.dark.length);
        });

        test('the charge bar total and money text pass on the white bar', () {
          expectAtLeast(ds.textStrong, ds.surface, 7, 'total on the charge bar');
          expectAtLeast(ds.textMuted, ds.surface, 4.5, 'items / qty summary on the charge bar');
        });
      });
    });
  }

  test('brandAccent is never a text colour on white (spec): it fails 4.5:1 there', () {
    expect(ratio(DsPalette.light.brandAccent, Colors.white), lessThan(4.5));
  });

  group('themes carry the tokens', () {
    test('both themes register their DsPalette', () {
      expect(AppTheme.lightTheme.extension<DsPalette>(), DsPalette.light);
      expect(AppTheme.darkTheme.extension<DsPalette>(), DsPalette.dark);
      // Customer legacy roles (lib/config/theme.dart): light pages stay white until a screen opts into ds.bg,
      // dark pages are the dark token page colour.
      expect(AppTheme.lightTheme.scaffoldBackgroundColor, DsPalette.light.surface);
      expect(AppTheme.darkTheme.scaffoldBackgroundColor, DsPalette.dark.bg);
      expect(AppTheme.darkTheme.colorScheme.surface, DsPalette.dark.bg);
      expect(AppTheme.darkTheme.colorScheme.surfaceContainer, DsPalette.dark.surface);
    });

    test('theme text roles pass on the theme surfaces', () {
      for (final t in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        final s = t.colorScheme;
        for (final bg in [s.surface, s.primary, s.surfaceContainer]) {
          expectAtLeast(s.onSurface, bg, 4.5, '${t.brightness} onSurface');
          expectAtLeast(s.tertiary, bg, 4.5, '${t.brightness} tertiary (titles)');
          expectAtLeast(s.onSurfaceVariant, bg, 4.5, '${t.brightness} onSurfaceVariant (hints)');
        }
      }
    });

    test('dark legacy constants follow the dark tokens and keep AA', () {
      expect(AppTheme.mainDarkBackgroundColor, DsPalette.dark.bg);
      expect(AppTheme.mainDarkContainerBgColor, DsPalette.dark.surface);
      expectAtLeast(AppTheme.darkNavUnselected, DsPalette.dark.surface, 4.5, 'dark nav unselected on the nav bar');
      expectAtLeast(AppTheme.darkInputHint, AppTheme.mainDarkContainerBgColor, 4.5, 'dark hint on the field');
      expectAtLeast(AppTheme.primaryColor, AppTheme.mainDarkBackgroundColor, 4.5, 'legacy orange text on dark');
      expectAtLeast(AppTheme.primaryColor, AppTheme.mainDarkContainerBgColor, 4.5, 'legacy orange text on dark cards');
    });

    test('context.ds follows the nearest Theme', () {
      final light = AppTheme.lightTheme;
      expect(light.extension<DsPalette>()!.isDark, isFalse);
      expect(DsPalette.of(Brightness.dark), DsPalette.dark);
      expect(DsPalette.light.lerp(DsPalette.dark, 1).bg, DsPalette.dark.bg);
    });
  });
}
