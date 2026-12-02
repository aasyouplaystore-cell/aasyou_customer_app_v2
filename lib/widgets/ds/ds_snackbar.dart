import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/widgets/ds/ds_status_card.dart';
import 'package:flutter/material.dart';

/// Floating toast of the redesign: a rounded bar with a tone icon and white text. Success / warning /
/// error use the filled status colours (`ds.successFill` ...; AA with white in light and dark), anything
/// else the near-black theme snackbar. The icon says the tone without colour; a [DsSnackbar] is also a
/// live region, so screen readers read it.
///
/// ```dart
/// DsSnackbar.show(context, message: l10n.productSaved);                          // success
/// DsSnackbar.show(context, message: error, tone: DsTone.error);
/// DsSnackbar.show(context, message: l10n.offline, tone: DsTone.warning, actionLabel: l10n.retry, onAction: retry);
/// ```
abstract final class DsSnackbar {
  /// Shows [build] on the nearest ScaffoldMessenger (replacing a visible one).
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context, {
    required String message,
    DsTone tone = DsTone.success,
    String? actionLabel,
    VoidCallback? onAction,
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    return messenger.showSnackBar(
      build(
        context,
        message: message,
        tone: tone,
        actionLabel: actionLabel,
        onAction: onAction,
        backgroundColor: backgroundColor,
        duration: duration,
      ),
    );
  }

  /// Fill colour of a toast in [tone].
  static Color fill(DsPalette ds, DsTone tone) => switch (tone) {
    DsTone.success => ds.successFill,
    DsTone.warning => ds.warningFill,
    DsTone.error => ds.errorFill,
    _ => AppTheme.snackBarBackground(ds.brightness),
  };

  static IconData icon(DsTone tone) => switch (tone) {
    DsTone.success => Icons.check_circle_outline_rounded,
    DsTone.warning => Icons.warning_amber_rounded,
    DsTone.error => Icons.error_outline_rounded,
    _ => Icons.info_outline_rounded,
  };

  /// The [SnackBar] itself (for code that shows it through its own messenger).
  static SnackBar build(
    BuildContext context, {
    required String message,
    DsTone tone = DsTone.success,
    String? actionLabel,
    VoidCallback? onAction,
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 4),
  }) {
    final ds = context.ds;
    final fg = ds.onBrand;
    final hasAction = actionLabel != null && onAction != null;
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: backgroundColor ?? fill(ds, tone),
      elevation: 0, // flat like the rest of the redesign; the filled tone colour separates it
      shape: const RoundedRectangleBorder(borderRadius: DsRadius.tileAll),
      margin: const EdgeInsets.fromLTRB(DsSpace.lg, 0, DsSpace.lg, DsSpace.lg),
      padding: EdgeInsetsDirectional.fromSTEB(DsSpace.lg, DsSpace.xs, hasAction ? DsSpace.xs : DsSpace.lg, DsSpace.xs),
      duration: duration,
      content: Semantics(
        liveRegion: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
          child: Row(
            children: [
              ExcludeSemantics(child: Icon(icon(tone), color: fg, size: 22)),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
                  child: Text(
                    message,
                    style: DsText.body(ds).copyWith(color: fg, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              if (hasAction)
                TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    onAction();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: fg,
                    minimumSize: const Size(DsSize.tapTarget, DsSize.tapTarget),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    actionLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700, decoration: TextDecoration.underline)
                        .copyWith(decorationColor: fg),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
