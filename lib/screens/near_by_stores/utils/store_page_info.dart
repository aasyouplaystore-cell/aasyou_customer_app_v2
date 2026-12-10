// Pure helpers behind the store page header and category tabs (customer redesign, Dec 2026 - the client's
// "dukan" mockup). Everything here reads only what the store / listing APIs already send; nothing is made up:
// no number -> no WhatsApp, no plain daily hours -> no "Closes at", no categories -> no categories line.
import 'package:flutter/material.dart' show TimeOfDay;

import '../../product_listing_page/bloc/product_listing/product_listing_bloc.dart';
import '../../product_listing_page/model/product_listing_type.dart';

/// The wa.me number for a store's `contact_number`, or null when it cannot be a WhatsApp number.
///
/// wa.me wants the full international number, digits only. Indian numbers arrive as `9829012345`,
/// `09829012345`, `+91 98290 12345`, `0091…` or `919829012345`; they must be mobiles (start 6-9). Other
/// countries are accepted only when written with a leading `+` (8-15 digits).
String? storeWhatsAppNumber(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  var digits = trimmed.replaceAll(RegExp(r'\D'), '');
  final international = trimmed.startsWith('+') || digits.startsWith('00');
  if (digits.startsWith('00')) digits = digits.substring(2);
  final indianMobile = RegExp(r'^[6-9]\d{9}$');
  if (!international) {
    if (digits.length == 11 && digits.startsWith('0')) digits = digits.substring(1);
    if (indianMobile.hasMatch(digits)) return '91$digits';
  }
  if (digits.length == 12 && digits.startsWith('91')) {
    return indianMobile.hasMatch(digits.substring(2)) ? digits : null;
  }
  if (international && digits.length >= 8 && digits.length <= 15 && !digits.startsWith('0')) return digits;
  return null;
}

const String _clock = r'(\d{1,2})(?:\s*[:.]\s*(\d{2}))?\s*([ap])?\.?\s*(m)?\.?';
final RegExp _dailyRange = RegExp(
  '^\\s*$_clock\\s*(?:-|–|—|to)\\s*$_clock\\s*\$',
  caseSensitive: false,
);

/// The closing time in a store's free-text `timing` ("8:00 AM - 10:00 PM", "9am-9pm", "09:00 to 21:00"), or
/// null when the text is not ONE plain daily range: weekdays ("Mon-Sat 9am-6pm"), two shifts, "24 hours",
/// an hour without am/pm or minutes ("9-9"), or nothing at all. Sellers type this field freely
/// (StoreStoreConfigurationRequest: required|string), so anything unclear is left as the seller wrote it.
TimeOfDay? storeClosingTime(String? timing) {
  if (timing == null) return null;
  final m = _dailyRange.firstMatch(timing);
  if (m == null) return null;
  final open = _toTime(m.group(1), m.group(2), m.group(3), m.group(4));
  final close = _toTime(m.group(5), m.group(6), m.group(7), m.group(8));
  if (open == null || close == null) return null;
  return close;
}

/// A time the API sends as "HH:MM" (24 h, store-local: status.opens_at / closes_at), or null.
TimeOfDay? storeApiTime(String? hhmm) {
  final m = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(hhmm?.trim() ?? '');
  if (m == null) return null;
  return TimeOfDay(hour: int.parse(m.group(1)!), minute: int.parse(m.group(2)!));
}

TimeOfDay? _toTime(String? hourText, String? minuteText, String? ap, String? m) {
  final hour = int.tryParse(hourText ?? '');
  final minute = minuteText == null ? 0 : int.tryParse(minuteText);
  if (hour == null || minute == null || minute > 59) return null;
  if (ap == null) {
    // 24-hour clock: needs the minutes ("21:00"); "9" alone could be morning or night.
    if (m != null || minuteText == null || hour > 23) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }
  if (m == null || hour < 1 || hour > 12) return null;
  final pm = ap.toLowerCase() == 'p';
  return TimeOfDay(hour: (hour % 12) + (pm ? 12 : 0), minute: minute);
}

/// "Atta, Rice & Dal · Dairy & Bread · Masala & Salt": the first [max] distinct category titles of a store,
/// in the order the server sends them. Empty when there are none.
String storeCategoriesLine(Iterable<String?> titles, {int max = 3}) {
  final seen = <String>{};
  for (final t in titles) {
    final title = t?.trim() ?? '';
    if (title.isNotEmpty) seen.add(title);
    if (seen.length == max) break;
  }
  return seen.join(' · ');
}

/// The verified tick: the store's `verification_status` is `approved` (StoreVerificationStatusEnum).
bool isStoreVerified(String? verificationStatus) => verificationStatus?.trim().toLowerCase() == 'approved';

/// The tab a horizontal swipe on the products lands on: the next ([next]) or previous one, never past either
/// end. `-1` (several categories picked in the filter sheet, no tab underlined) moves from "All products".
int storeSwipeTarget(int current, int tabCount, {required bool next}) {
  if (tabCount <= 0) return 0;
  final from = current < 0 ? 0 : current;
  return (from + (next ? 1 : -1)).clamp(0, tabCount - 1);
}

/// The listing request for one category tab of a store: [categorySlug] null = "All products". Brand and
/// attribute filters picked in the filter sheet stay applied. Always names the store, so the zone-wide product
/// endpoint returns only this shop's products.
FetchFilteredListingProducts storeCategoryFilterEvent({
  required String storeSlug,
  String? categorySlug,
  List<String> brandSlugs = const [],
  List<int> attributeIds = const [],
}) {
  return FetchFilteredListingProducts(
    type: ProductListingType.store,
    identifier: storeSlug,
    storeSlug: storeSlug,
    categorySlugs: [if (categorySlug != null && categorySlug.isNotEmpty) categorySlug],
    brandSlugs: List.of(brandSlugs),
    attributeIds: List.of(attributeIds),
  );
}
