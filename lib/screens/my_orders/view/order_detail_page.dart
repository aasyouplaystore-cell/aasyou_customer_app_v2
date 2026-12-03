import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/cart_page/widgets/bill_summary_widget.dart';
import 'package:aasyou/screens/my_orders/bloc/download_invoice/download_invoice_bloc.dart';
import 'package:aasyou/screens/my_orders/bloc/get_my_order/get_my_order_bloc.dart';
import 'package:aasyou/screens/my_orders/bloc/get_my_order/get_my_order_event.dart';
import 'package:aasyou/screens/my_orders/bloc/re_order/re_order_bloc.dart';
import 'package:aasyou/screens/my_orders/bloc/return_order_item/return_order_item_bloc.dart';
import 'package:aasyou/screens/my_orders/model/order_detail_model.dart';
import 'package:aasyou/screens/my_orders/model/order_status.dart';
import 'package:aasyou/screens/my_orders/bloc/pickup_otp/pickup_otp_bloc.dart';
import 'package:aasyou/screens/my_orders/widgets/pickup_otp_card.dart';
import 'package:aasyou/screens/my_orders/widgets/delivery_otp_card.dart';
import 'package:aasyou/screens/my_orders/widgets/order_action_bar.dart';
import 'package:aasyou/screens/my_orders/widgets/order_address_card.dart';
import 'package:aasyou/screens/my_orders/widgets/order_below_hero_section.dart';
import 'package:aasyou/screens/my_orders/widgets/order_cancel_tile.dart';
import 'package:aasyou/screens/my_orders/widgets/order_help_link.dart';
import 'package:aasyou/screens/my_orders/widgets/order_items_preview_card.dart';
import 'package:aasyou/screens/my_orders/widgets/order_meta_card.dart';
import 'package:aasyou/screens/my_orders/widgets/order_status_hero_card.dart';
import 'package:aasyou/screens/my_orders/widgets/return_dialog.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_feedback/product_feedback_bloc.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_refresh_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/whole_page_progress.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../l10n/app_localizations.dart';
import '../bloc/order_detail/order_detail_bloc.dart';
import '../widgets/order_note_display_widget.dart';

class OrderDetailPage extends StatefulWidget {
  final String orderSlug;

  /// Shown in the right pane of My orders on a landscape tablet (not pushed as a route): the title bar
  /// has no back button and the action bar stays inside the pane.
  final bool embedded;
  const OrderDetailPage({super.key, required this.orderSlug, this.embedded = false});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  @override
  void initState() {
    super.initState();
    _fetchOrder();
  }

  Future<void> _fetchOrder() async {
    if (!mounted) return;
    context
        .read<OrderDetailBloc>()
        .add(FetchOrderDetail(orderSlug: widget.orderSlug));
  }

  Future<void> _onRated() async {
    if (!mounted) return;
    context.read<ProductFeedbackBloc>().add(ResetProductFeedback());
    await _fetchOrder();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ToastManager.show(
      context: context,
      message: l10n?.orderDetailsRefreshed ?? 'Order details refreshed',
      duration: const Duration(seconds: 1),
    );
  }

