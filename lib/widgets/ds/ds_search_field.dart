import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/config/theme.dart';
import 'package:flutter/material.dart';

/// Pill search field (48dp, search icon, soft outline, 2dp brand focus outline).
///
/// Two uses:
/// * a real field: `DsSearchField(controller: c, onChanged: search)`;
/// * a button that opens a search page (top bar): `DsSearchField(onTap: openSearch)` - with only [onTap]
///   it is read-only and announced as a button.
class DsSearchField extends StatelessWidget {
  const DsSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.readOnly,
    this.autofocus = false,
    this.trailing,
    this.fillColor,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Placeholder; defaults to the localised "Search".
  final String? hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;

  /// Defaults to true when only [onTap] is given (the field acts as a button).
  final bool? readOnly;
  final bool autofocus;

  /// E.g. a scan or clear button inside the pill (give it its own tooltip).
  final Widget? trailing;

  /// Defaults to [DsPalette.surface]; use [DsPalette.bg] when the field sits on a white card.
  final Color? fillColor;

  bool get _actsAsButton => readOnly ?? (onTap != null && onChanged == null && controller == null);

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final hintText = hint ?? context.l10n.search;
    OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
      borderRadius: DsRadius.pillAll,
      borderSide: BorderSide(color: color, width: width),
    );
    final focus = AppTheme.focusedFieldBorderOf(context).borderSide.color;
    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      readOnly: _actsAsButton,
      onTap: onTap,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: TextStyle(fontSize: 15, color: ds.textStrong),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(fontSize: 15, color: ds.textMuted),
        prefixIcon: Icon(Icons.search, color: ds.textMuted),
        suffixIcon: trailing,
        filled: true,
        fillColor: fillColor ?? ds.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: 14),
        constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
        border: outline(ds.fieldBorder, 1),
        enabledBorder: outline(ds.fieldBorder, 1),
        focusedBorder: outline(focus, 2),
      ),
    );
    if (!_actsAsButton) return field;
    return Semantics(button: true, label: hintText, onTap: onTap, excludeSemantics: true, child: field);
  }
}
