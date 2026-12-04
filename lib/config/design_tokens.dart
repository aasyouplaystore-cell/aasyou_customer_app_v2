// AasYou design tokens: the "Paytm-style, AasYou colours" redesign (Dec 2026), shared with the vendor app
// (seller-app/lib/config/design_tokens.dart; keep the two files in step).
// Source of truth: docs/VENDOR-APP-REDESIGN-2026-12.md ("AasYou design tokens") and, for the customer app,
// docs/CUSTOMER-APP-REDESIGN-2026-12.md. Every text/background pair used by the theme and lib/widgets/ds is
// checked for WCAG AA in test/design_tokens_contrast_test.dart.
//
// Read colours through the theme so light and dark both work:
//   final ds = context.ds;            // DsPalette of the current Theme
//   Container(color: ds.surface, child: Text('Hi', style: DsText.cardTitle(ds)));
import 'package:flutter/material.dart';

/// Colour tokens for one brightness. Registered on both app themes as a [ThemeExtension].
@immutable
class DsPalette extends ThemeExtension<DsPalette> {
  const DsPalette({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surfaceTint,
    required this.brand,
    required this.onBrand,
    required this.brandText,
    required this.brandAccent,
    required this.brandSoft,
    required this.onBrandSoft,
    required this.textStrong,
    required this.text,
    required this.textMuted,
    required this.divider,
    required this.fieldBorder,
    required this.success,
    required this.warning,
    required this.error,
    required this.successSoft,
    required this.warningSoft,
    required this.errorSoft,
    required this.shadow,
    required this.surfaceMuted,
    required this.info,
    required this.infoSoft,
    required this.accent,
    required this.accentSoft,
    required this.successFill,
    required this.errorFill,
  });

  final Brightness brightness;

  /// Page background (very light cool grey / near-black).
  final Color bg;

  /// Cards, sheets, top bar, bottom nav.
  final Color surface;

  /// Soft promo / status card background.
  final Color surfaceTint;

  /// Filled brand surfaces: action circles, primary buttons, FAB, active nav pill indicator outline.
  final Color brand;

  /// Text / icons on [brand].
  final Color onBrand;

  /// Brand-coloured text, links and line icons on [surface] / [bg] (lighter orange in dark).
  final Color brandText;

  /// Small highlights, badges, illustrations only - never text on white.
  final Color brandAccent;

  /// Icon tile backgrounds, selected chips, nav indicator.
  final Color brandSoft;

  /// Text / icons on [brandSoft].
  final Color onBrandSoft;

  /// Titles.
  final Color textStrong;

  /// Body text.
  final Color text;

  /// Subtitles, captions, inactive nav.
  final Color textMuted;

  /// Dividers and outlined chips (decorative, not a component boundary).
  final Color divider;

  /// Resting outline of text fields and the search pill (focus uses the 2dp brand outline).
  final Color fieldBorder;

  final Color success;
  final Color warning;
  final Color error;

  /// Soft fills behind [success] / [warning] / [error] text (status pills).
  final Color successSoft;
  final Color warningSoft;
  final Color errorSoft;

  /// Card shadow colour (see [DsShadow.card]).
  final Color shadow;

  /// Quiet neutral fill inside a white card: qty steppers, unselected chips, badges, the "#id" tile.
  /// [textMuted] and [textStrong] pass 4.5:1 on it.
  final Color surfaceMuted;

  /// Informational blue (UPI / wallet tender tags, links in a status line) and its soft pill fill.
  final Color info;
  final Color infoSoft;

  /// Secondary accent (violet: khata / store credit tags) and its soft pill fill.
  final Color accent;
  final Color accentSoft;

  /// Filled success / error shapes that carry white text or icons (bill-done tick, Pay credit,
  /// Refund). Unlike [success] / [error] (text colours, light in dark mode) white passes 4.5:1 on them,
  /// and they stand out 3:1 from [bg].
  final Color successFill;
  final Color errorFill;

  bool get isDark => brightness == Brightness.dark;

  /// Filled warning surface with white text (the dark-theme [warning] is a text colour that white
  /// fails on). [successFill] / [errorFill] are palette fields above.
  Color get warningFill => light.warning;

