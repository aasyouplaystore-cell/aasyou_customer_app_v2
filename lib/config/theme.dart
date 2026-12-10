import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'design_tokens.dart';

class AppTheme {
  /// App main color — designer mockup uses the brighter saturated orange
  /// (#FF6A1F) as the visible brand. The deeper rust (#C2410C) is kept
  /// only for hover/pressed semantic states below.
  ///
  /// Customer redesign (Dec 2026, docs/CUSTOMER-APP-REDESIGN-2026-12.md): new and redesigned widgets take the
  /// filled brand (#C2410C) from `context.ds.brand` and brand text from `context.ds.brandText`. This bright
  /// orange stays for the legacy widgets that still read it (and is never text on white: 2.9:1).
  static const Color primaryColor = Color(0xFFFF6A1F);
  static Color primaryVariant = primaryColor.withValues(alpha: 0.8);

  /// customer-app-04: same hue as [primaryColor], darkened only until white
  /// text on it (and it as text on white) reaches WCAG AA 4.5:1 (4.54:1).
  /// Used for CTA fills and orange text on light surfaces; [primaryColor]
  /// stays the brand accent everywhere else.
  static const Color primaryColorAA = Color(0xFFC65218);

  /// customer-app-04: orange for small text. Light surfaces get
  /// [primaryColorAA]; dark surfaces keep [primaryColor], which already
  /// passes there (≈6.8:1 on #0D0D0D).
  static Color primaryTextColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? primaryColor
          : primaryColorAA;

  /// Brand palette tokens
  static const Color brandPrimaryHover = Color(0xFFA8350A);
  static const Color brandPrimaryPressed = Color(0xFF9A2D0A);
  static const Color brandPrimaryDark = Color(0xFFFB923C);
  static const Color brandAccent = Color(0xFFFF6A1F);
  static const Color brandAccentFlame = Color(0xFFFFB020);
  static const Color brandPrimarySoft = Color(0xFFFFEDE3);

  static Color lightFontColor = Colors.black;
  static Color darkFontColor = Colors.white;

  /// Light Theme Colors
  static const Color mainLightBackgroundColor = Colors.white;

  /// Light section / page grey. Redesign: the token page grey #F4F6FA (was grey.shade200 #EEEEEE).
  static Color mainLightBackgroundColor2 = DsPalette.light.bg;
  static const Color mainLightContainerBgColor = Color(0xFFF7FAFC);
  static const Color lightSecondary = Color(0xFFE0E0E0);
  static const Color lightTertiary = Color(0xFF0D1117);
  static Color lightProductCardColor = Colors.grey.shade100;
  static const Color lightSubCategoryCardColor = Color(0xFFE5FBFF);
  static Color lightOutline = Colors.grey.shade200;
  static Color lightOutlineVariant = Colors.grey.shade300;

  /// Dark Theme Colors — 4-level surface elevation system. Redesign: the dark token surfaces (blue-black, same
  /// family as the vendor app) instead of the neutral #0D0D0D / #1A1A1A / #242424 / #2E2E2E.
  static const Color mainDarkBackgroundColor = Color(0xFF0D1117); // page bg (DsPalette.dark.bg)
  static const Color mainDarkContainerBgColor = Color(0xFF161B22); // cards L1 (DsPalette.dark.surface)
  static const Color darkSubCategoryCardColor = Color(0xFF21262D); // elevated cards L2 (DsPalette.dark.surfaceMuted)
  static const Color darkExtraCardColor = Color(0xFF30363D); // chips / inputs L3
  static const Color darkTertiary = Color(0xFFE6EDF3); // primary text (DsPalette.dark.textStrong)
  static Color darkProductCardColor = const Color(0xFF161B22);
  static Color darkOutline = const Color(0x1FFFFFFF);                 // 12% white border
  static Color darkOutlineVariant = const Color(0x0FFFFFFF);          // 6% white divider

  /// customer-app-09: text-field borders need 3:1 against the field fill and
  /// the page (WCAG 1.4.11). The general outline tokens above stay as they are
  /// for cards and dividers.
  static const Color lightInputBorder = Color(0xFF919191);  // was grey.shade200 #EEEEEE
  static const Color darkInputBorder = Color(0x5AFFFFFF);   // was 0x1FFFFFFF (12% white)

  /// Dark field hint. Redesign: the dark muted token (4.5:1 needs more than #828282 on the new #161B22).
  static const Color darkInputHint = Color(0xFF9DA7B3);     // was #828282, before that #6B6B6B

  /// customer-app-15: dark-mode bottom-nav unselected items (was #6B6B6B, then #7C7C7C). Redesign: the dark
  /// muted token, which keeps 4.5:1 on the new #161B22 nav bar.
  static const Color darkNavUnselected = Color(0xFF9DA7B3);

