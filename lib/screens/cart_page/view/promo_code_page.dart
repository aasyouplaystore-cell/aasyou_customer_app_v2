import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import '../model/promo_code_model.dart';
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
    final l10n = context.l10n;
    return CustomScaffold(
      showViewCart: false,
      backgroundColor: context.ds.bg,
      appBar: DsSubPageBar(title: l10n.promoCodeCoupons),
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
                title: l10n.noPromoCodesAvailable,
                subtitle: l10n.promoCodesComeLater,
                onRetry: () => context.read<PromoCodeBloc>().add(FetchPromoCode()),
                retryLabel: l10n.retry,
              );
            }
            if(state is PromoCodeLoaded) {
              return Stack(
                children: [
                  CustomRefreshIndicator(
                    onRefresh: () async {
                      context.read<PromoCodeBloc>().add(FetchPromoCode());
                    },
                    child: Builder(builder: (context) {
                      // Landscape tablet: two coupon cards per row inside the form width.
                      final perRow = context.isExpanded ? 2 : 1;
                      Widget couponAt(int index) {
                        final coupon = state.promoCodeData[index];
                        return BlocBuilder<ValidatePromoCodeBloc, ValidatePromoCodeState>(
                          builder: (context, validateState) {
                            bool isThisCouponLoading = false;
                            if(validateState is ValidatePromoCodeLoading &&
                                context.read<ValidatePromoCodeBloc>().selectedPromoCode == coupon.code){
                              isThisCouponLoading = true;
                            }

                            final headline = _headline(l10n, coupon);
                            return CouponCard(
                              title: headline ?? coupon.description ?? '',
                              subtitle: coupon.description ?? '',
                              footnote: _footnote(l10n, coupon),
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
                      final count = state.promoCodeData.length;
                      return ListView.builder(
                        padding: DsLayout.pageInsets(context,
                            top: DsSpace.lg,
                            bottom: DsSpace.xxl,
                            maxWidth: context.isTablet ? DsSize.maxFormWidth : DsSize.maxContentWidth),
                        itemCount: (count + perRow - 1) ~/ perRow,
                        itemBuilder: (context, row) {
                          if (perRow == 1) return couponAt(row);
                          final first = row * perRow;
                          // Both coupons of a row as tall as the taller one.
                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var k = 0; k < perRow; k++) ...[
                                  if (k > 0) const SizedBox(width: DsSpace.md),
                                  Expanded(
                                    child: first + k < count ? couponAt(first + k) : const SizedBox.shrink(),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ],
              );
            } else if(state is PromoCodeFailed) {
              return _PromoMessage(
                icon: Icons.wifi_off_rounded,
                title: l10n.somethingWentWrong,
                subtitle: l10n.tryAgain,
                onRetry: () => context.read<PromoCodeBloc>().add(FetchPromoCode()),
                retryLabel: l10n.retry,
              );
            }
            return const CustomCircularProgressIndicator();
          },
        ),
      )
    );
  }
}

/// "Save ₹50" / "10% off up to ₹100" from the coupon's own numbers (null when it has none to show).
String? _headline(AppLocalizations l10n, PromoCodeData coupon) {
  final amount = double.tryParse(coupon.discountAmount ?? '');
  if (amount == null || amount <= 0) return null;
  final type = (coupon.discountType ?? '').toLowerCase();
  if (type.contains('percent')) {
    final percent = _plain(amount);
    final cap = double.tryParse(coupon.maxDiscountValue ?? '');
    if (cap != null && cap > 0) {
      return l10n.acctCouponPercentUpTo(percent, _money(cap));
    }
    return l10n.acctCouponPercentOff(percent);
  }
  return l10n.acctCouponSaveFlat(_money(amount));
}

/// "Min. order ₹499 · Valid till 31 Dec 2026".
String? _footnote(AppLocalizations l10n, PromoCodeData coupon) {
  final parts = <String>[];
  final minOrder = double.tryParse(coupon.minOrderTotal ?? '');
  if (minOrder != null && minOrder > 0) {
    parts.add(l10n.acctCouponMinOrder(_money(minOrder)));
  }
  final end = DateTime.tryParse(coupon.endDate ?? '');
  if (end != null) {
    parts.add(l10n.acctCouponValidTill(DateFormat('d MMM yyyy').format(end)));
  }
  return parts.isEmpty ? null : parts.join(' · ');
}

String _plain(double value) =>
    NumberFormat('#,##,##0.##', 'en_IN').format(value);

String _money(double value) => '${AppHelpers.currency}${_plain(value)}';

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
    return DsEmptyState(
      icon: icon,
      title: title,
      message: subtitle,
      actionLabel: retryLabel,
      onAction: onRetry,
    );
  }
}
