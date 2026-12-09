import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import '../../../config/helper.dart';
import '../../../utils/widgets/dashed_container.dart';
import '../../../utils/widgets/dialog_box_animation.dart';
import '../bloc/return_order_item/return_order_item_bloc.dart';
import '../model/order_detail_model.dart';

const Set<String> _inTransitOrderStatuses = {
  'ready_for_pickup',
  'assigned',
  'out_for_delivery',
};

bool _isOrderInTransit(String? status) =>
    status != null && _inTransitOrderStatuses.contains(status);

/// Item statuses in order; an item can be cancelled while its status is at or before its product's
/// `cancelable_till` (the server checks the same ladder, OrderItem::getStatusHierarchy).
const List<String> _orderItemStatusFlow = [
  'pending',
  'awaiting_store_response',
  'accepted',
  'preparing',
  // 'ready_for_pickup',
];

/// True when [item]'s cancel window has closed: no `cancelable_till`, an unknown status, or a status past
/// it.
bool isOrderItemCancelDeadlineCrossed(OrderItems item) {
  final cancelableTill = item.product?.cancelableTill;
  if (cancelableTill == null || cancelableTill.isEmpty) return true;

  final currentStatus = item.status;
  if (currentStatus == null || currentStatus.isEmpty) return true;

  final cancelableIdx = _orderItemStatusFlow.indexOf(cancelableTill);
  final currentIdx = _orderItemStatusFlow.indexOf(currentStatus);
  if (cancelableIdx < 0 || currentIdx < 0) return true;

  return currentIdx > cancelableIdx;
}

/// Whether the customer can cancel [item] of an order that is not delivered yet: the rule of the dialog's
/// "Cancel item" button (POST user/orders/items/{id}/cancel). The product must be cancellable
/// (`is_cancelable`, snapshotted on the order item) and the item still inside its cancel window.
bool canCustomerCancelOrderItem(OrderItems item) =>
    !_isOrderInTransit(item.status) &&
    item.product?.isCancelable != false &&
    !isOrderItemCancelDeadlineCrossed(item) &&
    item.status != 'cancelled';

/// Opens the cancel / return list of [order]: what the order page's "Cancel order" row and "Return" button
/// open. Each item there has its own "Cancel item" (confirm, then POST user/orders/items/{id}/cancel) or
/// "Return" action, or says why it has none.
Future<void> openOrderItemsActionDialog(BuildContext context, OrderDetailData order, {String? fallbackSlug}) {
  return openSlideUpDialog(
    context,
    ReturnItemsDialog(
      items: order.items,
      orderSlug: order.slug ?? fallbackSlug ?? '',
      isDelivered: order.status == 'delivered',
      orderStatus: order.status,
    ),
  );
}

/// Tablet size of [ReturnItemsDialog]: at most [DsSheetDialog.centerMaxWidth] wide and
/// [DsSheetDialog.heightFactor] of the screen, but never taller than 720dp (a portrait tablet would
/// otherwise get a 1000dp+ box for a short item list). Phones keep the full-screen dialog.
BoxConstraints returnDialogTabletConstraints(Size screen) => BoxConstraints(
      minWidth: 280,
      maxWidth: DsSheetDialog.centerMaxWidth,
      maxHeight: math.min(screen.height * DsSheetDialog.heightFactor, 720),
    );

class ReturnItemsDialog extends StatefulWidget {
  final List<OrderItems> items;
  final String orderSlug;
  final bool isDelivered;

  final String? orderStatus;

  const ReturnItemsDialog({
    super.key,
    required this.items,
    required this.orderSlug,
    required this.isDelivered,
    this.orderStatus,
  });

  @override
  State<ReturnItemsDialog> createState() => _ReturnItemsDialogState();
}

class _ReturnItemsDialogState extends State<ReturnItemsDialog> {
  OrderItems? _selectedItem;

