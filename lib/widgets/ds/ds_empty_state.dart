import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';

/// Centred empty state: an icon in a soft brand circle (or your illustration), one friendly line, an
/// optional detail line and an optional action button.
///
/// ```dart
/// DsEmptyState(icon: TablerIcons.receipt_off, title: 'No orders yet', message: 'New orders show up here.')
/// ```
class DsEmptyState extends StatelessWidget {
  const DsEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.illustration,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.secondaryActionIcon,
  });

  final String title;
  final String? message;
  final IconData icon;

  /// Replaces the icon circle (e.g. an SVG). Give it its own semantics or wrap it in ExcludeSemantics.
  final Widget? illustration;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Optional quieter action under the button (a brand text button, e.g. "Fast add").
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final IconData? secondaryActionIcon;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DsSpace.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            illustration ??
                ExcludeSemantics(
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                    child: Icon(icon, size: 44, color: ds.brandText),
                  ),
                ),
            const SizedBox(height: DsSpace.lg),
            Text(title, textAlign: TextAlign.center, style: DsText.cardTitle(ds)),
            if (message != null) ...[
              const SizedBox(height: DsSpace.xs + 2),
              Text(message!, textAlign: TextAlign.center, style: DsText.body(ds).copyWith(color: ds.textMuted)),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: DsSpace.xl),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
            if (secondaryActionLabel != null && onSecondaryAction != null) ...[
              const SizedBox(height: DsSpace.sm),
              TextButton.icon(
                onPressed: onSecondaryAction,
                icon: Icon(secondaryActionIcon ?? Icons.flash_on_rounded, size: 18),
                label: Text(secondaryActionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