  /// Light tokens (the hero theme).
  static const DsPalette light = DsPalette(
    brightness: Brightness.light,
    bg: Color(0xFFF4F6FA),
    surface: Color(0xFFFFFFFF),
    surfaceTint: Color(0xFFFFF4EC),
    brand: Color(0xFFC2410C), // AppColors.primaryColor, 5.2:1 on white
    onBrand: Color(0xFFFFFFFF),
    brandText: Color(0xFFC2410C),
    brandAccent: Color(0xFFFF6A1F), // AppColors.brandAccent
    brandSoft: Color(0xFFFFEDE3), // AppColors.brandPrimarySoft
    onBrandSoft: Color(0xFFC2410C),
    textStrong: Color(0xFF111827),
    text: Color(0xFF374151),
    // Spec #6B7280 is 4.47:1 on bg / surfaceTint (fails AA); this slightly darker grey is 4.96:1 there.
    textMuted: Color(0xFF646B78),
    divider: Color(0xFFE5E7EB),
    fieldBorder: Color(0xFFD1D5DB),
    success: Color(0xFF15803D),
    warning: Color(0xFFB45309),
    error: Color(0xFFB91C1C),
    successSoft: Color(0xFFDCFCE7),
    warningSoft: Color(0xFFFFF7E0),
    errorSoft: Color(0xFFFEE2E2),
    shadow: Color(0x0F101828), // rgba(16,24,40,0.06)
    surfaceMuted: Color(0xFFEEF1F5),
    info: Color(0xFF1D4ED8),
    infoSoft: Color(0xFFE8F1FB),
    accent: Color(0xFF7E22CE),
    accentSoft: Color(0xFFF6E8FB),
    successFill: Color(0xFF15803D),
    errorFill: Color(0xFFB91C1C),
  );

  /// Dark tokens: same structure, dark surfaces. Filled brand stays #C2410C (white on it 5.2:1, the
  /// circle edge 3.3:1 on [surface]); brand-coloured text switches to the lighter #FB923C.
  static const DsPalette dark = DsPalette(
    brightness: Brightness.dark,
    bg: Color(0xFF0D1117),
    surface: Color(0xFF161B22),
    surfaceTint: Color(0xFF2B1D14),
    brand: Color(0xFFC2410C),
    onBrand: Color(0xFFFFFFFF),
    brandText: Color(0xFFFB923C), // AppColors.brandPrimaryDark
    brandAccent: Color(0xFFFF6A1F),
    brandSoft: Color(0xFF3A2416),
    onBrandSoft: Color(0xFFFB923C),
    textStrong: Color(0xFFE6EDF3),
    text: Color(0xFFE6EDF3),
    textMuted: Color(0xFF9DA7B3),
    divider: Color(0xFF30363D),
    fieldBorder: Color(0xFF3D444D),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
    successSoft: Color(0xFF12261A),
    warningSoft: Color(0xFF2A2110),
    errorSoft: Color(0xFF2D1517),
    shadow: Color(0x00000000), // no shadow on dark; cards separate by colour
    surfaceMuted: Color(0xFF21262D),
    info: Color(0xFF60A5FA),
    infoSoft: Color(0xFF172338),
    accent: Color(0xFFC084FC),
    accentSoft: Color(0xFF2A1B36),
    successFill: Color(0xFF15803D),
    errorFill: Color(0xFFDC2626),
  );

  /// Tokens for [brightness].
  static DsPalette of(Brightness brightness) => brightness == Brightness.dark ? dark : light;

