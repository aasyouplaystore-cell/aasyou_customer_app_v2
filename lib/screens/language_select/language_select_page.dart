import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/language_bloc/language_bloc.dart';
import '../../config/app_locales.dart';
import '../../config/global.dart';
import '../../config/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../router/app_routes.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: BlocBuilder<LanguageBloc, LanguageState>(
          builder: (context, state) {
            final selected = state is LanguageLoaded
                ? state.languageCode
                : AppLocales.english;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _finish(context, AppLocales.english),
                      child: Text(l10n?.skip ?? 'Skip'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Icon(Icons.translate,
                      size: 44, color: AppTheme.primaryColor),
                  const SizedBox(height: 16),
                  Text(
                    l10n?.langPickerTitle ?? 'Choose your language',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n?.langPickerSubtitle ??
                        'You can change it any time from Account > Language.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(height: 28),
                  for (final lang in Global.supportedLanguages)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _LanguageCard(
                        title: lang['nativeName']!,
                        sample: lang['sample']!,
                        selected: selected == lang['code'],
                        onTap: () => context
                            .read<LanguageBloc>()
                            .add(ChangeLanguage(lang['code']!)),
                      ),
                    ),
                  const Spacer(),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      key: const Key('language-continue'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => _finish(context, selected),
                      child: Text(
                        l10n?.langContinue ?? 'Continue',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.title,
    required this.sample,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String sample;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? AppTheme.primaryColor.withValues(alpha: 0.08)
                : scheme.surface,
            border: Border.all(
              color: selected
                  ? AppTheme.primaryColor
                  : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sample,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected ? AppTheme.primaryColor : scheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
