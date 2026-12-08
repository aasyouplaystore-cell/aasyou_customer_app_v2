import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';

import '../model/khata_models.dart';
import '../repo/khata_repository.dart';
import '../widgets/khata_widgets.dart';

/// Mera Khata: the udhaar every store keeps for this customer (client ask,
/// WhatsApp 2026-11-16).
class KhataPage extends StatefulWidget {
  const KhataPage({super.key, this.repository});

  final KhataRepository? repository;

  @override
  State<KhataPage> createState() => _KhataPageState();
}

class _KhataPageState extends State<KhataPage> {
  late final KhataRepository _repository =
      widget.repository ?? KhataRepository();
  late Future<KhataSummary> _summary = _repository.fetchSummary();

  Future<void> _reload() async {
    final next = _repository.fetchSummary();
    setState(() => _summary = next);
    try {
      await next;
    } catch (_) {
      // Shown by the FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return CustomScaffold(
      showViewCart: false,
      backgroundColor: context.ds.bg,
      appBar: DsSubPageBar(title: l10n.meraKhata),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<KhataSummary>(
          future: _summary,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: DsLoader());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 420,
                    child: DsEmptyState(
                        icon: Icons.error_outline, title: l10n.khataLoadFailed),
                  ),
                ],
              );
            }
            return KhataSummaryView(
              summary: snapshot.data!,
              onOpenAccount: (account) async {
                await GoRouter.of(context).push(
                  AppRoutes.khataPassbook,
                  extra: {'id': account.id, 'storeName': account.storeName},
                );
                // A payment may have been recorded meanwhile.
                if (mounted) _reload();
              },
              onVerifyMobile: () async {
                await GoRouter.of(context).push(AppRoutes.mobileVerification);
                // Verified now: the shops' khata can be shown.
                if (mounted) _reload();
              },
            );
          },
        ),
      ),
    );
  }
}
