import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_event.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/screens/my_orders/widgets/order_result_view.dart';
import 'package:aasyou/screens/my_orders/bloc/get_my_order/get_my_order_event.dart';

import '../../../router/app_routes.dart';
import '../../cart_page/bloc/get_user_cart/get_user_cart_bloc.dart';
import '../bloc/get_my_order/get_my_order_bloc.dart';
import '../bloc/get_my_order/get_my_order_state.dart';
import 'package:aasyou/l10n/app_localizations.dart';

class OrderSuccessPage extends StatefulWidget {
  final String address;
  final String addressType;
  final String orderSlug;
  const OrderSuccessPage({super.key, required this.address, required this.addressType, required this.orderSlug});

  @override
  State<OrderSuccessPage> createState() => _OrderSuccessPageState();
}

class _OrderSuccessPageState extends State<OrderSuccessPage> {
  final confettiController = ConfettiController();
  bool isPlaying = false;

  @override
  void initState() {
    confettiController.play();
    stopAnimation();
    navigateBack();
    context.read<GetMyOrderBloc>().add(FetchMyOrder());
    context.read<CartBloc>().add(ClearCart(context: context));
    super.initState();
  }

  Future<void> stopAnimation () async {
    Future.delayed(const Duration(seconds: 5),(){
      confettiController.stop();
    });
  }

  Future<void> navigateBack() async {
    Future.delayed(const Duration(seconds: 8),(){
      if(mounted) {
        _openTracking();
      }
    });
  }

  /// Leaves this page for the live tracking of the new order (also what the 8 s timer does).
  void _openTracking() {
    GoRouter.of(context).pop();
    context.read<GetUserCartBloc>().add(RefreshUserCart());
    GoRouter.of(context).push(
        AppRoutes.deliveryTracking,
        extra: {
          'order-slug': widget.orderSlug
        }
    );
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    confettiController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      color: context.ds.surface,
      child: SafeArea(
        child: Stack(
          alignment: AlignmentGeometry.center,
          children: [
            Container(
              color: context.ds.bg,
              width: double.infinity,
              alignment: Alignment.center,
              child: Material(
                color: Colors.transparent,
                child: BlocBuilder<GetMyOrderBloc, GetMyOrderState>(
                  builder: (context, state) {
                    // The order list was asked for in initState; the number shows once it has the order.
                    int? orderId;
                    if (state is GetMyOrderLoaded) {
                      for (final o in state.myOrderData) {
                        if (o.slug == widget.orderSlug) orderId = o.id;
                      }
                    }
                    final view = OrderResultView(
                      title: l10n.orderPlaced,
                      address: widget.address,
                      addressType: widget.addressType,
                      orderNumber: orderId == null ? null : l10n.ordRdOrderNo('$orderId'),
                      primaryLabel: l10n.ordTrackYourOrder,
                      onPrimary: _openTracking,
                      secondaryLabel: l10n.ordRdContinueShopping,
                      onSecondary: () => GoRouter.of(context).pop(),
                    );
                    // Tablets: the result card and its buttons in a centred form-width column.
                    return context.isTablet ? DsContent(maxWidth: DsSize.maxFormWidth, child: view) : view;
                  },
                ),
              ),
            ),
            Positioned(
              top: -100,
              left: 80,
              child: ConfettiWidget(
                confettiController: confettiController,
                blastDirection: pi/2,
                numberOfParticles: 30,
                gravity: 0.03,
                emissionFrequency: 0.03,
                maxBlastForce: 20,
              ),
            ),
            Positioned(
              top: -100,
              right: 80,
              child: ConfettiWidget(
                confettiController: confettiController,
                blastDirection: pi/2,
                numberOfParticles: 30,
                gravity: 0.03,
                emissionFrequency: 0.03,
                maxBlastForce: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}