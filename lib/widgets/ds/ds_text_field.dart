import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_form_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The input frame of the redesign: white fill (page grey when disabled), radius 14, light resting
/// outline, 2dp brand focus outline (AA), red error outline, muted hint. For raw `TextField`s and
/// third-party fields (phone, search) that must look like [DsTextField]:
///
/// ```dart
/// TextField(controller: c, style: DsText.input(context.ds), decoration: dsInputDecoration(context, hint: 'Amount'))
/// ```
InputDecoration dsInputDecoration(
  BuildContext context, {
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
  String? prefixText,
  String? errorText,
  String? counterText,
  bool enabled = true,
  Color? fillColor,
  EdgeInsetsGeometry contentPadding = const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: 14),
}) {
  final ds = context.ds;
  OutlineInputBorder outline(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: DsRadius.inputAll,
    borderSide: BorderSide(color: color, width: width),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: DsText.hint(ds),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    prefixText: prefixText,
    prefixStyle: DsText.input(ds),
    prefixIconColor: ds.textMuted,
    suffixIconColor: ds.textMuted,
    errorText: errorText,
    errorStyle: DsText.caption(ds).copyWith(color: ds.error),
    errorMaxLines: 3,
    counterText: counterText,
    counterStyle: DsText.caption(ds),
    filled: true,
    fillColor: enabled ? (fillColor ?? ds.surface) : ds.bg,
    isDense: true,
    contentPadding: contentPadding,
    constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
    border: outline(ds.fieldBorder),
    enabledBorder: outline(ds.fieldBorder),
    focusedBorder: outline(ds.brandText, 2),
    errorBorder: outline(ds.error),
    focusedErrorBorder: outline(ds.error, 2),
    disabledBorder: outline(ds.divider),
  );
}

/// Labelled text field of the redesign: [DsFieldLabel] above, the [dsInputDecoration] frame, an optional
/// helper line below. Screen readers hear "label, Required" as the field name.
///
/// ```dart
/// DsTextField(
///   label: l10n.storeName,
///   hint: l10n.storeNameHint,
///   isRequired: true,
///   controller: name,
///   validator: (v) => v == null || v.isEmpty ? l10n.requiredField : null,
/// )
/// ```
class DsTextField extends StatelessWidget {
  const DsTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.inputFormatters,
    this.onTap,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.autofocus = false,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.fillColor,
  });

  final TextEditingController? controller;

  /// Only without [controller].
  final String? initialValue;
  final String? label;
  final String? hint;

  /// Muted line under the field (hidden while a validation error shows).
  final String? helperText;

  /// A server-side error to show without a validator.
  final String? errorText;
  final bool isRequired;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool enabled;
  final bool readOnly;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  /// Inline prefix such as "₹ " or "+91 ".
  final String? prefixText;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool autofocus;
  final AutovalidateMode? autovalidateMode;

  /// Field fill; defaults to [DsPalette.surface] (use `ds.bg` on a white card for a softer look).
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final fieldName = label ?? hint;
    final semanticsName = fieldName == null
        ? null
        : (isRequired ? '$fieldName, ${context.l10n.dsRequired}' : fieldName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          DsFieldLabel(label!, isRequired: isRequired),
          const SizedBox(height: DsSpace.sm),
        ],
        Semantics(
          label: semanticsName,
          textField: true,
          child: TextFormField(
            controller: controller,
            initialValue: controller == null ? initialValue : null,
            onChanged: onChanged,
            onFieldSubmitted: onSubmitted,
            validator: validator,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            enabled: enabled,
            readOnly: readOnly,
            maxLines: obscureText ? 1 : maxLines,
            minLines: minLines,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            onTap: onTap,
            focusNode: focusNode,
            textCapitalization: textCapitalization,
            obscureText: obscureText,
            autofocus: autofocus,
            autovalidateMode: autovalidateMode,
            style: DsText.input(ds).copyWith(color: enabled ? ds.textStrong : ds.textMuted),
            cursorColor: ds.brandText,
            decoration: dsInputDecoration(
              context,
              hint: hint,
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              prefixText: prefixText,
              errorText: errorText,
              enabled: enabled,
              fillColor: fillColor,
            ),
          ),
        ),
        if (helperText != null) DsHelperText(helperText!),
      ],
    );
  }
}
