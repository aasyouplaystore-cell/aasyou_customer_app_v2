import 'package:flutter/material.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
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
      showAppBar: true,
      title: widget.storeName.isNotEmpty
          ? widget.storeName.toStoreDisplayName()
          : l10n.meraKhata,
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<KhataPassbook>(
          future: _passbook,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const CustomCircularProgressIndicator();
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(32),
                children: [
                  const SizedBox(height: 80),
                  Text(l10n.khataLoadFailed, textAlign: TextAlign.center)
                ],
              );
            }
            final passbook = snapshot.data!;
            final entries = passbook.entries.reversed.toList();
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    khataBalanceLabel(l10n, passbook.account.balance),
                    key: const ValueKey('khata-passbook-balance'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: khataBalanceColor(
                              context, passbook.account.balance),
                        ),
                  ),
                ),
                if (entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child:
                        Text(l10n.khataNoEntries, textAlign: TextAlign.center),
                  ),
                for (final entry in entries) ...[
                  KhataEntryTile(entry: entry),
                  const Divider(height: 1),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