  /// Typography
  static const String fontFamily = 'LexendDeca';

  /// Messages Color
  static const Color errorColor = Color(0xFFB91C1C);
  static const Color successColor = Color(0xFF15803D);
  static const Color warningColor = Color(0xFFB45309);
  static const Color semanticInfo = Color(0xFF0369A1);

  /// Rating Star color
  static const Color ratingStarColor = brandAccentFlame;
  static const IconData ratingStarIcon = TablerIcons.star;
  static const IconData ratingStarIconFilled = TablerIcons.star_filled;
  static const IconData ratingStarIconHalfFilled = TablerIcons.star_half_filled;


  /// Delivery Time Widget Color
  static const Color deliveryTimeWidgetColor = Color(0xFFC2FBFF);

  /// Discount Card Color
  static const Color discountCardColor = Color(0xFF256533);
/*
  /// Sponsored Badge Color
  static const Color sponsoredBadgeColor = ;*/

  ///Coupon Card Colors
  static Color couponShadeColor = Colors.blue.shade50;
  static Color couponCollectBgColor = primaryColor.withValues(alpha: 0.1);

  /// Resolves a [ThemeMode] to a concrete [ThemeData].
  /// [brightness] is only used when [mode] is [ThemeMode.system].
  static ThemeData resolveFromMode(ThemeMode mode, Brightness brightness) {
    switch (mode) {
      case ThemeMode.dark:
        return darkTheme;
      case ThemeMode.system:
        return brightness == Brightness.dark ? darkTheme : lightTheme;
      case ThemeMode.light:
        return lightTheme;
    }
  }

  /// Light Theme.
  ///
  /// Customer redesign (Dec 2026, docs/CUSTOMER-APP-REDESIGN-2026-12.md): white rounded cards on the cool grey
  /// page, brand pill buttons, outlined chips, white bars. Colours come from [DsPalette]
  /// (lib/config/design_tokens.dart), registered as a ThemeExtension (`context.ds`).
  ///
  /// Legacy colour-scheme roles keep their meaning because ~500 widget reads depend on them: light `surface`
  /// is white (cards AND old full-white pages), `surfaceContainer` the grey section colour, `primary` the pale
  /// container tint (NOT the brand), `onPrimary` the product-card grey, `tertiary` the title text. Only their
  /// values moved to the tokens. Brand-coloured components get explicit component themes in [_theme].
  static ThemeData lightTheme = _theme(
    DsPalette.light,
    ColorScheme.light(
      surface: mainLightBackgroundColor,
      surfaceContainer: mainLightBackgroundColor2,
      primary: mainLightContainerBgColor,
      onPrimary: lightProductCardColor,
      onSecondary: lightSubCategoryCardColor,
      secondary: lightSecondary,
      tertiary: lightTertiary,
      outline: lightOutline,
      outlineVariant: lightOutlineVariant,
      onSecondaryContainer: Colors.grey[700],
      onSurface: DsPalette.light.textStrong,
      onSurfaceVariant: DsPalette.light.textMuted,
      error: DsPalette.light.error,
    ),
  );

  /// Dark Theme. Legacy roles as before: dark `surface` is the PAGE colour, `surfaceContainer` / `primary` /
  /// `onPrimary` the card colour, `onSecondary` the raised card, `secondary` chips and inputs.
  static ThemeData darkTheme = _theme(
    DsPalette.dark,
    ColorScheme.dark(
      surface: mainDarkBackgroundColor,
      surfaceContainer: mainDarkContainerBgColor,
      primary: mainDarkContainerBgColor,
      onPrimary: mainDarkContainerBgColor,
      onSecondary: darkSubCategoryCardColor,
      secondary: darkExtraCardColor,
      tertiary: darkTertiary,
      onSecondaryContainer: const Color(0xFF9E9E9E),
      outline: darkOutline,
      outlineVariant: darkOutlineVariant,
      onSurface: DsPalette.dark.text,
      onSurfaceVariant: DsPalette.dark.textMuted,
      error: Colors.red,
    ),
  );

  /// Snackbar background: near-black in light, raised dark grey in dark (the ds kit's DsSnackbar reads it).
  static Color snackBarBackground(Brightness brightness) =>
      brightness == Brightness.dark ? const Color(0xFF30363D) : DsPalette.light.textStrong;

  /// Snackbar text colour on [snackBarBackground].
  static Color snackBarForeground(Brightness brightness) =>
      brightness == Brightness.dark ? DsPalette.dark.text : Colors.white;

