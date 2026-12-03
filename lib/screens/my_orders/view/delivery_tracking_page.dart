import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/my_orders/bloc/delivery_tracking/delivery_tracking_bloc.dart';
import 'package:aasyou/screens/my_orders/model/delivery_tracking_model.dart';
import 'package:aasyou/utils/widgets/custom_shimmer.dart';
import '../utils/tracking_route_manager.dart';
import '../widgets/delivery_details_section.dart';
import '../widgets/delivery_partner_not_assigned.dart';
import '../widgets/delivery_partner_section.dart';
import '../widgets/delivery_success_card.dart';
import '../widgets/order_details_section.dart';
import '../widgets/order_summary_widget.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../widgets/tracking_map_widget.dart';
import '../model/order_labels.dart';
import '../model/payment_label.dart';

/// Whether a tracked order is collected at the store (no delivery to track).
bool isSelfPickupOrder(TrackedOrder? order) =>
    (order?.deliveryMode ?? '').trim().toLowerCase() == 'self_pickup';

class DeliveryTrackingPage extends StatefulWidget {
  final String orderSlug;
  const DeliveryTrackingPage({super.key, required this.orderSlug});

  @override
  State<DeliveryTrackingPage> createState() => _DeliveryTrackingPageState();
}

class _DeliveryTrackingPageState extends State<DeliveryTrackingPage> {
  bool _sentToPickupDetail = false;

