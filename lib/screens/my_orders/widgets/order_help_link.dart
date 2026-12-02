import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// "Need help with this order?" row that opens the support page.
class OrderHelpLink extends StatelessWidget {
  const OrderHelpLink({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    return DsCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push(AppRoutes.supportPage),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: DsSize.tapTarget + DsSpace.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
          child: Row(
            children: [
              Icon(TablerIcons.headset, size: 22, color: ds.brandText),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: Text(
                  l10n?.needHelpWithOrder ?? 'Need help with this order?',
                  style: DsText.label(ds),
                ),
              ),
              Icon(TablerIcons.chevron_right, size: 20, color: ds.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
