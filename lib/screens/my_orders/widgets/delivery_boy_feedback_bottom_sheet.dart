import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/screens/my_orders/bloc/delivery_boy_feedback/delivery_boy_feedback_bloc.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/widgets/feedback_sheet_parts.dart';
import 'package:aasyou/widgets/ds/ds.dart';

class DeliveryBoyFeedbackSheet extends StatefulWidget {
  final String orderSlug;
  final int orderId;
  final int deliveryBoyId;
  final int? feedbackId;
  final String? initialTitle;
  final String? initialDescription;
  final int? initialRating;

  const DeliveryBoyFeedbackSheet({
    super.key,
    required this.orderSlug,
    required this.orderId,
    required this.deliveryBoyId,
    this.feedbackId,
    this.initialTitle,
    this.initialDescription,
    this.initialRating,
  });

  @override
  State<DeliveryBoyFeedbackSheet> createState() => _DeliveryBoyFeedbackSheetState();
}

class _DeliveryBoyFeedbackSheetState extends State<DeliveryBoyFeedbackSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  double _rating = 0.0;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initialTitle ?? '');
    _descCtrl = TextEditingController(text: widget.initialDescription ?? '');
    _rating = (widget.initialRating ?? 0).toDouble();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _showError(String msg) {
    ToastManager.show(
      context: context,
      message: msg,
      type: ToastType.error,
    );
  }

  void _handleBlocListener(BuildContext ctx, DeliveryBoyFeedbackState state) {
    if (state is DeliveryBoyFeedbackLoaded) {
      ToastManager.show(
        context: ctx,
        message: widget.feedbackId == null ? AppLocalizations.of(context)!.feedbackSubmittedSuccessfully : AppLocalizations.of(context)!.feedbackUpdatedSuccessfully,
        type: ToastType.success,
      );
      Navigator.pop(ctx, true);
    } else if (state is DeliveryBoyFeedbackFailure) {
      ToastManager.show(
        context: ctx,
        message: state.error,
        type: ToastType.error,
      );
    }
  }

  void _submit() {
    if (_rating == 0) return _showError(AppLocalizations.of(context)!.pleaseGiveARating);
    if (_titleCtrl.text.trim().isEmpty) return _showError(AppLocalizations.of(context)!.pleaseEnterATitle);

    final isEdit = widget.feedbackId != null;

    if (isEdit) {
      context.read<DeliveryBoyFeedbackBloc>().add(
        UpdateDeliveryBoyFeedback(
          feedbackId: widget.feedbackId!,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          rating: _rating.toInt(),
        ),
      );
    } else {
      context.read<DeliveryBoyFeedbackBloc>().add(
        AddDeliveryBoyFeedback(
          deliveryBoyId: widget.deliveryBoyId,
          orderId: widget.orderId,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          rating: _rating.toInt(),
        ),
      );
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<DeliveryBoyFeedbackBloc>();
    final ok = await showDsConfirmDialog(
      context,
      title: l10n.deleteFeedback,
      message: l10n.areYouSureDeleteFeedback,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (ok == true) {
      bloc.add(DeleteDeliveryBoyFeedback(feedbackId: widget.feedbackId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.feedbackId != null;
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<DeliveryBoyFeedbackBloc, DeliveryBoyFeedbackState>(
      listener: _handleBlocListener,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: FeedbackSheetBody(
          icon: Icons.delivery_dining_rounded,
          title: isEdit ? l10n.editYourFeedback : l10n.rateDeliveryHero,
          subtitle: isEdit ? l10n.updateFeedback : l10n.howWasTheDelivery,
          rating: _rating,
          onRatingChanged: (r) => setState(() => _rating = r),
          titleController: _titleCtrl,
          descController: _descCtrl,
          titleHint: l10n.egSuperFastDelivery,
          isEdit: isEdit,
          isLoading: context.watch<DeliveryBoyFeedbackBloc>().state is DeliveryBoyFeedbackLoading,
          onSubmit: _submit,
          onDelete: isEdit ? _delete : null,
        ),
      ),
    );
  }
}
