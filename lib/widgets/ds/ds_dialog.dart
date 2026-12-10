import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_button.dart';
import 'package:aasyou/widgets/ds/ds_status_card.dart';
import 'package:flutter/material.dart';

/// Dialog of the redesign: white, radius 20, optional icon in a soft tone circle, bold centred title,
/// body text and pill buttons (outline cancel + filled confirm, side by side; stacked when narrow).
///
/// Most callers want [showDsConfirmDialog]. Build [DsDialog] yourself for custom [content]:
///
/// ```dart
/// showDialog(context: context, builder: (_) => DsDialog(
///   title: l10n.setPrice,
///   content: DsTextField(controller: price, keyboardType: TextInputType.number),
///   actions: [DsButton(label: l10n.save, onPressed: save)],
/// ));
/// ```
class DsDialog extends StatelessWidget {
  const DsDialog({
    super.key,
    required this.title,
    this.message,
    this.content,
    this.icon,
    this.illustration,
    this.tone = DsTone.brand,
    this.actions = const [],
    this.centered,
  });

  final String title;
  final String? message;

  /// Custom body under [message] (fields, lists).
  final Widget? content;
  final IconData? icon;

  /// Replaces the icon circle (an SVG, an image).
  final Widget? illustration;

  /// Colour of the icon circle.
  final DsTone tone;

  /// Buttons, usually `DsButton`s; two sit side by side, more stack.
  final List<Widget> actions;

  /// Centre title and message; defaults to true when there is an icon / illustration.
  final bool? centered;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final isCentered = centered ?? (icon != null || illustration != null);
    final colors = dsToneColors(ds, tone);
    final align = isCentered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = isCentered ? TextAlign.center : TextAlign.start;
    return Dialog(
      backgroundColor: ds.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: DsRadius.dialogAll),
      insetPadding: const EdgeInsets.symmetric(horizontal: DsSpace.xxl, vertical: DsSpace.xxl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(DsSpace.xxl, DsSpace.xxl, DsSpace.xxl, DsSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: align,
            children: [
              if (illustration != null) ...[
                illustration!,
                const SizedBox(height: DsSpace.lg),
              ] else if (icon != null) ...[
                ExcludeSemantics(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: tone == DsTone.neutral ? ds.bg : colors.background,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 30, color: tone == DsTone.neutral ? ds.text : colors.foreground),
                  ),
                ),
                const SizedBox(height: DsSpace.lg),
              ],
              Semantics(
                header: true,
                child: Text(title, textAlign: textAlign, style: DsText.sectionTitle(ds)),
              ),
              if (message != null && message!.isNotEmpty) ...[
                const SizedBox(height: DsSpace.sm),
                Text(message!, textAlign: textAlign, style: DsText.body(ds).copyWith(height: 1.45)),
              ],
              if (content != null) ...[
                const SizedBox(height: DsSpace.lg),
                content!,
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: DsSpace.xxl),
                _DialogActions(actions: actions),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogActions extends StatelessWidget {
  const _DialogActions({required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Two buttons side by side when each gets at least ~120dp (and the text scale is normal).
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final sideBySide = actions.length == 2 && constraints.maxWidth >= 260 && scale <= 1.3;
        if (sideBySide) {
          return Row(
            children: [
              Expanded(child: actions[0]),
              const SizedBox(width: DsSpace.md),
              Expanded(child: actions[1]),
            ],
          );
        }
        // Stacked: the primary (last) action on top.
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = actions.length - 1; i >= 0; i--) ...[
              actions[i],
              if (i > 0) const SizedBox(height: DsSpace.sm),
            ],
          ],
        );
      },
    );
  }
}

/// Confirm / alert dialog. Resolves to true when confirmed, false when cancelled, null when dismissed.
/// [onConfirm] / [onCancel] run after the dialog closes (handy for existing callback-style code).
///
/// ```dart
/// final ok = await showDsConfirmDialog(
///   context,
///   title: l10n.deleteProduct,
///   message: l10n.deleteProductMessage,
///   icon: Icons.delete_outline_rounded,
///   destructive: true,
///   confirmLabel: l10n.delete,
/// );
/// if (ok == true) bloc.add(DeleteProduct(id));
/// ```
/// Pass `cancelLabel: ''` for a single-button notice.
Future<bool?> showDsConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  Widget? content,
  IconData? icon,
  Widget? illustration,
  DsTone? tone,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
  bool barrierDismissible = true,
  VoidCallback? onConfirm,
  VoidCallback? onCancel,
}) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) => DsDialog(
      title: title,
      message: message,
      content: content,
      icon: icon,
      illustration: illustration,
      tone: tone ?? (destructive ? DsTone.error : DsTone.brand),
      actions: [
        if (cancelLabel == null || cancelLabel.isNotEmpty)
          DsButton(
            label: cancelLabel ?? l10n.cancel,
            variant: DsButtonVariant.outline,
            onPressed: () => Navigator.pop(dialogContext, false),
          ),
        DsButton(
          label: confirmLabel ?? l10n.confirm,
          destructive: destructive,
          onPressed: () => Navigator.pop(dialogContext, true),
        ),
      ],
    ),
  );
  if (result == true) onConfirm?.call();
  if (result == false) onCancel?.call();
  return result;
}
