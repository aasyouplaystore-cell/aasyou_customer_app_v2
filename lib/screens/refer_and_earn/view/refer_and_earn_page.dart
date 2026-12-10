import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'dart:io';
import 'package:share_plus/share_plus.dart';

import '../../../config/settings_data_instance.dart';
import '../bloc/refer_and_earn/refer_and_earn_bloc.dart';

class ReferAndEarnPage extends StatefulWidget {
  const ReferAndEarnPage({super.key});

  @override
  State<ReferAndEarnPage> createState() => _ReferAndEarnPageState();
}

class _ReferAndEarnPageState extends State<ReferAndEarnPage> {
  // Data from Bloc
  String referralCode = "";
  int totalReferrals = 0;
  double earnedAmount = 0.0;
  String? maxCommissionAmount;
  String? commissionRate;
  String? maxTimes;
  String? referralBonusType;

  @override
  void initState() {
    super.initState();
    context.read<ReferAndEarnBloc>().add(FetchReferInfo());
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return CustomScaffold(
      showViewCart: false,
      appBar: DsSubPageBar(title: AppLocalizations.of(context)!.referAndEarn),
      onConnectivityRestored: (context) async {
        context.read<ReferAndEarnBloc>().add(FetchReferInfo());
      },
      backgroundColor: ds.bg,
      body: BlocBuilder<ReferAndEarnBloc, ReferAndEarnState>(
        builder: (context, state) {
          if (state is ReferAndEarnLoading) {
            return const Center(child: DsLoader());
          }

          if (state is ReferAndEarnFailed) {
            return DsEmptyState(
              icon: Icons.error_outline,
              title: AppLocalizations.of(context)!.failedToLoadReferralData,
              actionLabel: AppLocalizations.of(context)!.retry,
              onAction: () =>
                  context.read<ReferAndEarnBloc>().add(FetchReferInfo()),
            );
          }

          if (state is ReferAndEarnLoaded) {
            final data = state.referAndEarnData;
            final program = data.program;

            referralCode = data.referralCode ??
                AppLocalizations.of(context)?.cmnNoReferralCode ??
                "NO CODE";
            totalReferrals = data.totalReferrals ?? 0;
            earnedAmount = (data.totalEarned ?? 0).toDouble();
            commissionRate = program?.referrerBonusValue ?? "0";
            maxCommissionAmount = program?.referrerBonusMaxCap ?? "0";
            maxTimes = program?.maxTimesBonus ?? "1";
            referralBonusType = data.program!.referrerBonusMethod.toString();

            return SingleChildScrollView(
              padding: DsLayout.pageInsets(context,
                  top: DsSpace.lg, bottom: DsSpace.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildReferAndEarnIllustrationDescription(),
                  const SizedBox(height: DsSpace.lg),
                  _buildStats(),
                  const SizedBox(height: DsSpace.lg),
                  _buildReferralCodeCard(),
                  const SizedBox(height: DsSpace.lg),
                  _buildHowItWorks(),
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildReferAndEarnIllustrationDescription() {
    final ds = context.ds;
    return DsCard(
      padding: const EdgeInsets.all(DsSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(
            child: CustomImageContainer(
              imagePath: 'assets/images/refer-and-earn-illustration.png',
              height: 190,
              width: double.infinity,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: DsSpace.lg),
          Semantics(
            header: true,
            child: Text(
              AppLocalizations.of(context)!.referAndEarnTitle,
              style: DsText.sectionTitle(ds),
            ),
          ),
          const SizedBox(height: DsSpace.sm),
          Text(
            AppLocalizations.of(context)!.referAndEarnDescription,
            style: DsText.body(ds),
          ),
        ],
      ),
    );
  }

  /// Friends joined and what they earned, from the same response as the code.
  Widget _buildStats() {
    final l10n = context.l10n;
    final ds = context.ds;
    Widget tile(String label, Widget value) => Expanded(
          child: DsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: DsText.caption(ds)),
                const SizedBox(height: DsSpace.xs),
                value,
              ],
            ),
          ),
        );
    return Row(
      children: [
        tile(
          l10n.acctReferFriendsJoined,
          Text('$totalReferrals', style: DsText.stat(ds)),
        ),
        const SizedBox(width: DsSpace.md),
        tile(
          l10n.acctReferTotalEarned,
          Text(
            '${AppHelpers.currency}${NumberFormat('#,##,##0', 'en_IN').format(earnedAmount)}',
            style: DsText.stat(ds).copyWith(color: ds.success),
          ),
        ),
      ],
    );
  }

  Widget _buildReferralCodeCard() {
    final ds = context.ds;
    final l10n = context.l10n;
    return DsCard(
      padding: const EdgeInsets.all(DsSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.acctReferYourCode, style: DsText.subtitle(ds)),
          const SizedBox(height: DsSpace.sm),
          Container(
            padding: const EdgeInsetsDirectional.only(
                start: DsSpace.lg, top: DsSpace.xs, bottom: DsSpace.xs),
            decoration: BoxDecoration(
              color: ds.brandSoft,
              borderRadius: DsRadius.tileAll,
              border: Border.all(color: ds.brandText.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    referralCode,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: ds.onBrandSoft,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.acctCopyCode,
                  icon: Icon(Icons.copy_rounded, color: ds.onBrandSoft),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: referralCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text(AppLocalizations.of(context)!.codeCopied)),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: DsSpace.lg),
          DsButton(
            label: AppLocalizations.of(context)!.share,
            icon: Icons.share_rounded,
            onPressed: _handleNativeShare,
          ),
        ],
      ),
    );
  }

  Widget _buildHowItWorks() {
    final currency = SettingsData.instance.system?.currencySymbol;
    final ds = context.ds;
    return DsCard(
      padding: const EdgeInsets.all(DsSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              AppLocalizations.of(context)!.howItWorks,
              style: DsText.sectionTitle(ds),
            ),
          ),
          const SizedBox(height: DsSpace.lg),
          _buildStep(
            number: '1',
            title: AppLocalizations.of(context)!.shareYourCode,
            description: AppLocalizations.of(context)!
                .sendYourReferralCodeOrAppLinkToFriends,
          ),
          _buildStep(
            number: '2',
            title: AppLocalizations.of(context)!.friendSignsUp,
            description:
                AppLocalizations.of(context)!.theyRegisterUsingYourReferralCode,
          ),
          _buildStep(
            number: '3',
            title: AppLocalizations.of(context)!.youEarn,
            description:
                '${AppLocalizations.of(context)!.whenTheyCompleteTheirFirstOrderYouEarn} ${referralBonusType == 'fixed' ? currency : ''}$commissionRate${referralBonusType == 'percentage' ? '%' : ''} (${AppLocalizations.of(context)!.upTo} $currency$maxCommissionAmount).',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildStep({
    required String number,
    required String title,
    required String description,
    bool isLast = false,
  }) {
    final ds = context.ds;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: ds.brandSoft,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    number,
                    style: TextStyle(
                      color: ds.onBrandSoft,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: DsSpace.xs),
                    color: ds.divider,
                  ),
                ),
            ],
          ),
          const SizedBox(width: DsSpace.lg),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : DsSpace.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: DsSpace.xs),
                  Text(title, style: DsText.cardTitle(ds).copyWith(fontSize: 15)),
                  const SizedBox(height: DsSpace.xs),
                  Text(description, style: DsText.subtitle(ds)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleNativeShare() {
    final systemSettings = SettingsData.instance.system;
    final appSettings = SettingsData.instance.app;

    final String appLink = Platform.isIOS
        ? (appSettings?.appstoreLink ?? "")
        : (appSettings?.playstoreLink ?? "");

    final l10n = AppLocalizations.of(context)!;
    final String message = l10n.cmnReferralShareMessage(
      referralCode,
      systemSettings?.appName ?? l10n.cmnOurApp,
      appLink,
    );

    SharePlus.instance.share(
      ShareParams(
        text: message,
        title: l10n.cmnShareReferralTitle,
      )
    );
  }

}
