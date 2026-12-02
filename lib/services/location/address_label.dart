import 'package:geocoding/geocoding.dart';

import '../../model/user_location/user_location_model.dart';

/// Builds human-readable location names (Blinkit / Zepto / Swiggy style:
/// bold area name + one grey address line) and keeps raw coordinates,
/// Google Plus Codes ("5Q8G+X3") and placeholder text out of them.
class AddressLabel {
  AddressLabel._();

  // Google Plus Code, full ("7JVW5Q8G+X3") or short ("5Q8G+X3").
  static final RegExp _plusCode = RegExp(
    r'^[23456789CFGHJMPQRVWX]{2,8}\+[23456789CFGHJMPQRVWX]{0,3}$',
    caseSensitive: false,
  );

  // A bare number or a "lat, lng"-like token.
  static final RegExp _numeric = RegExp(r'^[-+]?\d+(\.\d+)?$');

  // Old fallback text that embedded coordinates ("Sample Address, 27.1, 75.7").
  static final RegExp _placeholder =
      RegExp(r'^(sample address|नमूना पता)$', caseSensitive: false);

  // A run of digits with optional +, spaces or hyphens ("+91 97995-69238"); a phone number when it holds
  // 10+ digits (mobile, or landline with STD code). Shorter runs are house numbers / pincodes ("12 302001").
  static final RegExp _digitRun = RegExp(r'\+?\d[\d\s\-]{6,}\d');

  static bool _isPhoneRun(String run) =>
      run.replaceAll(RegExp(r'\D'), '').length >= 10;

  /// True when [text] holds a phone number. A saved address's first line is free text that some
  /// customers fill with a contact number; it must never become the place name in a header.
  static bool hasPhoneNumber(String? text) =>
      _digitRun.allMatches(text ?? '').any((m) => _isPhoneRun(m[0]!));

  /// [text] without phone numbers ("9799569238 Shanti Nagar" -> "Shanti Nagar"); text without one is
  /// returned unchanged.
  static String stripPhoneNumbers(String text) {
    if (!hasPhoneNumber(text)) return text;
    return text
        .replaceAllMapped(_digitRun, (m) => _isPhoneRun(m[0]!) ? ' ' : m[0]!)
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^[\s\-/:;.]+|[\s\-/:;.]+$'), '')
        .trim();
  }

  /// True when [token] is not a place name a customer would recognise.
  static bool isJunkToken(String? token) {
    final t = (token ?? '').trim();
    if (t.isEmpty) return true;
    if (_plusCode.hasMatch(t)) return true;
    if (_numeric.hasMatch(t)) return true;
    if (_placeholder.hasMatch(t)) return true;
    // "9799569238 9829012345" or "+91 97995 69238": junk once the numbers go.
    if (hasPhoneNumber(t)) {
      final rest = stripPhoneNumbers(t);
      return rest.isEmpty || isJunkToken(rest);
    }
    // A token like "5Q8G+X3 Chomu": keep only if something real remains.
    if (t.contains('+')) {
      final rest = t
          .split(RegExp(r'\s+'))
          .where((w) => !_plusCode.hasMatch(w))
          .join(' ')
          .trim();
      return rest.isEmpty;
    }
    return false;
  }

  /// Removes plus code words and phone numbers from a token ("5Q8G+X3 Chomu" -> "Chomu").
  static String _stripPlusCodeWords(String token) => stripPhoneNumbers(token
      .split(RegExp(r'\s+'))
      .where((w) => !_plusCode.hasMatch(w))
      .join(' ')
      .trim());

  /// Splits an address on commas, drops junk tokens and duplicates.
  static List<String> cleanTokens(String? address) {
    final seen = <String>{};
    final out = <String>[];
    for (final raw in (address ?? '').split(',')) {
      if (isJunkToken(raw)) continue;
      final t = _stripPlusCodeWords(raw.trim());
      if (t.isEmpty) continue;
      if (seen.add(t.toLowerCase())) out.add(t);
    }
    return out;
  }

  static String cleanAddress(String? address) => cleanTokens(address).join(', ');

  static String _clean(String? s) =>
      isJunkToken(s) ? '' : _stripPlusCodeWords(s!.trim());

  /// Picks the placemark with the most useful names (the first one is often
  /// just a plus code with no locality).
  static Placemark best(List<Placemark> placemarks) {
    if (placemarks.isEmpty) return const Placemark();
    int score(Placemark p) =>
        (_clean(p.subLocality).isNotEmpty ? 4 : 0) +
        (_clean(p.locality).isNotEmpty ? 2 : 0) +
        (_clean(p.thoroughfare).isNotEmpty || _clean(p.street).isNotEmpty
            ? 1
            : 0);
    var bestP = placemarks.first;
    var bestScore = score(bestP);
    for (final p in placemarks.skip(1)) {
      final s = score(p);
      if (s > bestScore) {
        bestP = p;
        bestScore = s;
      }
    }
    return bestP;
  }

  /// Short area name for the bold header line.
  static String areaOf(Placemark p) {
    for (final c in [
      p.subLocality,
      p.thoroughfare,
      p.street,
      p.name,
      p.locality,
      p.subAdministrativeArea,
    ]) {
      final v = _clean(c);
      if (v.isNotEmpty) return v;
    }
    return '';
  }

  /// One-line address ("Street, Area, City, State") without plus codes.
  static String fullAddressOf(Placemark p) => cleanAddress([
        p.street,
        p.thoroughfare,
        p.subLocality,
        p.locality,
        p.administrativeArea,
      ].where((e) => e != null && e.isNotEmpty).join(', '));

  /// Header title + subtitle for a stored location.
  /// Title: area, else first readable part of the address, else city.
  /// Subtitle: the cleaned address without repeating the title.
  static ({String title, String subtitle}) forHeader(UserLocation? loc) {
    if (loc == null) return (title: '', subtitle: '');
    final tokens = cleanTokens(loc.fullAddress);
    var title = _clean(loc.area);
    if (title.isEmpty && tokens.isNotEmpty) title = tokens.first;
    if (title.isEmpty) title = _clean(loc.city);
    if (title.isEmpty) title = _clean(loc.state);

    var rest = tokens
        .where((t) => t.toLowerCase() != title.toLowerCase())
        .toList();
    if (rest.isEmpty) {
      rest = [loc.city, loc.state]
          .map(_clean)
          .where((t) => t.isNotEmpty && t.toLowerCase() != title.toLowerCase())
          .toList();
    }
    return (title: title, subtitle: rest.join(', '));
  }

  /// True when the stored location has no readable name at all, so the
  /// header should try geocoding again.
  static bool needsName(UserLocation? loc) =>
      loc != null && forHeader(loc).title.isEmpty;
}
