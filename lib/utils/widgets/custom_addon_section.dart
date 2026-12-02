import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/utils/widgets/product_indicator.dart';
import 'package:aasyou/utils/widgets/shake_widget.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../../config/helper.dart';

/// One add-on group (e.g. "Spice level", "Add extras"): title, a "Required" tag, the "select 1 / any" hint, a
/// shaking error when a required group is empty, and the items in a white card with radio / check marks.
class CustomAddonSection extends StatefulWidget {
  final AddonGroup group;

  /// IDs of items currently selected inside this group.
  final Set<int> selectedItemIds;

  /// Called whenever the selection changes.
  final ValueChanged<Set<int>> onChanged;

  /// When true AND the group is required, the inline error message is shown.
  final bool showError;

  /// Monotonically-increasing counter that re-triggers the shake animation.
  final int shakeSeed;

  const CustomAddonSection({
    super.key,
    required this.group,
    required this.selectedItemIds,
    required this.onChanged,
    this.showError = false,
    this.shakeSeed = 0,
  });

  @override
  State<CustomAddonSection> createState() => _CustomAddonSectionState();
}

class _CustomAddonSectionState extends State<CustomAddonSection> {
  final GlobalKey<ShakeWidgetState> _shakeKey =
      GlobalKey<ShakeWidgetState>();

  bool get _isSingle =>
      widget.group.selectionType.toLowerCase() == 'single';

  bool get _shouldShowError => widget.showError && widget.group.isRequired;

  @override
  void didUpdateWidget(covariant CustomAddonSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    final bool wasShowingError =
        oldWidget.showError && oldWidget.group.isRequired;
    final bool seedChanged = widget.shakeSeed != oldWidget.shakeSeed;

    if (_shouldShowError && (!wasShowingError || seedChanged)) {
      HapticFeedback.heavyImpact();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _shakeKey.currentState?.shake();
      });
    }
  }

  void _handleTap(AddonItem item) {
    if (!item.isAvailable) return;

    final next = Set<int>.from(widget.selectedItemIds);
    if (_isSingle) {
      if (next.contains(item.id)) {
        if (!widget.group.isRequired) next.remove(item.id);
      } else {
        next
          ..clear()
          ..add(item.id);
      }
    } else {
      // Multiple selection: toggle.
      if (next.contains(item.id)) {
        next.remove(item.id);
      } else {
        next.add(item.id);
      }
    }
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final group = widget.group;

    if (group.items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.lg, DsSpace.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Padding(
            padding: const EdgeInsets.only(bottom: DsSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Semantics(
                        header: true,
                        child: Text(
                          group.title.isEmpty
                              ? (l10n?.addonsTitle ?? 'Add-ons')
                              : group.title,
                          style: DsText.cardTitle(ds),
                        ),
                      ),
                    ),
                    if (group.isRequired) ...[
                      const SizedBox(width: DsSpace.sm),
                      _buildRequiredBadge(context),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(_buildHint(), style: DsText.caption(ds)),
                // Shaking error message between the title and the items.
                ShakeWidget(
                  key: _shakeKey,
                  shakeOffset: 10.0,
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    alignment: AlignmentDirectional.topStart,
                    child: _shouldShowError
                        ? Padding(
                            padding: const EdgeInsets.only(top: DsSpace.xs),
                            child: Text(
                              AppLocalizations.of(context)!
                                  .addonGroupRequiredError,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: ds.error,
                              ),
                            ),
                          )
                        : const SizedBox(width: double.infinity, height: 0),
                  ),
                ),
              ],
            ),
          ),

          // Items card
          Container(
            decoration: BoxDecoration(
              color: ds.surface,
              borderRadius: DsRadius.cardAll,
              border: Border.all(
                color: _shouldShowError ? ds.error : ds.divider,
                width: _shouldShowError ? 1.5 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < group.items.length; i++) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: ds.divider, indent: DsSpace.lg, endIndent: DsSpace.lg),
                  _buildAddonRow(context, group.items[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _buildHint() {
    final l10n = AppLocalizations.of(context);
    if (_isSingle) {
      return widget.group.isRequired
          ? (l10n?.addonHintSelectOneRequired ?? 'Select 1 (required)')
          : (l10n?.addonHintSelectOne ?? 'Select any 1');
    }
    return widget.group.isRequired
        ? (l10n?.addonHintSelectAtLeastOneRequired ??
            'Select at least 1 (required)')
        : (l10n?.addonHintSelectAny ?? 'Select any');
  }

  Widget _buildRequiredBadge(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: ds.errorSoft,
        borderRadius: DsRadius.pillAll,
      ),
      child: Text(
        l10n?.addonRequiredBadge ?? 'Required',
        style: DsText.pill(ds.error),
      ),
    );
  }

  Widget _buildAddonRow(BuildContext context, AddonItem item) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final bool isSelected = widget.selectedItemIds.contains(item.id);
    final bool isDisabled = !item.isAvailable;
    final String price = item.price > 0
        ? '+ ${AppHelpers.currency}${formatPrice(item.price, locale: AppHelpers.defaultLocalCurrency)}'
        : '';

    final titleStyle = TextStyle(
      fontSize: 14.5,
      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
      color: isDisabled ? ds.textMuted : ds.textStrong,
      decoration: isDisabled ? TextDecoration.lineThrough : TextDecoration.none,
      decorationColor: ds.textMuted,
    );

    return Semantics(
      container: true,
      button: true,
      enabled: !isDisabled,
      selected: isSelected,
      label: [
        item.title,
        if (price.isNotEmpty) price,
        if (isDisabled) (l10n?.addonUnavailable ?? 'Unavailable'),
      ].join(', '),
      excludeSemantics: true,
      onTap: isDisabled ? null : () => _handleTap(item),
      child: InkWell(
        onTap: isDisabled ? null : () => _handleTap(item),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                productIndicator(item.indicator),
                if (item.indicator.isNotEmpty) const SizedBox(width: DsSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(item.title, style: titleStyle),
                      if (isDisabled)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            l10n?.addonUnavailable ?? 'Unavailable',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: ds.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: DsSpace.sm),
                if (price.isNotEmpty)
                  Text(
                    price,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDisabled ? ds.textMuted : ds.textStrong,
                    ),
                  ),
                const SizedBox(width: DsSpace.sm),
                ExcludeSemantics(child: _buildSelectorControl(context, item, isSelected, isDisabled)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorControl(
    BuildContext context,
    AddonItem item,
    bool isSelected,
    bool isDisabled,
  ) {
    final ds = context.ds;

    if (_isSingle) {
      // Radio for single-selection groups
      return Radio<int>(
        value: item.id,
        groupValue: widget.selectedItemIds.isEmpty
            ? null
            : widget.selectedItemIds.first,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        activeColor: ds.brand,
        onChanged: isDisabled ? null : (_) => _handleTap(item),
      );
    }

    // Checkbox for multiple-selection groups
    return Checkbox(
      value: isSelected,
      activeColor: ds.brand,
      checkColor: ds.onBrand,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      side: BorderSide(color: ds.textMuted, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      onChanged: isDisabled ? null : (_) => _handleTap(item),
    );
  }
}