  @override
  DsPalette copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceTint,
    Color? brand,
    Color? onBrand,
    Color? brandText,
    Color? brandAccent,
    Color? brandSoft,
    Color? onBrandSoft,
    Color? textStrong,
    Color? text,
    Color? textMuted,
    Color? divider,
    Color? fieldBorder,
    Color? success,
    Color? warning,
    Color? error,
    Color? successSoft,
    Color? warningSoft,
    Color? errorSoft,
    Color? shadow,
    Color? surfaceMuted,
    Color? info,
    Color? infoSoft,
    Color? accent,
    Color? accentSoft,
    Color? successFill,
    Color? errorFill,
  }) {
    return DsPalette(
      brightness: brightness,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceTint: surfaceTint ?? this.surfaceTint,
      brand: brand ?? this.brand,
      onBrand: onBrand ?? this.onBrand,
      brandText: brandText ?? this.brandText,
      brandAccent: brandAccent ?? this.brandAccent,
      brandSoft: brandSoft ?? this.brandSoft,
      onBrandSoft: onBrandSoft ?? this.onBrandSoft,
      textStrong: textStrong ?? this.textStrong,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      divider: divider ?? this.divider,
      fieldBorder: fieldBorder ?? this.fieldBorder,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      successSoft: successSoft ?? this.successSoft,
      warningSoft: warningSoft ?? this.warningSoft,
      errorSoft: errorSoft ?? this.errorSoft,
      shadow: shadow ?? this.shadow,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      successFill: successFill ?? this.successFill,
      errorFill: errorFill ?? this.errorFill,
    );
  }

  @override
  DsPalette lerp(ThemeExtension<DsPalette>? other, double t) {
    if (other is! DsPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return DsPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      surfaceTint: l(surfaceTint, other.surfaceTint),
      brand: l(brand, other.brand),
      onBrand: l(onBrand, other.onBrand),
      brandText: l(brandText, other.brandText),
      brandAccent: l(brandAccent, other.brandAccent),
      brandSoft: l(brandSoft, other.brandSoft),
      onBrandSoft: l(onBrandSoft, other.onBrandSoft),
      textStrong: l(textStrong, other.textStrong),
      text: l(text, other.text),
      textMuted: l(textMuted, other.textMuted),
      divider: l(divider, other.divider),
      fieldBorder: l(fieldBorder, other.fieldBorder),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      error: l(error, other.error),
      successSoft: l(successSoft, other.successSoft),
      warningSoft: l(warningSoft, other.warningSoft),
      errorSoft: l(errorSoft, other.errorSoft),
      shadow: l(shadow, other.shadow),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      info: l(info, other.info),
      infoSoft: l(infoSoft, other.infoSoft),
      accent: l(accent, other.accent),
      accentSoft: l(accentSoft, other.accentSoft),
      successFill: l(successFill, other.successFill),
      errorFill: l(errorFill, other.errorFill),
    );
  }
}

/// Monogram / category tile tints: (soft background, ink) pairs for product tiles that have no photo.
/// A product keeps its pair between sessions (picked by a hash of its name). The ink passes 4.5:1 on its
/// background in both themes (test/design_tokens_contrast_test.dart).
abstract final class DsTileTints {
  static const List<(Color, Color)> light = [
    (Color(0xFFFDEBD7), Color(0xFF92400E)), // amber
    (Color(0xFFFEF6D8), Color(0xFFA16207)), // gold
    (Color(0xFFE8F1FB), Color(0xFF1D4ED8)), // blue
    (Color(0xFFFFF3D6), Color(0xFF9A4A07)), // butter
    (Color(0xFFE9F7EC), Color(0xFF15803D)), // green
    (Color(0xFFF6E8FB), Color(0xFF7E22CE)), // violet
    (Color(0xFFFDE8E8), Color(0xFFB91C1C)), // red
    (Color(0xFFE7F6F5), Color(0xFF0F766E)), // teal
  ];

  static const List<(Color, Color)> dark = [
    (Color(0xFF2E2010), Color(0xFFFBBF24)), // amber
    (Color(0xFF2B2610), Color(0xFFFACC15)), // gold
    (Color(0xFF172338), Color(0xFF60A5FA)), // blue
    (Color(0xFF2E2410), Color(0xFFFCD34D)), // butter
    (Color(0xFF12261A), Color(0xFF4ADE80)), // green
    (Color(0xFF2A1B36), Color(0xFFC084FC)), // violet
    (Color(0xFF2D1517), Color(0xFFF87171)), // red
    (Color(0xFF0F2826), Color(0xFF2DD4BF)), // teal
  ];

  /// The pairs for [ds]'s brightness.
  static List<(Color, Color)> of(DsPalette ds) => ds.isDark ? dark : light;

  /// The pair for [title] (same index in light and dark, so a tile keeps its colour family).
  static (Color, Color) forTitle(DsPalette ds, String title) {
    final pairs = of(ds);
    return pairs[title.hashCode.abs() % pairs.length];
  }
}

/// `context.ds`: the [DsPalette] of the nearest Theme (falls back by brightness if a Theme lacks it).
extension DsContext on BuildContext {
  DsPalette get ds {
    final theme = Theme.of(this);
    return theme.extension<DsPalette>() ?? DsPalette.of(theme.brightness);
  }
}

/// Corner radii (dp).
abstract final class DsRadius {
  static const double card = 16;
  static const double sheet = 24;
  static const double input = 14;
  static const double dialog = 20;
  static const double chip = 999;
  static const double pill = 999;

  /// Small tiles inside cards: thumbnails, source options, snackbars, menus, skeleton blocks.
  static const double tile = 12;

  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  static const BorderRadius inputAll = BorderRadius.all(Radius.circular(input));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius tileAll = BorderRadius.all(Radius.circular(tile));
  static const BorderRadius dialogAll = BorderRadius.all(Radius.circular(dialog));
  static const BorderRadius sheetTop = BorderRadius.vertical(top: Radius.circular(sheet));
}

