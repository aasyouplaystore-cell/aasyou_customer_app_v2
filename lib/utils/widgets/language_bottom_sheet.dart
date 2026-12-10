import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import '../../bloc/language_bloc/language_bloc.dart';
import '../../config/global.dart';
import '../../l10n/app_localizations.dart';

class LanguageBottomSheet extends StatefulWidget {
  const LanguageBottomSheet({super.key});

  @override
  State<LanguageBottomSheet> createState() => _LanguageBottomSheetState();

  static void show(BuildContext context) {
    showDsSheet<void>(
      context,
      useRootNavigator: true,
      builder: (context) => const LanguageBottomSheet(),
    );
  }
}

class _LanguageBottomSheetState extends State<LanguageBottomSheet> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return DsSheet(
      title: l10n.selectLanguage,
      showClose: true,
      dividerUnderTitle: true,
      padding: const EdgeInsets.fromLTRB(DsSpace.md, DsSpace.sm, DsSpace.md, 0),
      child: BlocBuilder<LanguageBloc, LanguageState>(
        builder: (context, state) {
          final currentCode = state is LanguageLoaded ? state.languageCode : 'en';

          return ListView.separated(
            shrinkWrap: true,
            itemCount: Global.supportedLanguages.length,
            separatorBuilder: (context, index) => const SizedBox(height: DsSpace.xs),
            itemBuilder: (context, index) {
              final language = Global.supportedLanguages[index];
              final code = language['code']!;
              return DsChoiceRow(
                title: language['nativeName']!,
                subtitle: language['sample'] ?? language['name']!,
                selected: currentCode == code,
                onTap: () {
                  if (currentCode != code) {
                    context.read<LanguageBloc>().add(ChangeLanguage(code));
                  }
                  Navigator.pop(context);
                },
              );
            },
          );
        },
      ),
    );
  }
}

/// Small "language" pill (globe icon + current language) that opens
/// [LanguageBottomSheet]. Used on the login screen so the language can be
/// picked before signing in.
class LanguageChip extends StatelessWidget {
  const LanguageChip({super.key, this.foreground = Colors.white});

  final Color foreground;

  @override
  Widget build(BuildContext context) {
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
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => LanguageBottomSheet.show(context),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: foreground.withValues(alpha: 0.6)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.translate, size: 16, color: foreground),
                  SizedBox(width: 6.w),
                  Text(
                    current['nativeName']!,
                    style: TextStyle(
                      color: foreground,
                      fontSize: isTablet(context) ? 16 : 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Icon(Icons.arrow_drop_down, size: 18, color: foreground),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
