import 'package:flutter/material.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';

import '../model/khata_models.dart';
import '../repo/khata_repository.dart';
import '../widgets/khata_widgets.dart';
import 'package:aasyou/utils/store_name_display.dart';

/// One store's khata as a passbook, newest entry first.
class KhataPassbookPage extends StatefulWidget {
  const KhataPassbookPage({
    super.key,
    required this.accountId,
    required this.storeName,
    this.repository,
  });

  final int accountId;
  final String storeName;
  final KhataRepository? repository;

  @override
  State<KhataPassbookPage> createState() => _KhataPassbookPageState();
}

class _KhataPassbookPageState extends State<KhataPassbookPage> {
  late final KhataRepository _repository =
      widget.repository ?? KhataRepository();
  late Future<KhataPassbook> _passbook =
      _repository.fetchPassbook(widget.accountId);

  Future<void> _reload() async {
    final next = _repository.fetchPassbook(widget.accountId);
    setState(() => _passbook = next);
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
      appBar: DsSubPageBar(
        title: widget.storeName.isNotEmpty
            ? widget.storeName.toStoreDisplayName()
            : l10n.meraKhata,
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<KhataPassbook>(
          future: _passbook,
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
            final passbook = snapshot.data!;
            final entries = passbook.entries.reversed.toList();
            final ds = context.ds;
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: DsLayout.pageInsets(context,
                  top: DsSpace.lg, bottom: DsSpace.xxl),
              children: [
                DsCard(
                  padding: const EdgeInsets.all(DsSpace.xl),
                  child: Text(
                    khataBalanceLabel(l10n, passbook.account.balance),
                    key: const ValueKey('khata-passbook-balance'),
                    style: DsText.stat(ds).copyWith(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color:
                          khataBalanceColor(context, passbook.account.balance),
                    ),
                  ),
                ),
                const SizedBox(height: DsSpace.lg),
                if (entries.isEmpty)
                  SizedBox(
                    height: 240,
                    child: DsEmptyState(
                        icon: Icons.menu_book_outlined,
                        title: l10n.khataNoEntries),
                  )
                else
                  DsCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < entries.length; i++) ...[
                          if (i > 0)
                            Divider(height: 1, thickness: 1, color: ds.divider),
                          KhataEntryTile(entry: entries[i]),
                        ],
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