  @override
  Widget build(BuildContext context) {

    return Dialog(
      backgroundColor: context.ds.surface,
      shape: const RoundedRectangleBorder(borderRadius: DsRadius.dialogAll),
      insetPadding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: 50),
      // Tablets: a centred dialog the size of the other tablet sheets (max 560 wide), not the whole screen.
      constraints: context.isTablet ? returnDialogTabletConstraints(MediaQuery.sizeOf(context)) : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _header(context),
          Expanded(
            child: _selectedItem == null
                ? _buildListView()
                : returnForm(),
          ),

          if(_selectedItem != null)
            _footerActions()
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Opened from "Cancel order" (not delivered yet) the list is titled so; after delivery it is the
    // return list.
    final title = _selectedItem != null
        ? l10n.cancelReturnRequest
        : (widget.isDelivered ? l10n.myOrders : l10n.actionCancelOrder);
    final ds = context.ds;
    return Container(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.xs, DsSpace.md),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: ds.divider)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
            child: Icon(TablerIcons.package_export, size: 22, color: ds.brandText),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: DsText.sectionTitle(ds)),
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: Icon(Icons.close_rounded, color: ds.textStrong),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  Widget _buildListView() {
    final items = widget.items;
    if(items.isEmpty) {
      return const Center(

      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(DsSpace.md),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return _ProductReturnCard(
          item: item,
          onReturn: () => setState(() => _selectedItem = item),
          onCancelItem: () => _confirmCancelItem(item),
          onCancelReturnRequest: () => _confirmCancelReturnRequest(item),
          isDelivered: widget.isDelivered,
          orderStatus: item.status,
        );
      },
    );
  }

  // -------------------------------------------------------------------------
  final TextEditingController _reasonCtrl = TextEditingController();
  final List<XFile> _images = [];
  bool _submitting = false;

  Future<void> _pickImages() async {
    const int maxImages = 5;
    final remaining = maxImages - _images.length;

    if (remaining <= 0) {
      ToastManager.show(
        context: context,
        message: AppLocalizations.of(context)!.youCanUploadUpToImagesOnly(maxImages),
        type: ToastType.warning,
      );
      return;
    }

    final ImagePicker picker = ImagePicker();
    final List<XFile> selected = await picker.pickMultiImage(imageQuality: 85);

    if (selected.isNotEmpty) {
      final toAdd = selected.take(remaining).toList();
      setState(() {
        _images.addAll(toAdd);
      });

      if (selected.length > remaining) {
        if(mounted){
          ToastManager.show(
            context: context,
            message: AppLocalizations.of(context)!.onlyMoreImagesAddedMaxLimit(remaining, maxImages),
            type: ToastType.info,
          );
        }
      }
    }
  }

  void _removeImage(int index) {
    setState(() => _images.removeAt(index));
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _submitting = true);
    try {
      context.read<ReturnOrderItemBloc>().add(ReturnOrderItemRequest(
          orderItemId: _selectedItem!.id!,
          reason: _reasonCtrl.text,
        images: _images
      ));
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _confirmCancelItem(OrderItems item) async {
    final l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDsConfirmDialog(
      context,
      title: l10n.cancelItem,
      message: l10n.areYouSureYouWantToCancelThisItem,
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      destructive: true,
    );
    if (confirmed == true) {
      if(mounted) {
        context.read<ReturnOrderItemBloc>().add(CancelOrderItem(orderItemId: item.id!));
        Navigator.pop(context);
      }

    }
  }

  Future<void> _confirmCancelReturnRequest(OrderItems item) async {
    final l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDsConfirmDialog(
      context,
      title: l10n.cancelReturnRequest,
      message: l10n.areYouSureYouWantToCancelThisReturnRequest,
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      destructive: true,
    );
    if (confirmed == true) {
      if(mounted){
        context.read<ReturnOrderItemBloc>().add(CancelReturnRequest(orderItemId: item.id!));
        Navigator.pop(context);
      }

    }
  }

  Widget returnForm () {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DsSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _productHeader(_selectedItem!),
          const SizedBox(height: DsSpace.md),
          _reasonField(),
          const SizedBox(height: DsSpace.lg),
          _imagesSection(),
        ],
      ),
    );
  }

  Widget _productHeader(OrderItems item) {
    final String? imageUrl = item.product?.image;
    final String title = item.title ?? AppLocalizations.of(context)!.product;
    final String qty = item.quantity.toString();
    final String price = item.subtotal.toString();
    final ds = context.ds;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DsNetImage(
          path: imageUrl,
          fallbackText: title,
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(6),
          memCacheWidth: 220,
        ),
        const SizedBox(width: DsSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: DsText.cardTitle(ds)),
              const SizedBox(height: DsSpace.xs),
              Text('${AppLocalizations.of(context)!.quantity}: $qty', style: DsText.subtitle(ds)),
              Text('${AppLocalizations.of(context)!.price}: ₹$price', style: DsText.subtitle(ds)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reasonField() {
    final l10n = AppLocalizations.of(context)!;
    return DsTextField(
      controller: _reasonCtrl,
      label: l10n.reasonForReturn,
      hint: l10n.describeTheIssue,
      maxLines: 4,
    );
  }

  Widget _imagesSection() {
    const int maxImages = 5;
    const String allowedExtensions = 'JPG, JPEG, PNG';
    const String maxSizePerImage = '5 MB';

    final int selectedCount = _images.length;
    final bool canAddMore = selectedCount < maxImages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title + Counter
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.uploadImages,
              style: DsText.label(context.ds),
            ),
            Text(
              '$selectedCount / $maxImages',
              style: TextStyle(
                fontSize: 12,
                color: selectedCount == maxImages ? context.ds.error : context.ds.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),

        // Dashed Container
        DashedContainer(
          radius: 10.r,
          strokeWidth: 1.5,
          dashWidth: 6,
          dashGap: 4,
          color: context.ds.brandText.withValues(alpha: 0.6),
          padding: EdgeInsets.all(12.w),
          child: _images.isEmpty
              ? _buildEmptyState()
              : _buildImageGridWithAddButton(canAddMore),
        ),

        // File restrictions note (always visible)
        Padding(
          padding: EdgeInsets.only(top: 6.h, left: 2.w),
          child: Text(
            AppLocalizations.of(context)!.ordImageRulesNote(
                maxImages, allowedExtensions, maxSizePerImage),
            style: DsText.caption(context.ds),
          ),
        ),
      ],
    );
  }

