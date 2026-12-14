// Scan & Go (owner's design, 15 Dec 2026): what a scanned QR / typed shop code points at, and the local
// scan history. Pure Dart, unit-tested in test/scan_and_go_test.dart.
import '../../../services/store_referral/store_referral_link.dart';

/// A shop a QR code or a typed code points at: its [slug] (opens the store page) or, for codes that carry
/// only the store's number (the shop code `AY123`, `st123`, `123`), its [storeId].
class ShopCode {
  const ShopCode._({this.slug, this.storeId});

  /// Store slug (`sharma-kirana-store`), lower case; null for id-only codes.
  final String? slug;

  /// Store id, for id-only codes (`AY123`, `st123`, `123`) and as extra info on a store QR's `?ref=st123`.
  final int? storeId;

  /// True when only the store's number is known: resolved to the store with `GET stores/by-code/AY{id}`.
  bool get isIdOnly => slug == null && storeId != null;

  /// The shop's short code (client ask 15 Dec 2026): "AY" + the store id, e.g. `AY1023`. Null without an id.
  String? get shopCode => storeId == null ? null : shopCodeFor(storeId!);

  static const String shopCodePrefix = 'AY';

  /// `AY{id}`: the canonical code sent to `GET stores/by-code/{code}`.
  static String shopCodeFor(int storeId) => '$shopCodePrefix$storeId';

  /// A typed shop code: `AY1023`, `ay 1023`, `AY-1023`, `ay_1023` (also `st-1023`); no leading zero, <= 10 digits.
  static final RegExp _shopCodePattern = RegExp(r'^(?:ay|st)[\s_-]*([1-9][0-9]{0,9})$', caseSensitive: false);

  /// Store slugs are Laravel `Str::slug` output: letters, digits, hyphens (`_` tolerated).
  static final RegExp _slugPattern = RegExp(r'^[a-z0-9][a-z0-9_-]{0,199}$');

  static const int _maxLength = 2048;

  /// Hosts whose links are ours (aasyou.com and its sub-domains).
  static bool _ourHost(String host) => host == 'aasyou.com' || host.endsWith('.aasyou.com');

  /// Reads a scanned QR value or a typed shop code; null when it is not one of ours.
  ///
  /// Accepted:
  ///   * a shop's QR / share link: `https://aasyou.com/stores/{slug}/?ref=st{id}`, `/store/{slug}`,
  ///     `?store_slug={slug}` on an aasyou.com link, `aasyou://stores?slug={slug}`;
  ///   * a plain slug (`sharma-kirana-store`; a typed "Sharma Kirana Store" becomes that slug);
  ///   * the store's number: the shop code `AY123` (any case; a space, `-` or `_` after `AY` is fine),
  ///     `st123` (the QR referral code) or `123` (id only, see [isIdOnly]).
  static ShopCode? parse(String? raw) {
    if (raw == null) return null;
    final text = raw.trim();
    if (text.isEmpty || text.length > _maxLength) return null;

    final lower = text.toLowerCase();
    final looksLikeLink = lower.contains('://') || lower.startsWith('www.') || lower.startsWith('aasyou.com');
    if (looksLikeLink) return _fromLink(lower.contains('://') ? text : 'https://$text');

    final ref = StoreRef.tryParse(text);
    if (ref != null) return ShopCode._(storeId: ref.storeId);
    final shopCode = _shopCodePattern.firstMatch(text);
    if (shopCode != null) {
      final id = int.tryParse(shopCode.group(1)!);
      return id != null && id > 0 ? ShopCode._(storeId: id) : null;
    }
    if (RegExp(r'^[0-9]+$').hasMatch(text)) {
      // Up to 10 digits: a store number. Longer: a product barcode (EAN / UPC), not a shop.
      final id = text.length <= 10 ? int.tryParse(text) : null;
      return id != null && id > 0 ? ShopCode._(storeId: id) : null;
    }
    final slug = lower.replaceAll(RegExp(r'\s+'), '-');
    return _slugPattern.hasMatch(slug) ? ShopCode._(slug: slug) : null;
  }

  static ShopCode? _fromLink(String link) {
    final uri = Uri.tryParse(link);
    if (uri == null) return null;
    final scheme = uri.scheme.toLowerCase();
    final host = uri.host.toLowerCase();
    final ours = scheme == 'aasyou' || ((scheme == 'https' || scheme == 'http') && _ourHost(host));
    if (!ours) return null;

    final ref = StoreRef.tryParse(uri.queryParameters[StoreReferralLink.refParam]);
    String? slug;
    final segments = uri.pathSegments.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    for (var i = 0; i + 1 < segments.length; i++) {
      final key = segments[i].toLowerCase();
      if (key == 'stores' || key == 'store') {
        slug = segments[i + 1];
        break;
      }
    }
    if (slug == null && (scheme == 'aasyou' && (host == 'stores' || host == 'store'))) {
      slug = uri.queryParameters['slug'];
    }
    slug ??= uri.queryParameters['store_slug'] ?? uri.queryParameters['store-slug'];

    final clean = slug?.trim().toLowerCase();
    if (clean != null && _slugPattern.hasMatch(clean)) {
      return ShopCode._(slug: clean, storeId: ref?.storeId);
    }
    // A store QR without a usable slug still names the store by its number.
    if (ref != null) return ShopCode._(storeId: ref.storeId);
    return null;
  }

  @override
  bool operator ==(Object other) => other is ShopCode && other.slug == slug && other.storeId == storeId;

  @override
  int get hashCode => Object.hash(slug, storeId);

  @override
  String toString() => 'ShopCode(slug: $slug, storeId: $storeId)';
}

/// One shop in the local scan history.
class ScanHistoryEntry {
  const ScanHistoryEntry({required this.slug, required this.name, this.logo, required this.scannedAt});

  final String slug;
  final String name;
  final String? logo;
  final DateTime scannedAt;

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'name': name,
        'logo': logo,
        'scanned_at': scannedAt.toIso8601String(),
      };

  /// Null for a malformed entry (it is dropped, never shown).
  static ScanHistoryEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final slug = json['slug'];
    final name = json['name'];
    final at = DateTime.tryParse('${json['scanned_at']}');
    if (slug is! String || slug.isEmpty || name is! String || at == null) return null;
    final logo = json['logo'];
    return ScanHistoryEntry(slug: slug, name: name, logo: logo is String ? logo : null, scannedAt: at);
  }
}

/// Most scans the history keeps.
const int kScanHistoryMax = 20;

/// [history] with [entry] on top: newest first, one row per shop (a repeat scan moves the shop up), at
/// most [max] rows.
List<ScanHistoryEntry> addToScanHistory(
  List<ScanHistoryEntry> history,
  ScanHistoryEntry entry, {
  int max = kScanHistoryMax,
}) =>
    [entry, ...history.where((e) => e.slug != entry.slug)].take(max).toList();
