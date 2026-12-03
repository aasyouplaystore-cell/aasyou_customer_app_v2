import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/payment_options/bloc/payment_event.dart';
import 'package:aasyou/screens/wallet_page/bloc/user_wallet/user_wallet_bloc.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/whole_page_progress.dart';
import '../../../config/global.dart';
import '../../../config/payment_config.dart';
import '../../../l10n/app_localizations.dart';
import '../../payment_options/bloc/payment_bloc.dart';
import '../../payment_options/bloc/payment_state.dart';
import '../../payment_options/widgets/webview_payment.dart';

class AddMoneyPage extends StatefulWidget {
  const AddMoneyPage({super.key});

  @override
  State<AddMoneyPage> createState() => _AddMoneyPageState();
}

class _AddMoneyPageState extends State<AddMoneyPage> {
  final TextEditingController _amountController = TextEditingController();
  int? _selectedAmount;
  String? selectedPaymentMethod;
  PaymentMethodType? selectedPaymentMethodType;

  final List<int> _suggestedAmounts = [2000, 5000, 700, 300];

  @override
  void initState() {
    super.initState();
    _amountController.text = '2000';
    _selectedAmount = 2000;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _onAmountSelected(int amount) {
    setState(() {
      _selectedAmount = amount;
      _amountController.text = '$amount';
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentBloc, PaymentState>(
      listener: (context, state) {
        if(state is PaymentSuccess) {
          if(selectedPaymentMethod == 'flutterwave') {
            Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => WebViewPaymentPage(
                  paymentUrl: state.orderId,
                  onPaymentSuccess: () {},
                  onPaymentFailure: () {
                    GoRouter.of(context).pop();
                    context.read<UserWalletBloc>().add(FetchUserWallet());
                  },
                ))
            );
          } else {
            GoRouter.of(context).pop();
            context.read<UserWalletBloc>().add(FetchUserWallet());
          }
        }
        else if (state is PaymentFailure) {
          ToastManager.show(
            context: context,
            message: AppLocalizations.of(context)!.paymentFailed
          );
        }
      },
      builder: (context, state) {
        final l10n = context.l10n;
        final ds = context.ds;
        return Stack(
          children: [
            CustomScaffold(
              showViewCart: false,
              backgroundColor: ds.bg,
              appBar: DsSubPageBar(title: l10n.addMoney),
              body: ListView(
                padding: DsLayout.pageInsets(context,
                    top: DsSpace.lg,
                    bottom: DsSpace.xxl,
                    // Tablets: forms at the form width.
                    maxWidth: context.isTablet ? DsSize.maxFormWidth : DsSize.maxContentWidth),
                children: [
                  DsCard(
                    padding: const EdgeInsets.all(DsSpace.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Enter Amount label + amount input field
                        DsTextField(
                          controller: _amountController,
                          label: l10n.enterAmount,
                          prefixText: AppHelpers.currency,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedAmount = int.tryParse(value);
                            });
                          },
                        ),
                        const SizedBox(height: DsSpace.lg),
                        Text(l10n.acctQuickAmounts, style: DsText.caption(ds)),
                        const SizedBox(height: DsSpace.sm),
                        // Suggested amount chips
                        Wrap(
                          spacing: DsSpace.sm,
                          runSpacing: DsSpace.sm,
                          children: [
                            for (final amount in [..._suggestedAmounts]..sort())
                              DsPillChip(
                                label: '${AppHelpers.currency}'
                                    '${NumberFormat('#,##,##0', 'en_IN').format(amount)}',
                                selected: _selectedAmount == amount,
                                onTap: () => _onAmountSelected(amount),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: DsSpace.lg),
                  DsCard(
                    color: ds.surfaceTint,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline_rounded,
                                size: 20, color: ds.text),
                            const SizedBox(width: DsSpace.sm),
                            Text(l10n.note, style: DsText.cardTitle(ds)),
                          ],
                        ),
                        const SizedBox(height: DsSpace.md),
                        _buildBulletPoint(
                          l10n.hyperlocalWalletBalanceValidFor1Year,
                        ),
                        const SizedBox(height: DsSpace.sm),
                        _buildBulletPoint(
                          l10n.hyperlocalWalletBalanceCannotBeTransferred,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: DsBottomBar(
                child: DsContent(
                maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
                child: DsButton(
                    label: l10n.addMoney,
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () async {
                      // Validate amount
                      if (_selectedAmount == null || _selectedAmount! < 1) {
                        ToastManager.show(
                          context: context,
                          message: AppLocalizations.of(context)!
                              .pleaseEnterAnAmountGreaterThanOrEqualTo1,
                          type: ToastType.error,
                        );
                        return;
                      }

                      final paymentMethodType = await context.push(
                        AppRoutes.paymentOptions,
                        extra: {
                          'totalAmount': _selectedAmount,
                          'isFromAddMoney': true
                        },
                      );

                      if (paymentMethodType != null &&
                          paymentMethodType is PaymentMethodType) {
                        final paymentMethod = PaymentConfig.getPaymentMethodByType(
                            paymentMethodType);
                        if (paymentMethod != null) {
                          setState(() {
                            selectedPaymentMethod = paymentMethod.id;
                            selectedPaymentMethodType = paymentMethod.type;
                          });
                        }
                      }
                      if (context.mounted) {
                        context.read<PaymentBloc>().add(InitiatePaymentEvent(
                            amount: _selectedAmount!.toDouble(),
                            paymentMethodType: selectedPaymentMethodType!,
                            additionalData: {
                              'customerName':
                                  Global.userData?.name.toString() ?? '',
                              'email': Global.userData?.email.toString() ?? '',
                              'phone': Global.userData?.mobile.toString() ?? '',
                            },
                            description: '',
                            addMoneyToWallet: true,
                            context: context));
                      }
                    },
                  ),
              ),
              ),
            ),

            if(state is PaymentLoading)
              const WholePageProgress()
          ],
        );
      },
    );
  }

  Widget _buildBulletPoint(String text) {
    final ds = context.ds;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('• ', style: DsText.subtitle(ds)),
        Expanded(child: Text(text, style: DsText.subtitle(ds))),
      ],
    );
  }
}
