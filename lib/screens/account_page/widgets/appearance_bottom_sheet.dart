import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import '../../../bloc/theme_bloc/theme_bloc.dart';
import '../../../bloc/theme_bloc/theme_event.dart';

class AppearanceBottomSheet {
  static void show(BuildContext context) {
    showDsSheet<void>(
      context,
      useRootNavigator: true,
      builder: (sheetContext) => _AppearanceSheetContent(parentContext: context),
    );
  }
}

class _AppearanceSheetContent extends StatelessWidget {
  const _AppearanceSheetContent({required this.parentContext});

  final BuildContext parentContext;

  void _applyTheme(BuildContext context, ThemeMode mode) {
    // ThemeBloc drives MaterialApp.themeMode, which switches (and animates) the theme. The old extra
    // ThemeSwitcherProvider.changeTheme call needs an animated_theme_switcher ThemeProvider above the app,
    // which was never installed: it threw a null check on every pick and left this sheet open
    // (Crashlytics ThemeModelInheritedNotifier.of).
    context.read<ThemeBloc>().add(ThemeChanged(mode));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ds = context.ds;
    final currentMode = context.read<ThemeBloc>().state;

    Widget row(String label, IconData icon, ThemeMode mode) {
      final selected = currentMode == mode;
      return DsChoiceRow(
        title: label,
        selected: selected,
        leading: Icon(icon, size: DsSize.icon, color: selected ? ds.onBrandSoft : ds.text),
        onTap: () => _applyTheme(context, mode),
      );
    }

    return DsSheet(
      title: l10n.appearance,
      showClose: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          row(l10n.systemMode, TablerIcons.contrast, ThemeMode.system),
          const SizedBox(height: DsSpace.xs),
          row(l10n.lightMode, TablerIcons.sun, ThemeMode.light),
          const SizedBox(height: DsSpace.xs),
          row(l10n.darkMode, TablerIcons.moon, ThemeMode.dark),
        ],
      ),
    );
  }
}
