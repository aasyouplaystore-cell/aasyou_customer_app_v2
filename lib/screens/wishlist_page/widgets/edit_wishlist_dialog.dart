import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/l10n/app_localizations.dart';


class EditWishlistDialog extends StatefulWidget {
  final Function(String) onConfirm;
  final String? initialValue;

  const EditWishlistDialog({
    super.key,
    required this.onConfirm,
    this.initialValue,
  });

  @override
  State<EditWishlistDialog> createState() => _EditWishlistDialogState();

  /// Simple static method to show the dialog
  static Future<String?> show(BuildContext context, {String? initialValue}) async {
    return await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        String? result;
        return EditWishlistDialog(
          initialValue: initialValue,
          onConfirm: (value) {
            result = value;
            Navigator.of(context).pop(result);
          },
        );
      },
    );
  }
}

class _EditWishlistDialogState extends State<EditWishlistDialog> {
  late TextEditingController _textController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialValue ?? '');
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DsDialog(
      title: l10n.editWishlist,
      message: l10n.cmnUpdateWishlistName,
      icon: Icons.edit_outlined,
      content: Form(
        key: _formKey,
        child: DsTextField(
          controller: _textController,
          hint: l10n.enterWishlistName,
          autofocus: true,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return l10n.pleaseEnterAWishlistName;
            }
            if (value.trim().length < 2) {
              return l10n.nameMustBeAtLeast2Characters;
            }
            return null;
          },
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _handleConfirm(),
        ),
      ),
      actions: [
        DsButton(
          label: l10n.cancel,
          variant: DsButtonVariant.outline,
          onPressed: () => Navigator.of(context).pop(null),
        ),
        DsButton(
          label: l10n.update,
          onPressed: _handleConfirm,
        ),
      ],
    );
  }

  void _handleConfirm() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onConfirm(_textController.text.trim());
    }
  }
}