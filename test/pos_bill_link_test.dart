import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/screens/bill_page/bill_page.dart';

void main() {
  const id = '123e4567-e89b-12d3-a456-426614174000';

  group('PosBill.uuidFromLink', () {
    test('reads the id from the shared link, with or without the trailing slash', () {
      expect(PosBill.uuidFromLink(Uri.parse('https://aasyou.com/bill/$id/')), id);
      expect(PosBill.uuidFromLink(Uri.parse('https://aasyou.com/bill/$id')), id);
      expect(PosBill.uuidFromLink(Uri.parse('https://aasyou.com/BILL/$id/?utm=wa')), id);
    });

    test('ignores links that are not a bill', () {
      expect(PosBill.uuidFromLink(Uri.parse('https://aasyou.com/bill/')), isNull);
      expect(PosBill.uuidFromLink(Uri.parse('https://aasyou.com/bill/12345/')), isNull);
      expect(PosBill.uuidFromLink(Uri.parse('https://aasyou.com/stores/bill/')), isNull);
      expect(PosBill.uuidFromLink(Uri.parse('https://aasyou.com/stores/$id/')), isNull);
      expect(PosBill.uuidFromLink(Uri.parse('https://aasyou.com/products/rice/')), isNull);
    });
  });

  group('PosBill.fromResponse', () {
    Map<String, dynamic> payload({Object? logo = 'https://cdn.example/logo.png', String html = '<html></html>'}) => {
          'success': true,
          'data': {
            'order_number': 3046,
            'total': 425.5,
            'store': {'name': 'Test Store', 'slug': 'test-store', 'logo': logo},
            'html': html,
          },
        };

    test('parses the public bill payload', () {
      final bill = PosBill.fromResponse(payload())!;
      expect(bill.orderNumber, 3046);
      expect(bill.total, 425.5);
      expect(bill.storeName, 'Test Store');
      expect(bill.storeSlug, 'test-store');
      expect(bill.storeLogo, 'https://cdn.example/logo.png');
      expect(bill.html, '<html></html>');
    });

    test('a missing or empty logo is null', () {
      expect(PosBill.fromResponse(payload(logo: null))!.storeLogo, isNull);
      expect(PosBill.fromResponse(payload(logo: ''))!.storeLogo, isNull);
    });

    test('anything that is not a bill gives null', () {
      expect(PosBill.fromResponse(null), isNull);
      expect(PosBill.fromResponse('oops'), isNull);
      expect(PosBill.fromResponse({'success': false, 'data': null}), isNull);
      expect(PosBill.fromResponse(payload(html: '')), isNull);
    });
  });

  group('PosBill.forPhone', () {
    test('adds the device-width viewport and drops the auto print', () {
      const receipt = '<!DOCTYPE html><html><head><meta charset="UTF-8"><style>.receipt{width:80mm}</style></head>'
          '<body onload="window.print();"><div class="receipt">Bill</div></body></html>';
      final html = PosBill.forPhone(receipt);
      expect(html, contains('<meta name="viewport" content="width=device-width, initial-scale=1">'));
      expect(html.indexOf('name="viewport"'), lessThan(html.indexOf('</head>')));
      // The centring rule comes after the receipt's own styles so it wins.
      expect(html.indexOf('.receipt{margin:0 auto;}'), greaterThan(html.indexOf('.receipt{width:80mm}')));
      expect(html, isNot(contains('window.print')));
      expect(html, contains('<body><div class="receipt">Bill</div>'));
    });

    test('still works when the html has no head', () {
      final html = PosBill.forPhone('<div class="receipt">Bill</div>');
      expect(html, startsWith('<meta name="viewport"'));
      expect(html, endsWith('<div class="receipt">Bill</div>'));
    });
  });
}
