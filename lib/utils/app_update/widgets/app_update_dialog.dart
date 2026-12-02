import 'dart:io';
import 'package:flutter/material.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:url_launcher/url_launcher.dart';
import '../model/update_config.dart';

class AppUpdateDialog extends StatelessWidget {
  final UpdateConfig config;
  final bool isForced;
  final VoidCallback onLater;

  const AppUpdateDialog({
    super.key,
    required this.config,
    required this.isForced,
    required this.onLater,
  });

  Future<void> _launchStore() async {
    final url = Platform.isAndroid ? config.androidStoreUrl : config.iosStoreUrl;
    if (url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      child: DsDialog(
        icon: Icons.system_update_rounded,
        tone: isForced ? DsTone.warning : DsTone.brand,
        title: config.title.isNotEmpty
            ? config.title
            : localizations.updateAvailable,
        message: config.message.isNotEmpty
            ? config.message
            : localizations.forceUpdateDialogMessage,
        actions: [
          if (!isForced)
            DsButton(
              label: localizations.doItLater,
              variant: DsButtonVariant.outline,
              onPressed: onLater,
            ),
          DsButton(
            label: localizations.update,
            onPressed: _launchStore,
          ),
        ],
      ),
    );
  }
}
