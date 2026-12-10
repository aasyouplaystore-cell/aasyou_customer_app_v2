import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';

/// Look of a [DsButton].
enum DsButtonVariant {
  /// Brand pill, white label: the one primary action of a screen / sheet / dialog.
  filled,

  /// Brand outline pill: the secondary action next to a filled one.
  outline,

  /// Brand text only: tertiary actions, "View all", "Skip".
  text,

  /// Soft brand fill with brand label: a quieter primary action inside cards ("+ Add").
  tonal,
}

/// Pill button of the redesign (48dp tall, 15 w600 label, optional leading icon and loading state).
///
/// ```dart
/// DsButton(label: l10n.save, onPressed: save)                                    // filled, full width
/// DsButton(label: l10n.cancel, variant: DsButtonVariant.outline, onPressed: close)
/// DsButton(label: l10n.delete, destructive: true, onPressed: remove)           // error-red fill
/// DsButton(label: l10n.save, loading: state.isSaving, onPressed: save)         // spinner, not tappable
/// DsButton(label: l10n.add, icon: Icons.add_rounded, expand: false, onPressed: add)
/// ```
/// While [loading] the button keeps its size and colour, ignores taps and is announced as "Loading".
class DsButton extends StatelessWidget {
  const DsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = DsButtonVariant.filled,
    this.icon,
    this.loading = false,
    this.destructive = false,
    this.expand = true,
    this.height = DsSize.buttonHeight,
    this.semanticLabel,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final DsButtonVariant variant;
  final IconData? icon;
  final bool loading;

  /// Error colour instead of brand (delete, logout, cancel subscription).
  final bool destructive;

  /// Full width (default) or just as wide as the label.
  final bool expand;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final accent = destructive ? ds.errorFill : ds.brand;
    final accentText = destructive ? ds.error : ds.brandText;
    final softFill = destructive ? ds.errorSoft : ds.brandSoft;
    final enabled = onPressed != null && !loading;

    final (Color fill, Color fg, BorderSide side) = switch (variant) {
      DsButtonVariant.filled => (accent, ds.onBrand, BorderSide.none),
      DsButtonVariant.outline => (Colors.transparent, accentText, BorderSide(color: accentText)),
      DsButtonVariant.text => (Colors.transparent, accentText, BorderSide.none),
      DsButtonVariant.tonal => (softFill, destructive ? ds.error : ds.onBrandSoft, BorderSide.none),
    };
    final disabledOnly = onPressed == null;
    final style = ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(
        disabledOnly && variant == DsButtonVariant.filled ? accent.withValues(alpha: 0.4) : fill,
      ),
      foregroundColor: WidgetStatePropertyAll(disabledOnly && variant != DsButtonVariant.filled ? ds.textMuted : fg),
      overlayColor: WidgetStatePropertyAll(fg.withValues(alpha: 0.12)),
      side: WidgetStatePropertyAll(
        disabledOnly && variant == DsButtonVariant.outline ? BorderSide(color: ds.divider) : side,
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: WidgetStatePropertyAll(Size(DsSize.tapTarget, height)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: variant == DsButtonVariant.text ? DsSpace.md : DsSpace.xl),
      ),
      textStyle: WidgetStatePropertyAll(DsText.button.copyWith(fontFamily: AppTheme.fontFamily)),
      tapTargetSize: MaterialTapTargetSize.padded,
    );

    final content = loading
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: disabledOnly && variant != DsButtonVariant.filled ? ds.textMuted : fg,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: DsSpace.sm)],
              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center)),
            ],
          );

    // Colours are state-independent above, so a loading button (onPressed null here) keeps its look.
    Widget button = TextButton(onPressed: enabled ? onPressed : null, style: style, child: content);
    if (loading || semanticLabel != null) {
      button = Semantics(
        label: loading ? '${semanticLabel ?? label}, ${context.l10n.loading}' : semanticLabel,
        button: true,
        enabled: enabled,
        onTap: enabled ? onPressed : null,
        excludeSemantics: true,
        child: button,
      );
    }
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
