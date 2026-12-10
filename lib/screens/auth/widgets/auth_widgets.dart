import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/bloc/language_bloc/language_bloc.dart';
import 'package:aasyou/config/global.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/utils/widgets/language_bottom_sheet.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Small pieces shared by the sign-in pages (batch B6 of the customer redesign). Visual only.

/// The coloured AasYou wordmark, falling back to plain text when the asset is missing.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key, this.height = 52});

  final double height;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return ExcludeSemantics(
      child: Image.asset(
        'assets/images/logo_with_name.png',
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Text(
          'AasYou',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: height * 0.8,
            fontWeight: FontWeight.w800,
            color: ds.brandText,
          ),
        ),
      ),
    );
  }
}

/// Login hero: the logo, the tagline and four small icons for what the app does (shops, delivery, offers,
/// wallet) on a soft brand wash. Decorative, so the icons are hidden from screen readers.
class AuthHero extends StatelessWidget {
  const AuthHero({super.key, required this.tagline});

  final String tagline;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    Widget bubble(IconData icon) => Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: ds.surface, shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: ds.brandText),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.xxl, DsSpace.lg, DsSpace.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ds.surfaceTint, ds.surfaceTint.withValues(alpha: ds.isDark ? 0.4 : 0.35)],
        ),
        borderRadius: BorderRadius.circular(DsRadius.sheet),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AuthLogo(height: 56),
          const SizedBox(height: DsSpace.sm),
          Text(tagline, textAlign: TextAlign.center, style: DsText.subtitle(ds).copyWith(color: ds.text)),
          const SizedBox(height: DsSpace.lg),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                bubble(Icons.storefront_rounded),
                const SizedBox(width: DsSpace.md),
                bubble(Icons.delivery_dining_rounded),
                const SizedBox(width: DsSpace.md),
                bubble(Icons.local_offer_rounded),
                const SizedBox(width: DsSpace.md),
                bubble(Icons.account_balance_wallet_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Translate icon + current language" pill that opens the same language sheet as the account page.
/// 48dp tall, outlined, readable on white and on dark.
class AuthLanguageChip extends StatelessWidget {
  const AuthLanguageChip({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<LanguageBloc, LanguageState>(
      builder: (context, state) {
        final code = state is LanguageLoaded ? state.languageCode : 'en';
        final current = Global.supportedLanguages.firstWhere(
          (lang) => lang['code'] == code,
          orElse: () => Global.supportedLanguages.first,
        );
        return Semantics(
          button: true,
          label: l10n?.selectLanguage ?? 'Select Language',
          excludeSemantics: true,
          child: Material(
            color: ds.surface,
            shape: StadiumBorder(side: BorderSide(color: ds.fieldBorder)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => LanguageBottomSheet.show(context),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
                child: Padding(
                  padding: const EdgeInsets.only(left: DsSpace.md, right: DsSpace.sm),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.translate_rounded, size: 18, color: ds.brandText),
                      const SizedBox(width: DsSpace.sm - 2),
                      Text(
                        current['nativeName']!,
                        style: DsText.body(ds).copyWith(fontWeight: FontWeight.w600, color: ds.textStrong),
                      ),
                      Icon(Icons.arrow_drop_down_rounded, size: 22, color: ds.textMuted),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Soft brand circle with an icon: the hero of the OTP / forgot password / verification pages.
class AuthHeroIcon extends StatelessWidget {
  const AuthHeroIcon({super.key, required this.icon, this.size = 96});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return ExcludeSemantics(
      child: Container(
        width: size + 24,
        height: size + 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: ds.brandSoft.withValues(alpha: 0.5)),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
          child: Icon(icon, size: size * 0.46, color: ds.brandText),
        ),
      ),
    );
  }
}

/// The phone field frame ([dsInputDecoration]) for `IntlPhoneField`; [hasError] paints the red outline
/// the pages used before (the page keeps its own error text row).
InputDecoration authPhoneDecoration(BuildContext context, {required String hint, bool hasError = false}) {
  final ds = context.ds;
  final base = dsInputDecoration(context, hint: hint);
  if (!hasError) return base;
  OutlineInputBorder red([double width = 1]) => OutlineInputBorder(
        borderRadius: DsRadius.inputAll,
        borderSide: BorderSide(color: ds.error, width: width),
      );
  return base.copyWith(enabledBorder: red(), focusedBorder: red(2));
}

/// Inline status line under a field (spinner / tick / cross + text), coloured by [color].
class AuthStatusLine extends StatelessWidget {
  const AuthStatusLine({super.key, required this.text, required this.color, this.icon});

  final String text;
  final Color color;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: DsSpace.sm - 2, left: DsSpace.xs),
      child: Row(
        children: [
          if (icon != null) ...[icon!, const SizedBox(width: DsSpace.sm - 2)],
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: color, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}
