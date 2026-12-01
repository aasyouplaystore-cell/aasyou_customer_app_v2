/// Store QR referral (G3, docs/STORE-QR-REFERRAL-PLAN.md).
///
/// A seller's QR code opens `https://aasyou.com/stores/{slug}/?ref=st{id}`.
/// Customers without the app go through Play with
/// `referrer=aasyou_ref%3Dst{id}%26store%3D{slug}`, which the Play Install
/// Referrer hands back as `aasyou_ref=st{id}&store={slug}`.
///
/// Everything here is pure parsing: an unknown or malformed value is ignored
/// (null), never an error, so the store page still opens.
library;

/// A store referral code: `st` followed by the numeric store id.
class StoreRef {
  const StoreRef._(this.storeId);

  /// The referring store's id.
  final int storeId;

  /// The canonical code sent to `POST user/store-referral` as `ref`.
  String get code => 'st$storeId';

  /// Longest id accepted: keeps the number well inside an int and rejects
  /// junk such as a pasted phone number with a prefix.
  static const int _maxIdDigits = 10;

  static final RegExp _pattern =
      RegExp('^st([0-9]{1,$_maxIdDigits})\$', caseSensitive: false);

  /// `st123` → store 123. Surrounding spaces are tolerated, case is not
  /// significant; anything else (missing digits, zero, letters after the
  /// number, a user referral code like `REF-AB12CD34`) is null.
  static StoreRef? tryParse(String? raw) {
    if (raw == null) return null;
    final match = _pattern.firstMatch(raw.trim());
    if (match == null) return null;
    final id = int.tryParse(match.group(1)!);
    if (id == null || id <= 0) return null;
    return StoreRef._(id);
  }

  @override
  bool operator ==(Object other) => other is StoreRef && other.storeId == storeId;

  @override
  int get hashCode => storeId.hashCode;

  @override
  String toString() => 'StoreRef($code)';
}

/// What a Play install referrer asked for: the referring store and, when the
/// link carried it, the store page to open.
class StoreReferrerTarget {
  const StoreReferrerTarget({required this.ref, this.storeSlug});

  final StoreRef ref;

  /// Null when the referrer had no usable slug (the ref still counts).
  final String? storeSlug;
}

class StoreReferralLink {
  StoreReferralLink._();

  /// Query key a store link carries its referral code under.
  static const String refParam = 'ref';

  /// Keys inside the Play install referrer string.
  static const String installRefParam = 'aasyou_ref';
  static const String installStoreParam = 'store';

  /// Anything longer is not one of our referrers.
  static const int _maxReferrerLength = 1024;

  /// Store slugs are Laravel `Str::slug` output: ASCII letters, digits,
  /// hyphens. `_` is tolerated; `/`, `.`, `%` and the rest never reach a
  /// route or an API path.
  static final RegExp _slugPattern = RegExp(r'^[A-Za-z0-9_-]{1,200}$');

  /// The referral on a store link (`/stores/{slug}/?ref=st12`), or null.
  /// Callers only ask for store links; a bad or missing `ref` is null.
  static StoreRef? refFromStoreLink(Uri uri) {
    try {
      return StoreRef.tryParse(uri.queryParameters[refParam]);
    } catch (_) {
      // Broken percent-encoding in the query: ignore the referral.
      return null;
    }
  }

  /// A cleaned store slug, or null if it is not a plausible slug.
  static String? cleanSlug(String? raw) {
    final slug = raw?.trim();
    if (slug == null || !_slugPattern.hasMatch(slug)) return null;
    return slug;
  }

  /// Parses the Play install referrer string
  /// (`aasyou_ref=st12&store=brd-super-mart`, possibly next to utm_* keys).
  /// A referrer that arrives still URL-encoded once
  /// (`aasyou_ref%3Dst12%26store%3D...`) is decoded and read again.
  /// Organic installs, other campaigns and malformed refs give null.
  static StoreReferrerTarget? parseInstallReferrer(String? raw) {
    if (raw == null) return null;
    var text = raw.trim();
    if (text.isEmpty || text.length > _maxReferrerLength) return null;

    for (var pass = 0; pass < 2; pass++) {
      final params = _splitQuery(text);
      if (params.containsKey(installRefParam)) {
        final ref = StoreRef.tryParse(params[installRefParam]);
        if (ref == null) return null;
        return StoreReferrerTarget(
          ref: ref,
          storeSlug: cleanSlug(params[installStoreParam]),
        );
      }
      final decoded = _decodeOnce(text);
      if (decoded == null || decoded == text) return null;
      text = decoded;
    }
    return null;
  }

  static Map<String, String> _splitQuery(String text) {
    try {
      return Uri.splitQueryString(text);
    } catch (_) {
      return const {};
    }
  }

  static String? _decodeOnce(String text) {
    try {
      return Uri.decodeComponent(text);
    } catch (_) {
      return null;
    }
  }
}
