import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:aasyou/config/constant.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/utils/store_name_display.dart';

/// A counter (POS) bill a shop shared on WhatsApp (#76, client 2026-11-19: the
/// link `aasyou.com/bill/<uuid>/` should open in the app when it is installed).
class PosBill {
  const PosBill({
    required this.orderNumber,
    required this.total,
    required this.storeName,
    required this.storeSlug,
    required this.html,
    this.storeLogo,
  });

  final int orderNumber;
  final double total;
  final String storeName;
  final String storeSlug;
  final String? storeLogo;
  final String html;

  static final RegExp _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  /// Parses GET /api/bills/{uuid}; null when the payload is not a bill.
  static PosBill? fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return null;
    final store = data['store'] is Map ? data['store'] as Map : const {};
    final html = data['html']?.toString() ?? '';
    final slug = store['slug']?.toString() ?? '';
    if (html.isEmpty || slug.isEmpty) return null;
    final logo = store['logo']?.toString();
    return PosBill(
      orderNumber: int.tryParse('${data['order_number']}') ?? 0,
      total: double.tryParse('${data['total']}') ?? 0,
      storeName: store['name']?.toString() ?? '',
      storeSlug: slug,
      storeLogo: (logo == null || logo.isEmpty) ? null : logo,
      html: html,
    );
  }

  /// The bill id in an `aasyou.com/bill/<uuid>/` link, or null for other links.
  static String? uuidFromLink(Uri uri) {
    final segments = uri.pathSegments.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (segments.length < 2 || segments.first.toLowerCase() != 'bill') return null;
    final id = segments[1];
    return _uuid.hasMatch(id) ? id : null;
  }

  /// The receipt is the 80mm page the shop prints: it has no viewport tag, so a
  /// phone WebView would lay it out 980px wide and shrink it to a sliver. Give it
  /// the device width, centre it, and drop the auto-print hook.
  static String forPhone(String html) {
    const head = '<meta name="viewport" content="width=device-width, initial-scale=1">'
        '<style>.receipt{margin:0 auto;}</style>';
    final cleaned = html.replaceAll(RegExp(r'''\sonload=(["'])window\.print\(\);?\1'''), '');
    final at = cleaned.indexOf(RegExp('</head>', caseSensitive: false));
    return at == -1 ? head + cleaned : cleaned.substring(0, at) + head + cleaned.substring(at);
  }
}

class PosBillPage extends StatefulWidget {
  const PosBillPage({super.key, required this.uuid});

  final String uuid;

  @override
  State<PosBillPage> createState() => _PosBillPageState();
}

class _PosBillPageState extends State<PosBillPage> {
  PosBill? _bill;
  bool _failed = false;
  WebViewController? _web;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _failed = false;
      _bill = null;
      _web = null;
    });
    PosBill? bill;
    try {
      final response = await AppHelpers.apiBaseHelper
          .getAPICall('${AppConstant.baseUrl}bills/${widget.uuid}', {});
      bill = PosBill.fromResponse(response?.data);
    } catch (_) {
      bill = null;
    }
    if (!mounted) return;
    if (bill == null) {
      setState(() => _failed = true);
      return;
    }
    // JavaScript stays off: the receipt is static and must never run scripts.
    final web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.disabled)
      ..setBackgroundColor(Colors.white)
      ..loadHtmlString(PosBill.forPhone(bill.html));
    setState(() {
      _bill = bill;
      _web = web;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bill = _bill;
    final web = _web;

    Widget body;
    if (_failed) {
      body = DsEmptyState(
        icon: Icons.receipt_long_outlined,
        title: l10n?.billLoadFailed ?? 'Could not open this bill',
        actionLabel: l10n?.retry ?? 'Retry',
        onAction: _load,
      );
    } else if (bill == null || web == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final ds = context.ds;
      body = Column(
        children: [
          // Receipt summary card: shop picture, "Bill #id" and the total.
          Padding(
            padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.sm),
            child: DsCard(
              child: Row(
                children: [
                  DsNetImage(
                    path: bill.storeLogo,
                    fallbackText: bill.storeName,
                    width: 44,
                    height: 44,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  const SizedBox(width: DsSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${l10n?.billTitle ?? 'Bill'} #${bill.orderNumber}', style: DsText.subtitle(ds)),
                        Text(
                          DsAmountText.format(bill.total, showSign: false),
                          style: DsText.stat(ds),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // The receipt itself is the shop's own printed page (white paper), so it sits on a white sheet.
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: DsRadius.cardAll,
                border: Border.all(color: ds.divider),
              ),
              child: WebViewWidget(controller: web),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(DsSpace.lg),
              child: DsButton(
                icon: Icons.storefront_outlined,
                label: l10n?.billOrderOnline ?? 'Order online from this shop',
                onPressed: () => GoRouter.of(context).push(
                  AppRoutes.nearbyStoreDetails,
                  extra: {'store-slug': bill.storeSlug, 'store-name': bill.storeName},
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: context.ds.bg,
      appBar: AppBar(
        title: Text(
          bill?.storeName.isNotEmpty == true ? bill!.storeName.toStoreDisplayName() : (l10n?.billTitle ?? 'Bill'),
        ),
      ),
      body: DsContent(
  maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
  child: body,
),
    );
  }
}
