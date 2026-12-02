import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';

import '../../../config/settings_data_instance.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/l10n/app_localizations.dart';

/// Enum that represents every policy you need.
enum PolicyType {
  aboutUs,
  privacyPolicy,
  termsAndConditions,
  refundPolicy,
  shippingPolicy,
  // add more here if needed
}

/// Extension to get a human-readable title for the AppBar.
extension PolicyTitle on PolicyType {
  String get title {
    switch (this) {
      case PolicyType.aboutUs:
        return AppLocales.current.aboutUs;
      case PolicyType.privacyPolicy:
        return AppLocales.current.privacyPolicy;
      case PolicyType.termsAndConditions:
        return AppLocales.current.termsCondition;
      case PolicyType.refundPolicy:
        return AppLocales.current.refundPolicy;
      case PolicyType.shippingPolicy:
        return AppLocales.current.shippingPolicy;
    }
  }

  /// Returns the HTML string from SettingsData (or an empty string if missing).
  String get htmlContent {
    final web = SettingsData.instance.web;
    switch (this) {
      case PolicyType.aboutUs:
        return web?.aboutUs ?? '';
      case PolicyType.privacyPolicy:
        return web?.privacyPolicy ?? '';
      case PolicyType.termsAndConditions:
        return web?.termsCondition ?? '';
      case PolicyType.refundPolicy:
        return web?.returnRefundPolicy ?? '';
      case PolicyType.shippingPolicy:
        return web?.shippingPolicy ?? '';
    }
  }
}

/// Reusable policy page.
class PolicyPage extends StatelessWidget {
  final PolicyType policyType;

  const PolicyPage({super.key, required this.policyType});

  @override
  Widget build(BuildContext context) {
    final String html = policyType.htmlContent;
    final String title = policyType.title;
    final bool isEmpty = html.trim().isEmpty;

    final ds = context.ds;
    return CustomScaffold(
      showViewCart: false,
      backgroundColor: ds.bg,
      appBar: DsSubPageBar(title: title),
      body: isEmpty
          ? const _PolicyEmptyState()
          : SingleChildScrollView(
              padding: DsLayout.pageInsets(context,
                  top: DsSpace.lg, bottom: DsSpace.xxl),
              child: DsCard(
                padding: const EdgeInsets.symmetric(
                    horizontal: DsSpace.lg, vertical: DsSpace.md),
                child: SizedBox(
                  width: double.infinity,
                  child: Html(
                    shrinkWrap: true,
                    data: html,
                    style: {
                      'body': Style(
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                        color: ds.text,
                        fontSize: FontSize(15),
                        lineHeight: const LineHeight(1.5),
                      ),
                      'h1,h2,h3,h4': Style(color: ds.textStrong),
                      'a': Style(color: ds.brandText),
                    },
                  ),
                ),
              ),
            ),
    );
  }
}

/// Friendly placeholder shown when the policy HTML coming from
/// `/api/settings` is missing or empty.
class _PolicyEmptyState extends StatelessWidget {
  const _PolicyEmptyState();

  @override
  Widget build(BuildContext context) {
    return DsEmptyState(
      icon: Icons.description_outlined,
      title: AppLocalizations.of(context)?.cmnContentComingSoon ??
          'Content coming soon',
      message: AppLocalizations.of(context)?.cmnUpdatingThisPage ??
          "We're updating this page. Please check back later.",
    );
  }
}
