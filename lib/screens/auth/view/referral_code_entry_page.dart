import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/auth/widgets/auth_widgets.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/auth/bloc/apply_referral/apply_referral_bloc.dart';
import 'package:aasyou/services/referral_attribution_service.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/whole_page_progress.dart';

import '../../cart_page/bloc/get_user_cart/get_user_cart_bloc.dart';

class ReferralCodeEntryPage extends StatefulWidget {
  const ReferralCodeEntryPage({super.key});

  @override
  State<ReferralCodeEntryPage> createState() => _ReferralCodeEntryPageState();
}

class _ReferralCodeEntryPageState extends State<ReferralCodeEntryPage> {
  final TextEditingController _codeController = TextEditingController();
  final ReferralAttributionService _attribution =
      GetIt.instance<ReferralAttributionService>();

  bool _hasPrefilled = false;

  @override
  void initState() {
    super.initState();
    _loadStoredCode();
  }

  Future<void> _loadStoredCode() async {
    final stored = await _attribution.getCode();
    if (!mounted) return;
    if (stored != null && stored.isNotEmpty) {
      _codeController.text = stored;
      setState(() => _hasPrefilled = true);
    }
  }

  void _onApply() {
    FocusManager.instance.primaryFocus?.unfocus();
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      _onSkip();
      return;
    }
    context
        .read<ApplyReferralBloc>()
        .add(ApplyReferralRequest(code: code));
  }

  void _onSkip() {
    FocusManager.instance.primaryFocus?.unfocus();
    context
        .read<ApplyReferralBloc>()
        .add(const ApplyReferralRequest(code: null));
  }

  Future<void> _onSuccess(String successMessage) async {
    await _attribution.clearCode();
    if (!mounted) return;
    if (successMessage.isNotEmpty) {
      ToastManager.show(
        context: context,
        message: successMessage,
        type: ToastType.success,
      );
    }
    // Mirror the AuthSuccess path: splash decides where to send the user.
    GoRouter.of(context).pushReplacement(AppRoutes.splashScreen);
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      context.read<GetUserCartBloc>().add(SyncCart());
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      child: BlocConsumer<ApplyReferralBloc, ApplyReferralState>(
        listener: (context, state) {
          if (state is ApplyReferralSuccess) {
            final msg = state.message.isNotEmpty
                ? state.message
                : l10n.referralAppliedSuccess;
            _onSuccess(msg);
          } else if (state is ApplyReferralFailed) {
            ToastManager.show(
              context: context,
              message: state.message.isNotEmpty
                  ? state.message
                  : l10n.referralFailedRetry,
              type: ToastType.error,
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is ApplyReferralLoading;
          return Stack(
            children: [
              CustomScaffold(
                showAppBar: true,
                showViewCart: false,
                appBarActions: [
                  TextButton(
                    onPressed: isLoading ? null : _onSkip,
                    style: TextButton.styleFrom(
                      foregroundColor: context.ds.textMuted,
                      minimumSize:
                          const Size(DsSize.tapTarget, DsSize.tapTarget),
                    ),
                    child: Text(l10n.skipReferral, style: DsText.button),
                  ),
                  const SizedBox(width: DsSpace.sm),
                ],
                backgroundColor: context.ds.surface,
                body: SafeArea(
                  child: AbsorbPointer(
                    absorbing: isLoading,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: DsLayout.pageInsets(context,
                              top: DsSpace.xl, bottom: DsSpace.xxl)
                          .add(const EdgeInsets.symmetric(
                              horizontal: DsSpace.sm)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(
                              child: AuthHeroIcon(
                                  icon: Icons.card_giftcard_rounded)),
                          const SizedBox(height: DsSpace.xxl),
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.referralCodeTitle,
                              textAlign: TextAlign.center,
                              style: DsText.stat(context.ds)
                                  .copyWith(fontSize: 24),
                            ),
                          ),
                          const SizedBox(height: DsSpace.sm),
                          Text(
                            l10n.referralCodeSubtitle,
                            textAlign: TextAlign.center,
                            style: DsText.body(context.ds).copyWith(
                                color: context.ds.textMuted, height: 1.5),
                          ),
                          const SizedBox(height: DsSpace.xxl + DsSpace.sm),
                          DsTextField(
                            controller: _codeController,
                            hint: l10n.referralCodeHint,
                            prefixIcon:
                                const Icon(Icons.card_giftcard_outlined),
                            enabled: !isLoading,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _onApply(),
                          ),
                          if (_hasPrefilled) ...[
                            const SizedBox(height: DsSpace.sm),
                            Row(
                              children: [
                                Icon(Icons.info_outline,
                                    size: 16, color: context.ds.brandText),
                                const SizedBox(width: DsSpace.sm - 2),
                                Expanded(
                                  child: Text(
                                    l10n.referralCodePrefilledHint,
                                    style: DsText.caption(context.ds)
                                        .copyWith(color: context.ds.brandText),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: DsSpace.xl),
                          DsButton(
                            height: 52,
                            label: l10n.applyReferralCode,
                            onPressed: isLoading ? () {} : _onApply,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (isLoading) const WholePageProgress(),
            ],
          );
        },
      ),
    );
  }
}