  /// A self-pickup order has no rider, route or ETA: "Arriving in" and "We'll
  /// assign a delivery partner" were wrong for it (client, 20 Nov). Show the
  /// order detail instead — it has the pickup code and the store's address.
  void _openPickupDetail() {
    if (_sentToPickupDetail) return;
    _sentToPickupDetail = true;
    _refreshTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      GoRouter.of(context).pushReplacement(
        AppRoutes.orderDetail,
        extra: {'order-slug': widget.orderSlug},
      );
    });
  }

  Timer? _refreshTimer;
  final TrackingRouteManager _routeManager = TrackingRouteManager();
  final GlobalKey<TrackingMapWidgetState> _mapKey = GlobalKey();

  DeliveryBoyTrackingModel? _currentTracking;
  bool _isDelivered = false;
  bool _trackingUpdateInProgress = false;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 8));

    context.read<DeliveryTrackingBloc>().add(
      FetchDeliveryTracking(orderSlug: widget.orderSlug),
    );

    _startPeriodicRefresh();
  }

  void _startPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) {
        context.read<DeliveryTrackingBloc>().add(
          FetchDeliveryTracking(orderSlug: widget.orderSlug),
        );
      }
    });
  }

  void _onRefreshTap() {
    context.read<DeliveryTrackingBloc>().add(
      FetchDeliveryTracking(orderSlug: widget.orderSlug),
    );
  }

  Future<void> _onTrackingLoaded(DeliveryTrackingLoaded state) async {
    if (!mounted || _trackingUpdateInProgress) return;
    _trackingUpdateInProgress = true;
    try {
      setState(() => _currentTracking = state.tracking);
      await _mapKey.currentState?.processTrackingUpdate(state.tracking);
    } finally {
      _trackingUpdateInProgress = false;
    }
  }

  String _getStatusText(String? status) {
    final l10n = AppLocalizations.of(context)!;
    if (status == null || status.isEmpty) return l10n.trackingOrder;
    final result = status.replaceAll('_', ' ').replaceAll('-', ' ');
    if (result.isEmpty) return l10n.trackingOrder;
    final label = orderStatusLabel(l10n, status.replaceAll('-', '_'));
    return label.isEmpty ? l10n.trackingOrder : label;
  }

  String _getETAText() {
    final l10n = AppLocalizations.of(context)!;
    final eta = _currentTracking?.data?.order?.estimatedDeliveryTime;
    if (eta == null || eta == 0) return l10n.shortly;
    return '$eta ${l10n.minutesLabel}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    final isDeliveredStatus =
        _isDelivered || _currentTracking?.data?.order?.status == 'delivered';

    return Scaffold(
      backgroundColor: ds.bg,
      appBar: AppBar(
        title: Text(
          isDeliveredStatus
              ? l10n.orderDelivered
              : _getStatusText(_currentTracking?.data?.order?.status),
        ),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => context.pop(),
          icon: const Icon(TablerIcons.arrow_narrow_left, size: 28),
        ),
      ),
      body: _layout(
        context,
        // Live map: on phones full width on top with a rounded bottom edge.
        map: (radius) => ClipRRect(
          borderRadius: radius,
          child: SizedBox(
            width: double.infinity,
            // Landscape tablet: the map fills the left pane's height.
            height: context.isExpanded ? double.infinity : 300,
            child: isDeliveredStatus
                ? _SuccessAnimation(
                    confettiController: _confettiController,
                  )
                : TrackingMapWidget(
                    key: _mapKey,
                    routeManager: _routeManager,
                    tracking: _currentTracking,
                    onRefreshTap: _onRefreshTap,
                  ),
          ),
        ),
        status: BlocConsumer<DeliveryTrackingBloc, DeliveryTrackingState>(
          listener: (context, state) {
            if (state is DeliveryTrackingLoaded) {
              if (isSelfPickupOrder(state.tracking.data?.order)) {
                _openPickupDetail();
                return;
              }
              if (state.tracking.data?.order?.status == 'delivered') {
                if (!_isDelivered) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() => _isDelivered = true);
                      _confettiController.play();
                      _refreshTimer?.cancel();
                    }
                  });
                }
              }
              if (!_trackingUpdateInProgress) _onTrackingLoaded(state);
            }
          },
          builder: (context, state) {
            final isFirstLoad =
                _currentTracking == null && state is DeliveryTrackingLoading;
            if (isFirstLoad) return _buildLoadingShimmer();
            if (state is DeliveryTrackingFailed &&
                _currentTracking == null) {
              return _buildErrorView(state.error);
            }
            return _buildContentSections(state);
          },
        ),
      ),
    );
  }

  /// Phones (and portrait tablets, capped at the form width): the map on top, the cards below, one
  /// scroll. Landscape tablet: the map fills the left, the status / partner / OTP cards scroll in a
  /// 400dp column on the right.
  Widget _layout(
    BuildContext context, {
    required Widget Function(BorderRadius radius) map,
    required Widget status,
  }) {
    if (context.isExpanded) {
      return Row(
        key: const Key('tracking-two-pane'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(DsSpace.lg, DsSpace.lg, 0, DsSpace.lg),
              child: map(DsRadius.cardAll),
            ),
          ),
          SizedBox(width: 400, child: SingleChildScrollView(child: status)),
        ],
      );
    }
    final column = SingleChildScrollView(
      child: Column(
        children: [
          map(const BorderRadius.vertical(bottom: Radius.circular(DsRadius.sheet))),
          status,
        ],
      ),
    );
    return context.isTablet ? DsContent(maxWidth: DsSize.maxFormWidth, child: column) : column;
  }

  Widget _buildLoadingShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.lg, DsSpace.lg, DsSpace.xl),
      child: Column(
        children: [
          for (final h in [88.0, 80.0, 180.0, 120.0])
            Padding(
              padding: const EdgeInsets.only(bottom: DsSpace.md),
              child: ShimmerWidget.rectangular(isBorder: true, height: h),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorView(String errorMsg) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: DsSpace.xl),
      child: DsEmptyState(
        icon: TablerIcons.shopping_bag,
        title: errorMsg,
        actionLabel: l10n.retry,
        onAction: _onRefreshTap,
      ),
    );
  }

  Widget _buildContentSections(DeliveryTrackingState state) {
    final l10n = AppLocalizations.of(context)!;
    final tracking =
        (state is DeliveryTrackingLoaded) ? state.tracking : _currentTracking;

    if (tracking == null || tracking.data?.order == null) {
      return _buildLoadingShimmer();
    }

    final order = tracking.data!.order;
    final routeDetails = tracking.data?.route?.routeDetails ?? [];
    final deliveryBoys = tracking.data?.deliveryBoys ?? const [];

    final partnerName = order?.deliveryBoyName ??
        (deliveryBoys.isNotEmpty
            ? deliveryBoys.first.data?.deliveryBoy?.fullName
            : null) ??
        l10n.deliveryPartner;
    final partnerPhone = order?.deliveryBoyPhone?.toString();
    final deliveryPartnerProfile = order?.deliveryBoyProfile ?? '';

    final addressType = order?.shippingAddressType;
    final destTitle = (addressType ?? '').trim().isEmpty
        ? l10n.destinationLabel
        : orderAddressTypeLabel(l10n, addressType!);
    final destSubtitle = [
      order?.shippingAddress1,
      order?.shippingLandmark,
      order?.shippingCity,
    ].whereType<String>().where((s) => s.trim().isNotEmpty).join(', ');

    final orderIdText = order?.id?.toString() ?? '';
    final paymentText = friendlyPaymentLabel(order?.paymentMethod ?? '', l10n);
    final placedAtText = order?.createdAt ?? '';

    final children = <Widget>[
      _EtaCard(
        isDelivered: _isDelivered,
        etaText: _getETAText(),
      ),
      if (_isDelivered)
        const DeliverySuccessCard()
      else if (deliveryBoys.isEmpty)
        const DeliveryPartnerNotAssigned()
      else
        DeliveryPartnerSection(
          name: partnerName,
          phone: partnerPhone,
          deliveryBoyProfile: deliveryPartnerProfile,
        ),
      DeliveryDetailsSection(
        stops: routeDetails,
        destTitle: destTitle,
        destSubtitle: destSubtitle,
        isDelivered: _isDelivered,
      ),
      OrderSummaryWidget(orderData: order ?? TrackedOrder()),
      OrderDetailsSection(
        orderId: orderIdText,
        payment: paymentText,
        orderPlaced: paymentText,
        placedAt: placedAtText,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.lg, DsSpace.lg, DsSpace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: DsSpace.md),
            children[i],
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _refreshTimer?.cancel();
    super.dispose();
  }
}

