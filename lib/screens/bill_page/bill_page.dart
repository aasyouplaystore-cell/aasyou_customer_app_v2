import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:aasyou/config/constant.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/theme.dart';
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
      body = Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n?.billLoadFailed ?? 'Could not open this bill',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              TextButton(onPressed: _load, child: Text(l10n?.retry ?? 'Retry')),
            ],
          ),
        ),
      );
    } else if (bill == null || web == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: Row(
              children: [
                if (bill.storeLogo != null)
                  Padding(
                    padding: EdgeInsets.only(right: 10.w),
                    child: ClipOval(
                      child: Image.network(
                        bill.storeLogo!,
                        width: 40.r,
                        height: 40.r,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                Expanded(
                  child: Text(
                    '${l10n?.billTitle ?? 'Bill'} #${bill.orderNumber} · ₹${bill.total.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: WebViewWidget(controller: web)),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.all(12.w),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                  onPressed: () => GoRouter.of(context).push(
                    AppRoutes.nearbyStoreDetails,
                    extra: {'store-slug': bill.storeSlug, 'store-name': bill.storeName},
                  ),
                  icon: const Icon(Icons.storefront_outlined),
                  label: Text(l10n?.billOrderOnline ?? 'Order online from this shop'),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          bill?.storeName.isNotEmpty == true ? bill!.storeName.toStoreDisplayName() : (l10n?.billTitle ?? 'Bill'),
        ),
      ),
      body: body,
    );
  }
}
