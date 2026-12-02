import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/language_bloc/language_bloc.dart';
import '../../config/app_locales.dart';
import '../../config/global.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_routes.dart';
import '../../widgets/ds/ds.dart';
import '../auth/widgets/auth_widgets.dart';

/// First-launch language picker (English / हिंदी / Hinglish), shown once
/// before home and login. Tapping a language switches the app at once so
/// the reader sees the choice working; Continue keeps it, Skip keeps
/// English. Later changes go through Account > Language.
class LanguageSelectPage extends StatelessWidget {
  const LanguageSelectPage({super.key});

  /// Saves [code] (also when it is already the current language, so
  /// "Continue" on the default English still counts as a choice) and goes
  /// home.
  void _finish(BuildContext context, String code) {
    context.read<LanguageBloc>().add(ChangeLanguage(code));
    GoRouter.of(context).go(AppRoutes.home);
  }

  /// One-glyph badge of a language card: the script the language is written in.
  static String _glyph(Map<String, String> lang) {
    switch (lang['code']) {
      case AppLocales.hindi:
        return 'अ';
      case AppLocales.hinglish:
        return 'Aa';
      default:
        return 'A';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    return BlocBuilder<LanguageBloc, LanguageState>(
      builder: (context, state) {
        final selected =
            state is LanguageLoaded ? state.languageCode : AppLocales.english;
        return DsPage(
          backgroundColor: ds.surface,
          bottomBar: DsBottomBar(
            child: DsButton(
              key: const Key('language-continue'),
              height: 52,
              label: l10n?.langContinue ?? 'Continue',
              onPressed: () => _finish(context, selected),
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                  DsSpace.xxl, DsSpace.sm, DsSpace.xxl, DsSpace.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _finish(context, AppLocales.english),
                      style: TextButton.styleFrom(
                        foregroundColor: ds.textMuted,
                        minimumSize:
                            const Size(DsSize.tapTarget, DsSize.tapTarget),
                      ),
                      child: Text(l10n?.skip ?? 'Skip', style: DsText.button),
                    ),
                  ),
                  const SizedBox(height: DsSpace.sm),
                  const Center(
                      child: AuthHeroIcon(icon: Icons.translate_rounded)),
                  const SizedBox(height: DsSpace.xl),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n?.langPickerTitle ?? 'Choose your language',
                      textAlign: TextAlign.center,
                      style: DsText.stat(ds).copyWith(fontSize: 24),
                    ),
                  ),
                  const SizedBox(height: DsSpace.sm),
                  Text(
                    l10n?.langPickerSubtitle ??
                        'You can change it any time from Account > Language.',
                    textAlign: TextAlign.center,
                    style: DsText.body(ds)
                        .copyWith(color: ds.textMuted, height: 1.45),
                  ),
                  const SizedBox(height: DsSpace.xxl),
                  for (final lang in Global.supportedLanguages)
                    Padding(
                      padding: const EdgeInsets.only(bottom: DsSpace.md),
                      child: _LanguageCard(
                        glyph: _glyph(lang),
                        title: lang['nativeName']!,
                        sample: lang['sample']!,
                        selected: selected == lang['code'],
                        onTap: () => context
                            .read<LanguageBloc>()
                            .add(ChangeLanguage(lang['code']!)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.glyph,
    required this.title,
    required this.sample,
    required this.selected,
    required this.onTap,
  });

  final String glyph;
  final String title;
  final String sample;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Semantics(
      selected: selected,
      button: true,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      label: '$title, $sample',
      onTap: onTap,
      child: AnimatedContainer(
        duration: DsMotion.normal,
        decoration: BoxDecoration(
          borderRadius: DsRadius.cardAll,
          color: selected ? ds.brandSoft : ds.surface,
          border: Border.all(
            color: selected ? ds.brand : ds.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: DsRadius.cardAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 76),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: DsSpace.lg, vertical: DsSpace.md),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? ds.brand : ds.surfaceMuted,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        glyph,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: selected ? ds.onBrand : ds.textStrong,
                        ),
                      ),
                    ),
                    const SizedBox(width: DsSpace.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(title, style: DsText.cardTitle(ds).copyWith(fontSize: 17)),
                          const SizedBox(height: 2),
                          Text(sample, style: DsText.subtitle(ds)),
                        ],
                      ),
                    ),
                    const SizedBox(width: DsSpace.sm),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: selected ? ds.brand : ds.fieldBorder,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