  Future<void> _launchInvoice(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (!await canLaunchUrl(uri)) {
      log('Cannot launch URL: $uri');
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _showReturnDialog(OrderDetailData order) {
    openOrderItemsActionDialog(context, order, fallbackSlug: widget.orderSlug);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ReturnOrderItemBloc, ReturnOrderItemState>(
          listener: _onReturnState,
        ),
        BlocListener<ReOrderBloc, ReOrderState>(listener: _onReOrderState),
      ],
      child: Stack(
        children: [
          BlocBuilder<OrderDetailBloc, OrderDetailState>(
            builder: (context, state) {
              final bar = _buildBottomBar(state);
              return CustomScaffold(
                showViewCart: false,
                title: AppLocalizations.of(context)?.orderSummary ??
                    'Order Summary',
                showAppBar: true,
                appBar: widget.embedded ? _embeddedTitleBar(context) : null,
                backgroundColor: context.ds.bg,
                body: _capped(
                  context,
                  CustomRefreshIndicator(
                    onRefresh: _fetchOrder,
                    child: _buildBody(context, state),
                  ),
                ),
                bottomNavigationBar: bar == null || !context.isTablet
                    ? bar
                    : ColoredBox(color: context.ds.surface, child: _capped(context, bar)),
              );
            },
          ),
          BlocSelector<DownloadInvoiceBloc, DownloadInvoiceState, bool>(
            selector: (s) => s is DownloadInvoiceLoading,
            builder: (context, downloading) {
              return BlocSelector<ReOrderBloc, ReOrderState, bool>(
                selector: (s) => s is ReOrderInProgress,
                builder: (context, reOrdering) {
                  final showOverlay = downloading || reOrdering;
                  return AnimatedOpacity(
                    opacity: showOverlay ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: showOverlay
                        ? const WholePageProgress()
                        : const SizedBox.shrink(),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  /// Tablets: the order column centred at the form width (standalone and in the My orders pane).
  /// Phones: unchanged.
  Widget _capped(BuildContext context, Widget child) {
    if (!context.isTablet) return child;
    return DsContent(maxWidth: DsSize.maxFormWidth, child: child);
  }

  /// Title bar of the embedded detail pane: same title, no back button (nothing to go back to).
  PreferredSizeWidget _embeddedTitleBar(BuildContext context) {
    final ds = context.ds;
    return AppBar(
      key: const Key('order-detail-pane-bar'),
      automaticallyImplyLeading: false,
      backgroundColor: ds.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: DsSpace.lg,
      title: Text(
        AppLocalizations.of(context)?.orderSummary ?? 'Order Summary',
        style: DsText.sectionTitle(ds),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: ds.divider),
      ),
    );
  }

  Widget _buildBody(BuildContext context, OrderDetailState state) {
    if (state is OrderDetailLoading || state is OrderDetailInitial) {
      return const CustomCircularProgressIndicator();
    }
    if (state is OrderDetailFailed) {
      return _ErrorView(message: state.error, onRetry: _fetchOrder);
    }
    if (state is! OrderDetailLoaded) return const SizedBox.shrink();
    final order = state.cartData.first.data;
    if (order == null) {
      return _ErrorView(
        message: AppLocalizations.of(context)?.errorLoadingOrder ??
            "Couldn't load order details",
        onRetry: _fetchOrder,
      );
    }
    final status = OrderStatusX.fromString(order.status);
    return _LoadedBody(
      order: order,
      status: status,
      onRated: _onRated,
      onReturnTap: () => _showReturnDialog(order),
      onDownloadInvoice: () => _launchInvoice(order.invoice),
    );
  }

  Widget? _buildBottomBar(OrderDetailState state) {
    if (state is! OrderDetailLoaded) return null;
    final order = state.cartData.first.data;
    if (order == null) return null;
    final status = OrderStatusX.fromString(order.status);
    return OrderActionBar(
      order: order,
      status: status,
      onReturnTap: () => _showReturnDialog(order),
    );
  }

  void _onReturnState(BuildContext context, ReturnOrderItemState state) {
    if (state is ReturnOrderItemSuccess) {
      ToastManager.show(context: context, message: state.message);
      _fetchOrder();
      context.read<GetMyOrderBloc>().add(RefreshMyOrders());
    } else if (state is ReturnOrderItemFailed) {
      ToastManager.show(
        context: context,
        message: state.error,
        type: ToastType.error,
      );
    }
  }

  void _onReOrderState(BuildContext context, ReOrderState state) {
    if (state is ReOrderedSuccess) {
      context.go(AppRoutes.home);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.push(AppRoutes.cart);
      });
    } else if (state is ReOrderedFailed) {
      ToastManager.show(
        context: context,
        message: state.errorList.join('\n\n'),
        type: ToastType.error,
        duration: const Duration(seconds: 5),
      );
    }
  }
}

/// Delivery orders on their way (packed for the rider, rider assigned, picked
/// up, out for delivery) may need the delivery code; self pickup never does.
@visibleForTesting
bool showsDeliveryCode(OrderDetailData order, OrderStatus status) {
  if ((order.slug ?? '').isEmpty) return false;
  if ((order.deliveryMode ?? 'delivery') == 'self_pickup') return false;
  return status == OrderStatus.readyForPickup ||
      status == OrderStatus.assigned ||
      status.isInTransit ||
      (order.status ?? '').toLowerCase() == 'collected';
}

class _LoadedBody extends StatelessWidget {
  final OrderDetailData order;
  final OrderStatus status;
  final Future<void> Function() onRated;
  final VoidCallback onReturnTap;
  final VoidCallback onDownloadInvoice;

  const _LoadedBody({
    required this.order,
    required this.status,
    required this.onRated,
    required this.onReturnTap,
    required this.onDownloadInvoice,
  });

  /// Live tracking exists for delivery orders that are on their way with a rider (same rule as the
  /// "Track your order" button of My Orders); self pickup has nothing to track on a map.
  bool get _canTrack =>
      status.allowsTrack &&
      (order.deliveryMode ?? '') != 'self_pickup' &&
      order.deliveryBoyId != null &&
      (order.slug ?? '').isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final children = <Widget>[
      OrderStatusHeroCard(
        order: order,
        status: status,
        onTrack: _canTrack
            ? () => context.push(AppRoutes.deliveryTracking, extra: {'order-slug': order.slug})
            : null,
      ),
      // Self-pickup handover: the store asks for this OTP at the counter. The
      // endpoint only answers while the order is ready_for_customer_pickup, so
      // the card is mounted for exactly that status.
      if (status == OrderStatus.readyForCustomerPickup &&
          (order.slug ?? '').isNotEmpty)
        BlocProvider<PickupOtpBloc>(
          key: ValueKey('pickup-otp-${order.slug}'),
          create: (_) =>
              PickupOtpBloc()..add(FetchPickupOtp(orderSlug: order.slug!)),
          child: PickupOtpCard(orderSlug: order.slug!),
        ),
      // Delivery code (#6): the rider marks the order Delivered only with it.
      // The card asks the server and stays hidden unless riders are asked for it.
      if (showsDeliveryCode(order, status))
        DeliveryOtpCard(
          key: ValueKey('delivery-otp-${order.slug}'),
          orderSlug: order.slug!,
        ),
      OrderBelowHeroSection(
        order: order,
        status: status,
        onRated: onRated,
        avgRating: avgRatingCalculation(),
      ),
      const SizedBox(height: DsSpace.md),
      OrderItemsPreviewCard(
        items: order.items,
        subtotal: order.subtotal,
      ),
      if (status.allowsCancel) ...[
        const SizedBox(height: DsSpace.md),
        OrderCancelTile(
          status: status,
          onCancelTap: onReturnTap,
          // Products are not cancellable unless the shop allows it: say so on the row itself instead of
          // leaving "Cancel order" to look broken (client, order #133).
          canCancelAnyItem: order.items.any(canCustomerCancelOrderItem),
        ),
      ],
      const SizedBox(height: DsSpace.md),
      OrderAddressCard(
        label: status == OrderStatus.delivered
            ? (l10n?.deliveredTo ?? 'Delivered to')
            : (l10n?.deliveryAddress ?? 'Delivery address'),
        address: order.shippingAddress1 ?? '',
        addressType: order.shippingAddressType,
      ),
      if ((order.orderNote ?? '').trim().isNotEmpty) ...[
        const SizedBox(height: DsSpace.md),
        OrderNoteDisplayWidget(orderNote: order.orderNote ?? ''),
      ],
      const SizedBox(height: DsSpace.md),
      _BillSummaryGuard(
        order: order,
        onDownloadInvoice: onDownloadInvoice,
      ),
      const SizedBox(height: DsSpace.md),
      OrderMetaCard(
        orderId: order.id?.toString() ?? '',
        paymentMethod: order.paymentMethod ?? '',
        createdAt: order.createdAt,
        invoiceUrl: order.invoice,
        onDownloadInvoice: onDownloadInvoice,
      ),
      const SizedBox(height: DsSpace.sm),
      const OrderHelpLink(),
      const SizedBox(height: DsSpace.lg),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.lg),
      child: Column(children: children),
    );
  }

  double avgRatingCalculation() {
    final ratings = order.items
        .map((data) => data.userReview?.rating?.toDouble() ?? 0.0)
        .toList();

    if (ratings.isEmpty) return 0.0;

    final total = ratings.reduce((a, b) => a + b);
    return total / ratings.length;
  }
}

class _BillSummaryGuard extends StatelessWidget {
  final OrderDetailData order;
  final VoidCallback onDownloadInvoice;

  const _BillSummaryGuard({
    required this.order,
    required this.onDownloadInvoice,
  });

  @override
  Widget build(BuildContext context) {
    final totalPayable = double.tryParse(order.totalPayable ?? '');
    final subtotal = double.tryParse(order.subtotal ?? '');
    final deliveryCharge = double.tryParse(order.deliveryCharge ?? '');
    final handling = double.tryParse(order.handlingCharges ?? '');
    final perStore = double.tryParse(order.perStoreDropOffFee ?? '');
    final finalTotal = double.tryParse(order.finalTotal ?? '');
    final promoDiscount = double.tryParse(order.promoDiscount ?? '0.0') ?? 0.0;

    if (totalPayable == null ||
        subtotal == null ||
        deliveryCharge == null ||
        handling == null ||
        perStore == null ||
        finalTotal == null) {
      return const SizedBox.shrink();
    }

    return BillSummaryWidget(
      itemsOriginalPrice: totalPayable,
      itemsDiscountedPrice: subtotal,
      itemsSavings: 0,
      deliveryChargeOriginal: deliveryCharge,
      handlingCharge: handling,
      perStoreDropOffFees: perStore,
      grandTotal: finalTotal,
      totalSavings: 0,
      isFromOrderDetail: true,
      downloadInvoice: onDownloadInvoice,
      promoCode: order.promoCode,
      promoDiscount: promoDiscount,
      totalPayable: totalPayable,
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DsEmptyState(
      icon: Icons.cloud_off_rounded,
      title: message,
      actionLabel: l10n?.retryLabel ?? 'Retry',
      onAction: onRetry,
    );
  }
}
