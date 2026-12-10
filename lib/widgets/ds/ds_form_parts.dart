// Form building blocks of the redesign, promoted from the add-product steps (`Rd*` parts in
// products_page/add_products/widgets/rd_form_parts.dart). They only draw; the page keeps its state.
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_sheet.dart';
import 'package:aasyou/widgets/ds/ds_card.dart';
import 'package:flutter/material.dart';

/// Field label above an input: 14 w500, with a red " *" when required. Hidden from screen readers (the
/// field carries the name itself, with "Required" in words).
///
/// ```dart
/// DsFieldLabel(l10n.storeName, isRequired: true)
/// ```
class DsFieldLabel extends StatelessWidget {
  const DsFieldLabel(this.label, {super.key, this.isRequired = false});

  final String label;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return ExcludeSemantics(
      child: Text.rich(
        TextSpan(
          text: label,
          style: DsText.label(ds),
          children: [
            if (isRequired)
              TextSpan(
                text: ' *',
                style: TextStyle(color: ds.error, fontWeight: FontWeight.w600),
              ),
          ],
        ),
      ),
    );
  }
}

/// Muted helper line under a field (12, AA on white and on the page grey); pass [color] for an error or
/// success hint (`ds.error`).
class DsHelperText extends StatelessWidget {
  const DsHelperText(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsets.only(top: DsSpace.xs + 2),
      child: Text(text, style: DsText.caption(ds).copyWith(color: color ?? ds.textMuted, height: 1.35)),
    );
  }
}

/// A field-looking tappable box (radius 14, soft outline, chevron) for pickers that open a sheet or a
/// date picker. Shows [value] or the muted [hint]; reads as a button "label, value".
///
/// ```dart
/// DsSelectField(semanticLabel: l10n.taxGroup, value: taxGroup?.name, hint: l10n.dsSelectOption, onTap: pick)
/// ```
class DsSelectField extends StatelessWidget {
  const DsSelectField({
    super.key,
    required this.onTap,
    this.value,
    this.hint,
    this.semanticLabel,
    this.leading,
    this.trailingIcon = Icons.keyboard_arrow_down_rounded,
    this.enabled = true,
    this.errorText,
  });

  final VoidCallback onTap;
  final String? value;
  final String? hint;

  /// What a screen reader calls the field (e.g. its label); the value is read after it.
  final String? semanticLabel;
  final Widget? leading;
  final IconData trailingIcon;
  final bool enabled;

  /// Shown under the box in the error colour; the outline turns red.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final hasValue = value != null && value!.isNotEmpty;
    final hasError = errorText != null && errorText!.isNotEmpty;
    final box = Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      value: hasValue ? value : hint,
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: Material(
        color: enabled ? ds.surface : ds.bg,
        shape: RoundedRectangleBorder(
          borderRadius: DsRadius.inputAll,
          side: BorderSide(color: hasError ? ds.error : (enabled ? ds.fieldBorder : ds.divider)),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: DsRadius.inputAll,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.sm, DsSpace.md, DsSpace.sm),
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: DsSpace.md)],
                  Expanded(
                    child: Text(
                      hasValue ? value! : (hint ?? ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: hasValue
                          ? DsText.input(ds).copyWith(fontWeight: FontWeight.w500)
                          : DsText.hint(ds),
                    ),
                  ),
                  Icon(trailingIcon, color: ds.textMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!hasError) return box;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [box, DsHelperText(errorText!, color: ds.error)],
    );
  }
}

/// [DsSelectField] that opens the shared selection sheet (like `CustomDropdown`), for short option lists.
///
/// ```dart
/// DsDropdownField<String>(
///   label: l10n.unit,
///   value: unit,
///   items: [('Days', 'day'), ('Months', 'month')],
///   onChanged: (v) => setState(() => unit = v),
/// )
/// ```
class DsDropdownField<T> extends StatelessWidget {
  const DsDropdownField({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.label,
    this.hint,
    this.enabled = true,
  });

  /// (label, value) pairs.
  final List<(String, T)> items;
  final ValueChanged<T?> onChanged;
  final T? value;

