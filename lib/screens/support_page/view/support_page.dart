import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:aasyou/config/settings_data_instance.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  String phoneNumber = '';
  String email = '';

  @override
  void initState() {
    // TODO: implement initState
    phoneNumber = SettingsData.instance.web?.supportNumber ?? '';
    email = SettingsData.instance.web?.supportEmail ?? '';
    super.initState();
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
    }
  }

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.lightImpact();
    ToastManager.show(
      context: context,
      message: label,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CustomScaffold(
      showViewCart: false,
      backgroundColor: context.ds.bg,
      appBar: DsSubPageBar(title: l10n.support),
      body: SingleChildScrollView(
        padding: DsLayout.pageInsets(context,
            top: DsSpace.lg, bottom: DsSpace.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // Phone Card: only when a support number is set (#172, the owner's number must not be shown).
            if (phoneNumber.trim().isNotEmpty) ...[
              _buildContactCard(
                context: context,
                icon: Icons.phone_outlined,
                title: l10n.callUs,
                subtitle: phoneNumber,
                onTap: () => _launchUrl('tel:$phoneNumber'),
                onLongPress: () => _copyToClipboard(context, phoneNumber, l10n.phoneNumberCopied),
              ),
              const SizedBox(height: DsSpace.md),
            ],

            // Email Card
            _buildContactCard(
              context: context,
              icon: Icons.email_outlined,
              title: l10n.emailUs,
              subtitle: email,
              onTap: () => _launchUrl(
                  'mailto:$email?subject=${Uri.encodeComponent(l10n.cmnSupportRequestSubject)}'),
              onLongPress: () => _copyToClipboard(context, email, l10n.emailCopied),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required VoidCallback onLongPress,
  }) {
    final ds = context.ds;
    return GestureDetector(
      onLongPress: onLongPress,
      child: DsCard(
        onTap: onTap,
        semanticLabel: '$title, $subtitle',
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
              child: Icon(icon, color: ds.onBrandSoft, size: 24),
            ),
            const SizedBox(width: DsSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: DsText.cardTitle(ds)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: DsText.subtitle(ds)),
                ],
              ),
            ),
            const SizedBox(width: DsSpace.sm),
            Icon(Icons.chevron_right_rounded, color: ds.textMuted),
          ],
        ),
      ),
    );
  }
}