/// Spacing scale (dp): 4 / 8 / 12 / 16 / 20 / 24.
abstract final class DsSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;

  /// Page side padding and card inner padding.
  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets card = EdgeInsets.all(lg);
}

/// Sizes (dp).
abstract final class DsSize {
  /// Minimum tap target (WCAG / Material).
  static const double tapTarget = 48;
  static const double icon = 24;
  static const double actionCircle = 56;
  static const double avatar = 40;
  static const double buttonHeight = 48;
  static const double floatingPillHeight = 56;

  /// Smallest icon that still reads (pills, inline status): 16.
  static const double iconSm = 16;

  /// Content column cap on tablets / landscape (see `DsContent` / `DsLayout` in lib/widgets/ds): phones
  /// use the full width, wider screens centre a 600dp column so cards and forms keep phone proportions.
  static const double maxContentWidth = 600;

  /// Tablet form cap (address, profile, register, checkout fields): centred, never edge to edge.
  static const double maxFormWidth = 720;

  /// Tablet browse-page cap (home, listings, store page, markets): grids widen up to this, then centre.
  static const double maxPageWidth = 1200;

  /// Width of the NavigationRail of the expanded (landscape tablet) shell.
  static const double railWidth = 80;

  /// Left (master) pane of a two-pane screen (`DsTwoPane`).
  static const double masterPaneWidth = 380;
}

/// Shadows. Cards: elevation 0 with `0 1 3 rgba(16,24,40,0.06)`; none in dark.
abstract final class DsShadow {
  static List<BoxShadow> card(DsPalette ds) =>
      ds.isDark ? const [] : [BoxShadow(color: ds.shadow, blurRadius: 3, offset: const Offset(0, 1))];

  /// The floating bottom CTA: a little more lift so it reads above content.
  static List<BoxShadow> floating(DsPalette ds) => [
    BoxShadow(
      color: ds.isDark ? const Color(0x66000000) : const Color(0x29101828),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
}

/// Text styles (the app font comes from the theme). Pass the palette for the colour.
abstract final class DsText {
  /// Section title: 18 w700, near-black.
  static TextStyle sectionTitle(DsPalette ds) =>
      TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ds.textStrong, height: 1.25);

  /// Card / tile title: 16 w600.
  static TextStyle cardTitle(DsPalette ds) =>
      TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: ds.textStrong, height: 1.3);

  /// Body: 14.
  static TextStyle body(DsPalette ds) => TextStyle(fontSize: 14, color: ds.text, height: 1.4);

  /// Muted subtitle under a title: 13.
  static TextStyle subtitle(DsPalette ds) => TextStyle(fontSize: 13, color: ds.textMuted, height: 1.35);

  /// Caption: 12, muted.
  static TextStyle caption(DsPalette ds) => TextStyle(fontSize: 12, color: ds.textMuted, height: 1.3);

  /// Two-line labels under action circles and grid icons: 12.5 w500, dark grey.
  static TextStyle iconLabel(DsPalette ds) =>
      TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: ds.text, height: 1.25);

  /// Brand link ("View All"): 14 w600.
  static TextStyle link(DsPalette ds) => TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: ds.brandText);

  /// Money amounts: 16 w700.
  static TextStyle amount(DsPalette ds) =>
      TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ds.textStrong, height: 1.25);

  /// Big number on stat tiles / balance: 22 w700.
  static TextStyle stat(DsPalette ds) =>
      TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: ds.textStrong, height: 1.2);

  /// Button label: 15 w600.
  static const TextStyle button = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);

  /// Field label above an input: 14 w500, strong.
  static TextStyle label(DsPalette ds) =>
      TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: ds.textStrong, height: 1.3);

  /// Text typed into a field (and the value of a select field): 15.
  static TextStyle input(DsPalette ds) => TextStyle(fontSize: 15, color: ds.textStrong, height: 1.3);

  /// Placeholder of a field: 15, muted.
  static TextStyle hint(DsPalette ds) => TextStyle(fontSize: 15, color: ds.textMuted, height: 1.3);

  /// Status / info pill label: 12 w600 in the pill's foreground colour.
  static TextStyle pill(Color color) => TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color, height: 1.3);
}

/// Motion: calm, quick fades/slides, nothing bouncy.
abstract final class DsMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 220);
  static const Curve curve = Curves.easeOutCubic;
}
