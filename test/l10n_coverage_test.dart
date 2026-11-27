import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// #140 — the app ships exactly three languages: English (template),
/// Hindi (Devanagari) and Hinglish (hi_Latn). Every key must exist in all
/// three, with the same placeholders, and the English text must be plain
/// English (the client: "hindi ko english me nahi likhna").
void main() {
  Map<String, dynamic> readArb(String name) {
    final file = File('lib/l10n/$name');
    if (!file.existsSync()) throw StateError('$name is missing');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }

  Set<String> messageKeys(Map<String, dynamic> arb) =>
      arb.keys.where((k) => !k.startsWith('@')).toSet();

  // Placeholder names as gen-l10n sees them: `{name}` or `{count, plural, ...}`.
  final placeholderRe = RegExp(r'\{\s*([A-Za-z_]\w*)\s*(?=[},])');
  Set<String> placeholdersOf(String message) =>
      placeholderRe.allMatches(message).map((m) => m.group(1)!).toSet();

  final pluralRe = RegExp(r'\{\s*\w+\s*,\s*(plural|select)\s*,');

  final en = readArb('app_en.arb');
  final hi = readArb('app_hi.arb');
  final hinglish = readArb('app_hi_Latn.arb');
  final enKeys = messageKeys(en);

  test('only English, Hindi and Hinglish ARB files ship', () {
    final arbs = Directory('lib/l10n')
        .listSync()
        .map((e) => e.uri.pathSegments.last)
        .where((n) => n.endsWith('.arb'))
        .toSet();
    expect(arbs, {'app_en.arb', 'app_hi.arb', 'app_hi_Latn.arb'});
    expect(hi['@@locale'], 'hi');
    expect(hinglish['@@locale'], 'hi_Latn');
  });

  test('Hindi and Hinglish have exactly the template keys', () {
    expect(enKeys.length, greaterThan(1000));
    for (final entry in {'hi': hi, 'hi_Latn': hinglish}.entries) {
      final keys = messageKeys(entry.value);
      expect(enKeys.difference(keys), isEmpty,
          reason: '${entry.key} is missing keys');
      expect(keys.difference(enKeys), isEmpty,
          reason: '${entry.key} has keys the template does not');
    }
  });

  test('every value is filled in and placeholders / plurals match English', () {
    for (final key in enKeys) {
      final source = en[key] as String;
      for (final entry in {'hi': hi, 'hi_Latn': hinglish}.entries) {
        final value = entry.value[key] as String;
        expect(value.trim(), isNotEmpty, reason: '${entry.key} $key is empty');
        expect(placeholdersOf(value), placeholdersOf(source),
            reason: '${entry.key} $key placeholders differ from en');
        expect(pluralRe.hasMatch(value), pluralRe.hasMatch(source),
            reason: '${entry.key} $key plural/select form differs from en');
      }
    }
  });

  test('Hindi is written in Devanagari', () {
    final devanagari = RegExp(r'[ऀ-ॿ]');
    final latinOnly = <String>[];
    for (final key in enKeys) {
      final value = hi[key] as String;
      // Strip placeholders, brand/tech words and symbols that stay in Latin.
      final text = value
          .replaceAll(placeholderRe, '')
          .replaceAll(RegExp(r'\b(AasYou|OTP|UPI|GST|GSTIN|PDF|JPG|PNG|DOCX|Word|ID|km|MB|HTTP|HTML|RBI|Google|Apple|Truecaller|Razorpay|Stripe|Paystack|SMS|URL)\b'), '')
          .replaceAll(RegExp(r'[^A-Za-zऀ-ॿ]'), '');
      if (text.isNotEmpty && !devanagari.hasMatch(text)) latinOnly.add(key);
    }
    expect(latinOnly, isEmpty, reason: 'Hindi values written only in Latin letters');
  });

  test('English has no Roman Hindi', () {
    const romanHindi = [
      'karo', 'karein', 'kare', 'karen', 'karke', 'kijiye', 'hai', 'hain',
      'nahi', 'nahin', 'pehle', 'baaki', 'baki', 'diya', 'diye', 'bhejo',
      'bheja', 'mangwao', 'aapka', 'aapke', 'aapki', 'apna', 'mein', 'liye',
      'raha', 'rahe', 'rahi', 'gaya', 'gayi', 'hua', 'dena', 'lagbhag',
      'dobara', 'abhi', 'sirf', 'aur', 'udhaar', 'mera', 'meri', 'mere',
      'wala', 'wali', 'kuch', 'thoda', 'thodi', 'dekho', 'dekhiye', 'daalo',
      'chuno', 'dhoondh', 'raste', 'jayega', 'milega', 'chahiye', 'bilkul',
    ];
    final wordRe = RegExp('\\b(${romanHindi.join('|')})\\b', caseSensitive: false);
    final offenders = <String, String>{};
    for (final key in enKeys) {
      final value = en[key] as String;
      if (wordRe.hasMatch(value)) offenders[key] = value;
    }
    expect(offenders, isEmpty, reason: 'English values with Roman Hindi');
  });
}
