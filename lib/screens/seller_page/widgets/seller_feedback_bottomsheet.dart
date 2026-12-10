import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/screens/seller_page/bloc/seller_feedback/seller_feedback_bloc.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/widgets/feedback_sheet_parts.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/utils/store_name_display.dart';

class SellerFeedbackSheet extends StatefulWidget {
  final String orderSlug;
  final int orderItemId;
  final String storeName;
  final int sellerId;
  final int? feedbackId;
  final String? initialTitle;
  final String? initialDescription;
  final int? initialRating;

  const SellerFeedbackSheet({
    super.key,
    required this.orderSlug,
    required this.orderItemId,
    required this.storeName,
    required this.sellerId,
    this.feedbackId,
    this.initialTitle,
    this.initialDescription,
    this.initialRating,
  });

  @override
  State<SellerFeedbackSheet> createState() => _SellerFeedbackSheetState();
}

class _SellerFeedbackSheetState extends State<SellerFeedbackSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  double _rating = 0.0;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _descController = TextEditingController(text: widget.initialDescription ?? '');
    _rating = widget.initialRating?.toDouble() ?? 0.0;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ToastManager.show(
      context: context,
      message: message,
      type: ToastType.error,
    );
  }

  void _handleBlocListener(BuildContext context, SellerFeedbackState state) {
    if (state is SellerFeedbackLoaded) {
      final isUpdate = widget.feedbackId != null;
      ToastManager.show(
        context: context,
        message: isUpdate
            ? AppLocalizations.of(context)!.feedbackUpdatedSuccessfully
            : AppLocalizations.of(context)!.feedbackSubmittedSuccessfully,
        type: ToastType.success,
      );
      context.read<SellerFeedbackBloc>().add(ResetSellerFeedback());
      Navigator.pop(context, true);
    } else if (state is SellerFeedbackFailure) {
      ToastManager.show(
        context: context,
        message: state.error,
        type: ToastType.error,
      );
      context.read<SellerFeedbackBloc>().add(ResetSellerFeedback());
    }
  }

  void _submit() {
    // Validation for all 3 inputs
    if (_rating == 0) {
      return _showError(AppLocalizations.of(context)!.pleaseGiveARating);
    }
    if (_titleController.text.trim().isEmpty) {
      return _showError(AppLocalizations.of(context)!.pleaseEnterATitle);
    }
    if (_descController.text.trim().isEmpty) {
      return _showError(AppLocalizations.of(context)!.pleaseEnterADescription);
    }

    final isUpdate = widget.feedbackId != null;

    if (isUpdate) {
      context.read<SellerFeedbackBloc>().add(
        UpdateSellerFeedback(
          feedbackId: widget.feedbackId!,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          rating: _rating.toInt(),
        ),
      );
    } else {
      context.read<SellerFeedbackBloc>().add(
        AddSellerFeedback(
          orderItemId: widget.orderItemId,
          sellerId: widget.sellerId,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          rating: _rating.toInt(),
        ),
      );
    }
  }

  Future<void> _deleteFeedback() async {
    if (widget.feedbackId == null) return;
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<SellerFeedbackBloc>();
    final ok = await showDsConfirmDialog(
      context,
      title: l10n.deleteFeedback,
      message: l10n.areYouSureYouWantToDeleteThisFeedback,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (ok == true) {
      bloc.add(DeleteSellerFeedback(feedbackId: widget.feedbackId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.feedbackId != null;
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<SellerFeedbackBloc, SellerFeedbackState>(
      listener: _handleBlocListener,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: FeedbackSheetBody(
          icon: Icons.store_rounded,
          title: l10n.rateStoreName(widget.storeName.toStoreDisplayName()),
          subtitle: isEdit ? l10n.editYourFeedback : l10n.howWasYourExperience,
          rating: _rating,
          onRatingChanged: (r) => setState(() => _rating = r),
          titleController: _titleController,
          descController: _descController,
          titleHint: l10n.egGreatService,
          isEdit: isEdit,
          isLoading: context.watch<SellerFeedbackBloc>().state is SellerFeedbackLoading,
          onSubmit: _submit,
          onDelete: isEdit ? _deleteFeedback : null,
          descAction: TextInputAction.next,
        ),
      ),
    );
  }
}