  /// Sheet title and screen-reader name.
  final String? label;
  final String? hint;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    String? current;
    for (final item in items) {
      if (item.$2 == value) current = item.$1;
    }
    return DsSelectField(
      value: current,
      hint: hint,
      semanticLabel: label,
      enabled: enabled,
      onTap: () async {
        // A DsSheet of DsChoiceRows (the vendor app opens its CustomSelectionSheet here).
        final picked = await showDsSheet<(T,)>(
          context,
          builder: (sheetContext) => DsSheet(
            title: label ?? hint ?? context.l10n.dsSelectOption,
            showClose: true,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final item in items)
                  DsChoiceRow(
                    title: item.$1,
                    selected: item.$2 == value,
                    onTap: () => Navigator.of(sheetContext).pop((item.$2,)),
                  ),
              ],
            ),
          ),
        );
        if (picked != null) onChanged(picked.$1);
      },
    );
  }
}

/// Group of [DsSwitchRow]s in one outlined, rounded box with inset dividers (Paytm settings list).
class DsSwitchGroup extends StatelessWidget {
  const DsSwitchGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: DsRadius.inputAll,
        border: Border.all(color: ds.divider),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: DsSpace.lg, endIndent: DsSpace.lg, color: ds.divider),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// One switch row: label (and optional subtitle / icon) left, switch right; the whole 56dp row toggles
/// and reads as one switch. Use alone or inside a [DsSwitchGroup].
///
/// ```dart
/// DsSwitchRow(label: l10n.selfPickup, subtitle: l10n.selfPickupHint, value: on, onChanged: setOn)
/// ```
class DsSwitchRow extends StatelessWidget {
  const DsSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool value;

  /// Null disables the row.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.xs, DsSpace.sm, DsSpace.xs),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 22, color: ds.brandText),
                  const SizedBox(width: DsSpace.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(label, style: DsText.input(ds).copyWith(fontWeight: FontWeight.w500)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: DsText.caption(ds)),
                      ],
                    ],
                  ),
                ),
                Switch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sticky white bar at the bottom of a form page (top hairline, safe-area aware) holding its main
/// button(s). Use as `bottomNavigationBar` (or `DsPage.bottomBar`).
///
/// ```dart
/// bottomNavigationBar: DsBottomBar(child: DsButton(label: l10n.save, loading: saving, onPressed: save))
/// ```
class DsBottomBar extends StatelessWidget {
  const DsBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ds.surface,
        border: Border(top: BorderSide(color: ds.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.md),
          child: child,
        ),
      ),
    );
  }
}

/// − / + buttons (48dp each, with tooltips) for a numeric field's suffix.
///
/// ```dart
/// DsTextField(controller: qty, keyboardType: TextInputType.number,
///     suffixIcon: DsStepperButtons(onDecrement: dec, onIncrement: inc))
/// ```
class DsStepperButtons extends StatelessWidget {
  const DsStepperButtons({super.key, required this.onDecrement, required this.onIncrement});

  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    Widget button(IconData icon, String tooltip, VoidCallback? onTap) => IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(foregroundColor: ds.brandText, disabledForegroundColor: ds.textMuted),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(Icons.remove_rounded, l10n.a11yDecreaseQuantity, onDecrement),
        Container(width: 1, height: 24, color: ds.divider),
        button(Icons.add_rounded, l10n.a11yIncreaseQuantity, onIncrement),
        const SizedBox(width: DsSpace.xs),
      ],
    );
  }
}

/// Titled white card that holds a group of form fields (the building block of wizards and forms:
/// stores, parcels, campaigns, add-on forms). Children are spaced 16dp apart.
///
/// ```dart
/// DsFormCard(
///   title: l10n.basicDetails,
///   subtitle: l10n.basicDetailsHint,
///   children: [DsTextField(label: l10n.name, controller: name), DsDropdownField(...)],
/// )
/// ```
class DsFormCard extends StatelessWidget {
  const DsFormCard({
    super.key,
    required this.children,
    this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.margin,
    this.spacing = DsSpace.lg,
  });

  final List<Widget> children;
  final String? title;
  final String? subtitle;

  /// Small brand icon tile before the title.
  final IconData? icon;

  /// Right of the title (e.g. an "Edit" text button or a status pill).
  final Widget? trailing;
  final EdgeInsetsGeometry? margin;

  /// Gap between [children].
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final hasHeader = title != null || trailing != null;
    return DsCard(
      margin: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasHeader) ...[
            Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                    child: Icon(icon, size: 20, color: ds.onBrandSoft),
                  ),
                  const SizedBox(width: DsSpace.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (title != null)
                        Semantics(header: true, child: Text(title!, style: DsText.cardTitle(ds))),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: DsText.subtitle(ds)),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            if (children.isNotEmpty) SizedBox(height: spacing),
          ],
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: spacing),
            children[i],
          ],
        ],
      ),
    );
  }
}
