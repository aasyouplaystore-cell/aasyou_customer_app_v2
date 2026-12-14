import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../../router/app_routes.dart';
import '../../../utils/store_name_display.dart';
import '../model/shop_code.dart';
import '../repo/scan_and_go_repo.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Scan & Go's "Scan History": the shops opened by a QR scan or a typed code on this device, newest
/// first ([ScanHistoryStore]). A tap opens the shop again.
class ScanHistoryPage extends StatefulWidget {
  const ScanHistoryPage({super.key, this.load = ScanHistoryStore.load, this.clear = ScanHistoryStore.clear});

  final Future<List<ScanHistoryEntry>> Function() load;
  final Future<void> Function() clear;

  @override
  State<ScanHistoryPage> createState() => _ScanHistoryPageState();
}

class _ScanHistoryPageState extends State<ScanHistoryPage> {
  List<ScanHistoryEntry>? _entries;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final entries = await widget.load();
    if (mounted) setState(() => _entries = entries);
  }

  Future<void> _clear() async {
    await widget.clear();
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final entries = _entries;
    return Scaffold(
      backgroundColor: ds.bg,
      appBar: DsSubPageBar(
        title: l10n?.scanGoHistory ?? 'Scan History',
        actions: [
          if (entries != null && entries.isNotEmpty)
            IconButton(
              tooltip: l10n?.scanGoClearHistory ?? 'Clear history',
              onPressed: _clear,
              icon: Icon(TablerIcons.trash, color: ds.textStrong),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: entries == null
            ? const Center(child: DsLoader())
            : entries.isEmpty
                ? DsEmptyState(
                    icon: TablerIcons.history,
                    title: l10n?.scanGoHistoryEmpty ?? 'No scans yet',
                    message:
                        l10n?.scanGoHistoryEmptySub ?? 'Shops you scan or open with a code show up here.',
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: DsSize.maxContentWidth),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(DsSpace.lg),
                        itemCount: entries.length,
                        separatorBuilder: (_, __) => const SizedBox(height: DsSpace.sm),
                        itemBuilder: (context, i) => _HistoryTile(entry: entries[i]),
                      ),
                    ),
                  ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.entry});

  final ScanHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    String when;
    try {
      when = DateFormat('d MMM, h:mm a', locale).format(entry.scannedAt);
    } catch (_) {
      when = DateFormat('d MMM, h:mm a').format(entry.scannedAt);
    }
    final name = entry.name.toStoreDisplayName();
    void open() => GoRouter.of(context).push(
          AppRoutes.nearbyStoreDetails,
          extra: {'store-slug': entry.slug, 'store-name': entry.name},
        );
    return DsCard(
      padding: const EdgeInsets.all(DsSpace.md),
      onTap: open,
      semanticLabel: name,
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: DsNetImage(
              path: entry.logo ?? '',
              fallbackText: entry.name,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.cardTitle(ds)),
                const SizedBox(height: 2),
                Text(l10n?.scanGoScannedOn(when) ?? 'Scanned $when',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.caption(ds)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: ds.textMuted),
        ],
      ),
    );
  }
}
