import 'package:flutter/material.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/theme.dart';

class CustomScaffoldDefaultAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String? title;
  final List<Widget>? actions;

  const CustomScaffoldDefaultAppBar({
    super.key,
    this.title,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: title != null ? Text(title!) : null,
      // Redesign: the app font (the title rendered in the platform font without it), left-aligned 18 / w700.
      titleTextStyle: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.tertiary,
        fontSize: isTablet(context) ? 24 : 18,
      ),
      actions: actions,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shadowColor:
          Theme.of(context).colorScheme.surfaceContainer.withValues(alpha: 0.2),
    );
  }
}