  /// 2dp focus outline for fields that follow the app theme: the filled brand in light (5.2:1 on white), the
  /// lighter brand text colour in dark (5.3:1+ on every dark surface). Used by DsSearchField.
  static OutlineInputBorder focusedFieldBorderOf(BuildContext context) {
    final ds = context.ds;
    return OutlineInputBorder(
      borderRadius: DsRadius.inputAll,
      borderSide: BorderSide(color: ds.isDark ? ds.brandText : ds.brand, width: 2),
    );
  }

  static ThemeData _theme(DsPalette ds, ColorScheme scheme) {
    const pill = StadiumBorder();
    const font = fontFamily;
    final dark = ds.isDark;
    return ThemeData(
      useMaterial3: true,
      brightness: ds.brightness,
      colorScheme: scheme,
      fontFamily: font,
      scaffoldBackgroundColor: dark ? mainDarkBackgroundColor : ds.surface,
      extensions: [ds],
      textSelectionTheme: TextSelectionThemeData(
        selectionColor: ds.brandAccent.withValues(alpha: 0.3),
        selectionHandleColor: ds.brand,
        cursorColor: dark ? ds.brandText : ds.brand,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: ds.surface,
        foregroundColor: ds.textStrong,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        centerTitle: false,
        iconTheme: IconThemeData(color: ds.textStrong),
        actionsIconTheme: IconThemeData(color: ds.textStrong),
        titleTextStyle: TextStyle(fontFamily: font, fontSize: 18, fontWeight: FontWeight.w700, color: ds.textStrong),
      ),
      cardTheme: CardThemeData(
        color: ds.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: ds.shadow,
        elevation: 0,
        margin: dark ? EdgeInsets.zero : null,
        // A hairline keeps the (few) legacy Cards visible on the old white pages as well as on the grey page.
        shape: RoundedRectangleBorder(
          borderRadius: DsRadius.cardAll,
          side: BorderSide(color: ds.divider, width: dark ? 0.5 : 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? ds.brand.withValues(alpha: 0.4) : ds.brand,
          ),
          foregroundColor: WidgetStateProperty.all(ds.onBrand),
          elevation: WidgetStateProperty.all(0),
          shape: WidgetStateProperty.all(pill),
          minimumSize: WidgetStateProperty.all(const Size(64, DsSize.buttonHeight)),
          padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: DsSpace.xl)),
          textStyle: WidgetStateProperty.all(DsText.button.copyWith(fontFamily: font)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? ds.brand.withValues(alpha: 0.4) : ds.brand,
          ),
          foregroundColor: WidgetStateProperty.all(ds.onBrand),
          shape: WidgetStateProperty.all(pill),
          minimumSize: WidgetStateProperty.all(const Size(64, DsSize.buttonHeight)),
          textStyle: WidgetStateProperty.all(DsText.button.copyWith(fontFamily: font)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? ds.textMuted : ds.brandText,
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(color: states.contains(WidgetState.disabled) ? ds.divider : ds.brandText),
          ),
          shape: WidgetStateProperty.all(pill),
          minimumSize: WidgetStateProperty.all(const Size(64, DsSize.buttonHeight)),
          padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: DsSpace.xl)),
          textStyle: WidgetStateProperty.all(DsText.button.copyWith(fontFamily: font)),
        ),
      ),
      // Text buttons keep the title colour they always had (dialog actions, "Clear" links); brand links use
      // DsButton(variant: DsButtonVariant.text) or DsText.link.
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.all(dark ? darkTertiary : lightTertiary),
          textStyle: WidgetStateProperty.all(const TextStyle(fontFamily: font, fontWeight: FontWeight.w600)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? Colors.white : null,
        ),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (!states.contains(WidgetState.selected)) return null;
          return states.contains(WidgetState.disabled) ? ds.brand.withValues(alpha: 0.45) : ds.brand;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? ds.brand : null,
        ),
      ),
      // Ticked boxes and chosen radios in the filled brand (the pale legacy `primary` made them look unticked).
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled) || states.contains(WidgetState.error)) return null;
          return states.contains(WidgetState.selected) ? ds.brand : null;
        }),
        checkColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) && !states.contains(WidgetState.disabled) ? ds.onBrand : null,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return null;
          return states.contains(WidgetState.selected) ? (dark ? ds.brandText : ds.brand) : null;
        }),
      ),
      inputDecorationTheme: dark
          // Dark fields stay filled on the card colour, as before the redesign.
          ? InputDecorationTheme(
              fillColor: mainDarkContainerBgColor,
              filled: true,
              border: const OutlineInputBorder(
                borderRadius: DsRadius.inputAll,
                borderSide: BorderSide(color: darkInputBorder, width: 0.5),
              ),
              enabledBorder: const OutlineInputBorder(
                borderRadius: DsRadius.inputAll,
                borderSide: BorderSide(color: darkInputBorder, width: 0.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: DsRadius.inputAll,
                borderSide: BorderSide(color: ds.brandText, width: 2),
              ),
              hintStyle: const TextStyle(color: darkInputHint),
            )
          // Light: only a stateful `border`, so fields that set their own border (almost all) keep it and
          // InputBorder.none fields stay borderless.
          : InputDecorationTheme(
              border: _fieldBorder(ds),
              fillColor: ds.surface,
              hintStyle: TextStyle(color: ds.textMuted),
            ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(color: states.contains(WidgetState.selected) ? ds.brandText : ds.divider),
        ),
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return ds.bg;
          return states.contains(WidgetState.selected) ? ds.brandSoft : ds.surface;
        }),
        labelStyle: _ChipLabel(ds, font),
        checkmarkColor: ds.onBrandSoft,
        iconTheme: IconThemeData(color: ds.brandText, size: 18),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: ds.text,
        textColor: ds.textStrong,
        titleTextStyle: TextStyle(fontFamily: font, fontSize: 16, fontWeight: FontWeight.w500, color: ds.textStrong),
        subtitleTextStyle: TextStyle(fontFamily: font, fontSize: 13, color: ds.textMuted),
      ),
      bottomNavigationBarTheme: dark
          // customer-app-15 token (pinned by test/design_contrast_test.dart); same value as the dark muted token.
          ? _bottomNavTheme(ds).copyWith(unselectedItemColor: darkNavUnselected)
          : _bottomNavTheme(ds),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ds.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: ds.brandSoft,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: font,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? ds.brandText : ds.textMuted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: DsSize.icon,
            color: states.contains(WidgetState.selected) ? ds.onBrandSoft : ds.textMuted,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: ds.surface,
        modalBackgroundColor: ds.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: DsRadius.sheetTop),
        clipBehavior: Clip.antiAlias,
        dragHandleColor: ds.fieldBorder,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ds.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: DsRadius.dialogAll),
        titleTextStyle: TextStyle(fontFamily: font, fontSize: 18, fontWeight: FontWeight.w700, color: ds.textStrong),
        contentTextStyle: TextStyle(fontFamily: font, fontSize: 14, height: 1.4, color: ds.text),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: ds.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: DsRadius.tileAll),
      ),
      dividerTheme: dark
          ? DividerThemeData(color: ds.divider, thickness: 0.5, space: 0)
          : DividerThemeData(color: ds.divider),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ds.brand,
        foregroundColor: ds.onBrand,
        elevation: 2,
        highlightElevation: 4,
        shape: pill,
        extendedTextStyle: DsText.button.copyWith(fontFamily: font),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: snackBarBackground(ds.brightness),
        contentTextStyle: TextStyle(fontFamily: font, fontSize: 14, color: snackBarForeground(ds.brightness)),
        actionTextColor: brandPrimaryDark,
        shape: const RoundedRectangleBorder(borderRadius: DsRadius.tileAll),
      ),
    );
  }

  /// White bottom navigation bar: brand active item, muted inactive ones, labels always shown.
  static BottomNavigationBarThemeData _bottomNavTheme(DsPalette ds) => BottomNavigationBarThemeData(
        backgroundColor: ds.surface,
        selectedItemColor: ds.isDark ? ds.brandText : ds.brand,
        unselectedItemColor: ds.textMuted,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontFamily: fontFamily, fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontFamily: fontFamily, fontSize: 12, fontWeight: FontWeight.w500),
      );

  /// Light outline for fields that set no border of their own: radius 14, resting [DsPalette.fieldBorder],
  /// focused 2dp brand, error in the error colour.
  static WidgetStateInputBorder _fieldBorder(DsPalette ds) => WidgetStateInputBorder.resolveWith((states) {
        var color = ds.fieldBorder;
        var width = 1.0;
        if (states.contains(WidgetState.error)) {
          color = ds.error;
          if (states.contains(WidgetState.focused)) width = 2;
        } else if (states.contains(WidgetState.focused)) {
          color = ds.brand;
          width = 2;
        } else if (states.contains(WidgetState.disabled)) {
          color = ds.divider;
        }
        return OutlineInputBorder(
          borderRadius: DsRadius.inputAll,
          borderSide: BorderSide(color: color, width: width),
        );
      });
}

/// Chip label: brand and semi-bold when selected, body colour otherwise.
class _ChipLabel extends WidgetStateTextStyle {
  const _ChipLabel(this._ds, this._font);

  final DsPalette _ds;
  final String _font;

  @override
  TextStyle resolve(Set<WidgetState> states) {
    final selected = states.contains(WidgetState.selected);
    return TextStyle(
      fontFamily: _font,
      fontSize: 13,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      color: selected ? _ds.onBrandSoft : _ds.text,
    );
  }
}