/// "Arriving in 30 minutes" hero (or "Successfully delivered" once it is done).
class _EtaCard extends StatelessWidget {
  final bool isDelivered;
  final String etaText;
  const _EtaCard({required this.isDelivered, required this.etaText});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    final tone = isDelivered ? ds.success : ds.brandText;
    return DsCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDelivered ? ds.successSoft : ds.brandSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(isDelivered ? TablerIcons.circle_check : TablerIcons.clock, size: 26, color: tone),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isDelivered ? l10n.orderDelivered : l10n.arrivingIn, style: DsText.subtitle(ds)),
                const SizedBox(height: 2),
                Semantics(
                  header: true,
                  child: Text(
                    isDelivered ? l10n.successfullyDelivered : etaText,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.2, color: ds.textStrong),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessAnimation extends StatelessWidget {
  final ConfettiController confettiController;
  const _SuccessAnimation({required this.confettiController});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      width: double.infinity,
      height: 300,
      color: ds.surface,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ConfettiWidget(
            confettiController: confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.pink,
              Colors.orange,
              Colors.purple,
            ],
            createParticlePath: _drawStar,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(color: ds.successSoft, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(color: ds.successFill, shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded, size: 52, color: Colors.white),
                ),
              ),
              const SizedBox(height: DsSpace.lg),
              Text(
                AppLocalizations.of(context)!.orderDeliveredSuccessfully,
                textAlign: TextAlign.center,
                style: DsText.body(ds),
              ),
            ],
          ),
        ],
      ),
    );
  }

  ui.Path _drawStar(Size size) {
    double degToRad(double deg) => deg * (math.pi / 180.0);
    const numberOfPoints = 5;
    final halfWidth = size.width / 2;
    final externalRadius = halfWidth;
    final internalRadius = halfWidth / 2.5;
    final degreesPerStep = degToRad(360 / numberOfPoints);
    final halfDegreesPerStep = degreesPerStep / 2;
    final path = ui.Path();
    final fullAngle = degToRad(360);
    path.moveTo(size.width, halfWidth);
    for (double step = 0; step < fullAngle; step += degreesPerStep) {
      path.lineTo(halfWidth + externalRadius * math.cos(step),
          halfWidth + externalRadius * math.sin(step));
      path.lineTo(
          halfWidth + internalRadius * math.cos(step + halfDegreesPerStep),
          halfWidth + internalRadius * math.sin(step + halfDegreesPerStep));
    }
    path.close();
    return path;
  }
}