// Empty State
  Widget _buildEmptyState() {
    return InkWell(
      onTap: _pickImages,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 22.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_photo_alternate_outlined, color: context.ds.brandText, size: 32),
            const SizedBox(height: DsSpace.sm),
            Text(
              AppLocalizations.of(context)!.tapToUploadPhotos,
              style: TextStyle(fontSize: 14, color: context.ds.brandText, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: DsSpace.xs),
            Text(
              AppLocalizations.of(context)!.helpUsUnderstandYourExperience,
              style: DsText.caption(context.ds),
            ),
          ],
        ),
      ),
    );
  }

// Grid with Images + Add Button
  Widget _buildImageGridWithAddButton(bool canAddMore) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children: [
            // Selected Images
            for (int i = 0; i < _images.length; i++)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: Image.file(
                      File(_images[i].path),
                      width: 76.w,
                      height: 76.w,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: InkWell(
                      onTap: () => _removeImage(i),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(8.r),
                            bottomLeft: Radius.circular(8.r),
                          ),
                        ),
                        padding: EdgeInsets.all(4.w),
                        child: const Icon(Icons.close, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),

            // Add More Button (only if limit not reached)
            if (canAddMore)
              SizedBox(
                width: 76.w,
                height: 76.w,
                child: OutlinedButton(
                  onPressed: _pickImages,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    side: BorderSide(color: context.ds.brandText.withValues(alpha: 0.6), width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  child: Icon(Icons.add, size: 28, color: context.ds.brandText),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _footerActions() {
    final ds = context.ds;
    return Container(
      padding: const EdgeInsets.all(DsSpace.lg),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: ds.divider))),
      child: Row(
        children: [
          Expanded(
            child: DsButton(
              label: AppLocalizations.of(context)!.cancel,
              variant: DsButtonVariant.outline,
              onPressed: _submitting
                  ? null
                  : () {
                      setState(() {
                        _selectedItem = null;
                        _reasonCtrl.clear();
                        _images.clear();
                      });
                    },
            ),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: DsButton(
              label: AppLocalizations.of(context)!.submitReturn,
              loading: _submitting,
              onPressed: _submitting ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _ProductReturnCard extends StatelessWidget {
  final OrderItems item;
  final VoidCallback onReturn;
  final VoidCallback onCancelItem;
  final VoidCallback onCancelReturnRequest;
  final bool isDelivered;
  final String? orderStatus;

  const _ProductReturnCard({
    required this.item,
    required this.onReturn,
    required this.onCancelItem,
    required this.onCancelReturnRequest,
    required this.isDelivered,
    required this.orderStatus,
  });

  @override
  Widget build(BuildContext context) {
    // Get status message and color
    final status = getItemStatus(item);
    final isCancelable = item.product?.isCancelable;
    final isReturnable = item.returnEligible;
    final returnEligibilityMessage = _getReturnEligibilityMessage(context);
    final bool cancelDeadlineCrossed =
        !isDelivered && _isCancelDeadlineCrossed();
    final bool orderCancelWindowClosed =
        !isDelivered && _isOrderInTransit(orderStatus);

    return Container(
      margin: const EdgeInsets.only(bottom: DsSpace.md),
      padding: const EdgeInsets.all(DsSpace.md),
      decoration: BoxDecoration(
        borderRadius: DsRadius.cardAll,
        border: Border.all(color: context.ds.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _image(context),
              SizedBox(width: 12.w),
              Expanded(child: _details(context)),
              SizedBox(width: 12.w),
              _actionButton(context),
            ],
          ),

          SizedBox(height: 12.h),

          // 1. Non-cancellable / Non-returnable warnings
          if (orderCancelWindowClosed)
            _warningText(
                AppLocalizations.of(context)!.cancellationPeriodPassed, context)
          else if (item.status != 'delivered' && item.status != 'refunded' && isCancelable == false)
            _warningText(AppLocalizations.of(context)!.thisProductIsNotCancelable, context)
          else if (cancelDeadlineCrossed)
            _warningText(
                AppLocalizations.of(context)!.productCanNoLongerBeCancelled,
                context)
          else if (isDelivered && item.status != 'refunded' && returnEligibilityMessage != null)
            _warningText(returnEligibilityMessage, context)
          else if (isDelivered && isReturnable == false)
            _warningText(AppLocalizations.of(context)!.thisProductIsNotReturnable, context),

          // 2. Dynamic status message (cancelled, return in progress, refunded, etc.)
          if (status.message != null) ...[
            if (isCancelable == false || isReturnable == false)
              SizedBox(height: 8.h),
            _statusMessage(status, context),
          ],

          // 3. Cancel Return Request button (only when applicable)
          if (_canCancelReturnRequest())
            Padding(
              padding: EdgeInsets.only(top: 12.h),
              child: DsButton(
                label: AppLocalizations.of(context)!.cancelReturnRequest,
                variant: DsButtonVariant.outline,
                destructive: true,
                onPressed: onCancelReturnRequest,
              ),
            ),
        ],
      ),
    );
  }

  Widget _actionButton(BuildContext context) {
    final isReturnable = item.returnEligible;

    if (isDelivered &&
        _isReturnEligible() &&
        !_isReturnDeadlineCrossed() &&
        isReturnable != false &&
        (item.returns.isEmpty)) {
      return DsButton(
        label: AppLocalizations.of(context)!.returnButton,
        expand: false,
        height: 40,
        onPressed: onReturn,
      );
    }

    if (!isDelivered && canCustomerCancelOrderItem(item)) {
      return DsButton(
        label: AppLocalizations.of(context)!.cancelItem,
        expand: false,
        height: 40,
        variant: DsButtonVariant.outline,
        destructive: true,
        onPressed: onCancelItem,
      );
    }

    return const SizedBox.shrink();
  }

  bool _canCancelReturnRequest() {
    if (item.returns.isEmpty) return false;
    final r = item.returns.first;
    return r.returnStatus == 'requested' ||
        (r.returnStatus != 'seller_approved' && r.returnStatus != 'cancelled' &&
            (r.pickupStatus == null || r.pickupStatus == 'pending'));
  }

  bool _isReturnEligible() => item.returnEligible == true;

  DateTime? _getParsedReturnDeadline() {
    final rawDeadline = item.returnDeadline;
    if (rawDeadline == null || rawDeadline.isEmpty) return null;
    return DateTime.tryParse(rawDeadline);
  }

  bool _isReturnDeadlineCrossed() {
    final deadline = _getParsedReturnDeadline();
    if (deadline == null) return false;
    return DateTime.now().isAfter(deadline);
  }

  bool _isCancelDeadlineCrossed() => isOrderItemCancelDeadlineCrossed(item);

  String? _getReturnEligibilityMessage(BuildContext context) {
    if (!_isReturnEligible()) {
      return AppLocalizations.of(context)!.thisProductIsNotReturnable;
    }

    if (_isReturnDeadlineCrossed()) {
      final rawDeadline = item.returnDeadline;
      if (rawDeadline == null || rawDeadline.isEmpty) {
        return AppLocalizations.of(context)!.ordReturnDeadlinePassed;
      }
      final formattedDeadline = formatIsoDateToCustomFormat(rawDeadline);
      return AppLocalizations.of(context)!
          .ordReturnDeadlineCrossed(formattedDeadline);
    }

    return null;
  }

  Widget _warningText(String text, BuildContext context) {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsets.only(bottom: DsSpace.sm),
      child: Container(
        padding: const EdgeInsets.all(DsSpace.md),
        decoration: BoxDecoration(color: ds.errorSoft, borderRadius: DsRadius.tileAll),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 18, color: ds.error),
            const SizedBox(width: DsSpace.sm),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: ds.error,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusMessage(ItemStatus status, BuildContext context) {
    final ds = context.ds;
    return Container(
      padding: const EdgeInsets.all(DsSpace.md),
      decoration: BoxDecoration(color: ds.surfaceMuted, borderRadius: DsRadius.tileAll),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(status.icon, size: 18, color: status.color),
          const SizedBox(width: DsSpace.sm),
          Expanded(
            child: Text(
              status.message!,
              style: TextStyle(
                color: ds.text,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _image(BuildContext context) {
    return DsNetImage(
      path: item.product?.image,
      fallbackText: item.title ?? '?',
      width: 60,
      height: 60,
      padding: const EdgeInsets.all(4),
      memCacheWidth: 180,
    );
  }

  Widget _details(BuildContext context) {
    final ds = context.ds;
    final title = item.title ?? AppLocalizations.of(context)!.product;
    final qty = item.quantity ?? 1;
    final price = item.subtotal ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: DsText.label(ds)),
        const SizedBox(height: DsSpace.xs),
        Text('${AppLocalizations.of(context)!.qty}: $qty', style: DsText.caption(ds)),
        Text('${AppHelpers.currency}$price', style: DsText.caption(ds)),
      ],
    );
  }
}
