import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../../l10n/app_localizations.dart';

class CreateWishlistDialog extends StatefulWidget {
  final Function(String) onConfirm;
  final String? initialValue;

  const CreateWishlistDialog({
    super.key,
    required this.onConfirm,
    this.initialValue,
  });

  @override
  State<CreateWishlistDialog> createState() => _CreateWishlistDialogState();

  /// Simple static method to show the dialog
  static Future<String?> show(BuildContext context, {String? initialValue}) async {
    return await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        String? result;
        return CreateWishlistDialog(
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

class _CreateWishlistDialogState extends State<CreateWishlistDialog> {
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
    final l10n = AppLocalizations.of(context);
    return DsDialog(
      title: l10n?.createNewWishlistTitle ?? 'Create New Wishlist',
      centered: false,
      content: Form(
        key: _formKey,
        child: DsTextField(
          controller: _textController,
          hint: l10n?.enterWishlistName ?? 'Enter wishlist name',
          autofocus: true,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return l10n?.pleaseEnterAWishlistName ?? 'Please enter a wishlist name';
            }
            if (value.trim().length < 2) {
              return l10n?.nameMustBeAtLeast2Characters ?? 'Name must be at least 2 characters';
            }
            return null;
          },
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _handleConfirm(),
        ),
      ),
      actions: [
        DsButton(
          label: l10n?.cancel ?? 'Cancel',
          variant: DsButtonVariant.outline,
          onPressed: () => Navigator.of(context).pop(null),
        ),
        DsButton(
          label: l10n?.create ?? 'Create',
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
