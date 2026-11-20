import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/screens/cart_page/bloc/promo_code/promo_code_event.dart';
import 'package:aasyou/screens/cart_page/bloc/promo_code/promo_code_state.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_refresh_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/widgets/custom_toast.dart';
import '../bloc/promo_code/promo_code_bloc.dart';
import '../bloc/validate_promo_code/validate_promo_code_bloc.dart';
import '../widgets/coupon_card.dart';

class PromoCodePage extends StatefulWidget {
  final double? cartAmount;
  final double? deliveryCharges;
  const PromoCodePage({super.key, this.cartAmount, this.deliveryCharges});

  @override
  State<PromoCodePage> createState() => _PromoCodePageState();
}

class _PromoCodePageState extends State<PromoCodePage> {

  @override
  void initState() {
    super.initState();
    // TODO: implement initState
    context.read<PromoCodeBloc>().add(FetchPromoCode());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomScaffold(
      showViewCart: false,
      appBar: AppBar(
        title: Text(l10n?.promoCodeCoupons ?? 'Promo Code & Coupons'),
      ),
      body: BlocListener<ValidatePromoCodeBloc, ValidatePromoCodeState>(
        listener: (context, state) {
          if(state is ValidatePromoCodeLoading){
            // Show loading
          }
          if(state is ValidatePromoCodeLoaded){
            context.read<PromoCodeBloc>().add(SelectPromoCode(context.read<ValidatePromoCodeBloc>().selectedPromoCode));
            GoRouter.of(context).pop(context.read<ValidatePromoCodeBloc>().selectedPromoCode);
          }
          if(state is ValidatePromoCodeFailed){
            ToastManager.show(context: context, message: state.error, type: ToastType.error);
          }
        },
        child: BlocBuilder<PromoCodeBloc, PromoCodeState>(
          builder: (BuildContext context, PromoCodeState state) {
            if(state is PromoCodeLoaded && state.promoCodeData.isEmpty) {
              // #96: no coupons was a blank white page; say so (pull down to check again).
              return _PromoMessage(
                icon: Icons.local_offer_outlined,
                title: l10n?.noPromoCodesAvailable ?? 'No Promo Codes Available',
                subtitle: l10n?.promoCodesComeLater ?? 'New offers will show here when the shops add them.',
                onRetry: () => context.read<PromoCodeBloc>().add(FetchPromoCode()),
                retryLabel: l10n?.retry ?? 'Retry',
              );
            }
            if(state is PromoCodeLoaded) {
              return Stack(
                children: [
                  CustomRefreshIndicator(
                    onRefresh: () async {
                      context.read<PromoCodeBloc>().add(FetchPromoCode());
                    },
                    child: ListView.builder(
                      itemCount: state.promoCodeData.length,
                      itemBuilder: (context, index){
                        final coupon = state.promoCodeData[index];
                        return BlocBuilder<ValidatePromoCodeBloc, ValidatePromoCodeState>(
                          builder: (context, validateState) {
                            bool isThisCouponLoading = false;
                            if(validateState is ValidatePromoCodeLoading &&
                                context.read<ValidatePromoCodeBloc>().selectedPromoCode == coupon.code){
                              isThisCouponLoading = true;
                            }

                            return CouponCard(
                              title: coupon.description ?? '',
                              subtitle: coupon.description ?? '',
                              couponCode: coupon.code ?? '',
                              isCollected: context.read<PromoCodeBloc>().selectedPromoCode == coupon.code,
                              isLoading: isThisCouponLoading,
                              onTap: (){
                                final code = coupon.code ?? '';
                                if(code.isNotEmpty){
                                   // Store selected code temporarily in bloc validtor
                                   context.read<ValidatePromoCodeBloc>().selectedPromoCode = code;
                                   context.read<ValidatePromoCodeBloc>().add(ValidatePromoCodeRequest(
                                     promoCode: code,
                                     cartAmount: widget.cartAmount?.toInt() ?? 0,
                                     deliveryCharges: widget.deliveryCharges?.toInt() ?? 0
                                   ));
                                }
                              },
                            );
                          }
                        );
                      }
                    ),
                  ),
                ],
              );
            } else if(state is PromoCodeFailed) {
              return _PromoMessage(
                icon: Icons.wifi_off_rounded,
                title: l10n?.somethingWentWrong ?? 'Something went wrong',
                subtitle: l10n?.tryAgain ?? 'Please try again',
                onRetry: () => context.read<PromoCodeBloc>().add(FetchPromoCode()),
                retryLabel: l10n?.retry ?? 'Retry',
              );
            }
            return const CustomCircularProgressIndicator();
          },
        ),
      )
    );
  }
}

/// Empty or failed coupon list: an icon, a line of text and a retry button
/// instead of a blank page (#96).
class _PromoMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String retryLabel;
  final VoidCallback onRetry;

  const _PromoMessage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            // Explicit colours: the theme's outlined button drew near-white text here (#98).
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
                side: const BorderSide(color: AppTheme.primaryColor),
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
              ),
              child: Text(retryLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}
