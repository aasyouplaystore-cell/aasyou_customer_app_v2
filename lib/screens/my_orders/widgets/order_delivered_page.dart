import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_event.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/screens/my_orders/widgets/order_result_view.dart';
import 'package:aasyou/screens/my_orders/bloc/order_detail/order_detail_bloc.dart';
import 'package:aasyou/l10n/app_localizations.dart';

class OrderDeliveredPage extends StatefulWidget {
  final String address;
  final String addressType;
  final String orderSlug;
  const OrderDeliveredPage({super.key, required this.address, required this.addressType, required this.orderSlug});

  @override
  State<OrderDeliveredPage> createState() => _OrderDeliveredPageState();
}

class _OrderDeliveredPageState extends State<OrderDeliveredPage> {
  final confettiController = ConfettiController();
  bool isPlaying = false;

  @override
  void initState() {
    // TODO: implement initState
    confettiController.play();

    stopAnimation();
    navigateBack();
    context.read<CartBloc>().add(ClearCart(context: context));
    super.initState();
  }

  Future<void> stopAnimation () async {
    Future.delayed(const Duration(seconds: 5),(){
      confettiController.stop();
    });
  }

  Future<void> navigateBack() async {
    Future.delayed(const Duration(seconds: 6),(){
      if(mounted) {
        GoRouter.of(context).pop();
        context.read<OrderDetailBloc>().add(FetchOrderDetail(orderSlug: widget.orderSlug));
      }
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    confettiController.dispose();
  }

  /// Tablets: the result card in a centred form-width column, like the "Order placed" page.
  Widget _capped(BuildContext context, Widget view) =>
      context.isTablet ? DsContent(maxWidth: DsSize.maxFormWidth, child: view) : view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Stack(
      alignment: AlignmentGeometry.center,
      children: [
        Container(
          color: context.ds.bg,
          width: double.infinity,
          alignment: Alignment.center,
          child: Material(
            color: Colors.transparent,
            child: SafeArea(
              child: _capped(
                context,
                OrderResultView(
                  title: l10n.orderDelivered,
                  address: widget.address,
                  addressType: widget.addressType,
                ),
              ),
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
    );
  }
}