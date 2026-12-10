// Canned API responses for the B5 shots (account, wallet, payment, promo codes, refer, khata,
// notifications, order transactions). Registered from `registerShotFixtures` (one line); later
// registrations win, so these refine the defaults in fixtures.dart.
import '../support/shot_http.dart';
import 'fixtures_catalog.dart';

Map<String, Object?> _ok(Object? data, [String message = 'Data retrieved successfully']) =>
    {'success': true, 'message': message, 'data': data};

Map<String, Object?> _page(List<Object?> rows, {int perPage = 15}) => {
      'current_page': 1,
      'data': rows,
      'last_page': 1,
      'per_page': perPage,
      'total': rows.length,
      'next_page_url': null,
    };

/// Wallet history: deposit / payment / refund, like WalletTransactionTypeEnum on the backend.
Map<String, Object?> _walletTransactionsJson() => _ok(_page([
      for (final (i, (type, amount, desc, at, order, method)) in const <(String, String, String, String, int?, String)>[
        ('deposit', '500.00', 'Wallet recharge via UPI', '2026-12-01T19:02:00.000000Z', null, 'razorpay'),
        ('payment', '312.00', 'Paid for order #30411', '2026-11-28T11:05:00.000000Z', 30411, 'wallet'),
        ('refund', '12.00', 'Refund for order #30390', '2026-11-26T21:10:00.000000Z', 30390, 'wallet'),
        ('deposit', '50.00', 'Referral bonus: Anjali joined', '2026-11-22T10:00:00.000000Z', null, 'wallet'),
        ('payment', '1450.00', 'Paid for order #30298', '2026-11-18T16:30:00.000000Z', 30298, 'wallet'),
        ('deposit', '2000.00', 'Wallet recharge via card', '2026-11-15T09:30:00.000000Z', null, 'razorpay'),
      ].indexed)
        {
          'id': 2100 + i,
          'wallet_id': 61,
          'user_id': kShotUserId,
          'order_id': order,
          'store_id': null,
          'transaction_type': type,
          'payment_method': method,
          'amount': amount,
          'currency_code': 'INR',
          'status': i == 4 ? 'pending' : 'completed',
          'transaction_reference': 'TXN${88123400 + i}',
          'description': desc,
          'created_at': at,
          'updated_at': at,
        },
    ], perPage: 10));

Map<String, Object?> _orderTransactionsJson() => _ok(_page([
      for (final (i, (orderId, amount, method, status, at)) in const <(int, String, String, String, String)>[
        (30512, '695.00', 'cod', 'pending', '2026-12-02T09:10:00.000000Z'),
        (30488, '1184.00', 'razorpay', 'completed', '2026-12-01T18:32:00.000000Z'),
        (30411, '312.00', 'wallet', 'completed', '2026-11-28T11:05:00.000000Z'),
        (30390, '249.00', 'razorpay', 'failed', '2026-11-26T20:40:00.000000Z'),
      ].indexed)
        {
          'id': 900 + i,
          'uuid': 'a1b2c3d4-$i',
          'order_id': orderId,
          'user_id': kShotUserId,
          'transaction_id': method == 'cod' ? null : 'pay_Q${7100 + i}xK2mNf',
          'amount': amount,
          'currency': 'INR',
          'payment_method': method,
          'payment_status': status,
          'message': null,
          'payment_details': null,
          'created_at': at,
          'updated_at': at,
        },
    ], perPage: 10));

Map<String, Object?> _referJson() => _ok({
      'referral_code': 'PRIYA4821',
      'friends_code': '',
      'total_referrals': 3,
      'total_earned': 150,
      'pending_earnings': 50,
      'program': {
        'status': true,
        'referrer_bonus_method': 'fixed',
        'referrer_bonus_value': '50',
        'referrer_bonus_max_cap': '50',
        'referee_bonus_method': 'fixed',
        'referee_bonus_value': '25',
        'referee_bonus_max_cap': '25',
        'minimum_order_amount': '199',
        'max_times_bonus': '5',
      },
    });

Map<String, Object?> _khataSummaryJson() => _ok({
      'mobile_verified': true,
      'total_balance': 1372.88,
      'total_advance': 200,
      'accounts': [
        {
          'id': 1,
          'store_name': 'Sharma Kirana Store',
          'store_phone': '9829000001',
          'balance': 1172.88,
          'updated_at': '2026-12-01T18:00:00.000000Z'
        },
        {
          'id': 2,
          'store_name': 'Gupta General Store',
          'store_phone': '9829000002',
          'balance': 200,
          'updated_at': '2026-11-27T12:00:00.000000Z'
        },
        {
          'id': 3,
          'store_name': 'Fresh Dairy Point',
          'store_phone': '9829000003',
          'balance': -200,
          'updated_at': '2026-11-20T09:00:00.000000Z'
        },
      ],
    });

Map<String, Object?> _khataPassbookJson() => _ok({
      'account': {'id': 1, 'store_name': 'Sharma Kirana Store', 'store_phone': '9829000001', 'balance': 1172.88},
      'entries': [
        {
          'id': 11,
          'type': 'opening_balance',
          'amount': 500,
          'balance_after': 500,
          'created_at': '2026-11-01T10:00:00.000000Z'
        },
        {
          'id': 12,
          'type': 'sale',
          'amount': 872.88,
          'balance_after': 1372.88,
          'order_id': 30388,
          'items': [
            {'title': 'Aashirvaad Shudh Chakki Atta 5 kg', 'quantity': 1},
            {'title': 'Fortune Sunflower Refined Oil 1 L', 'quantity': 2},
          ],
          'created_at': '2026-11-20T18:20:00.000000Z',
        },
        {
          'id': 13,
          'type': 'payment',
          'amount': -200,
          'balance_after': 1172.88,
          'note': 'Cash at the shop',
          'created_at': '2026-12-01T18:00:00.000000Z'
        },
      ],
    });

Map<String, Object?> _notificationsJson() {
  Map<String, Object?> n(String id, String type, String title, String message, bool read, String at) => {
        'id': id,
        'user_id': kShotUserId,
        'store_id': null,
        'order_id': null,
        'type': type,
        'sent_to': 'customer',
        'title': title,
        'message': message,
        'is_read': read,
        'metadata': null,
        'created_at': at,
        'updated_at': at,
      };
  final now = DateTime.now().toUtc();
  String ago(Duration d) => now.subtract(d).toIso8601String();
  return _ok({
    'notifications': [
      n('n-1', 'order_update', 'Order out for delivery', 'Your order from Sharma Kirana Store is on the way.', false,
          ago(const Duration(minutes: 18))),
      n('n-2', 'offer', 'Weekend offer', 'Flat ₹50 off on orders above ₹499. Use code KIRANA50.', false,
          ago(const Duration(hours: 5))),
      n('n-3', 'wallet_transaction', '₹500 added to your wallet', 'Your wallet recharge was successful.', true,
          ago(const Duration(days: 1))),
      n('n-4', 'return_order_update', 'Return request approved', 'We will pick up your item tomorrow.', true,
          ago(const Duration(days: 3))),
      n('n-5', 'general', 'Welcome to AasYou', 'Order groceries from stores near you.', true,
          ago(const Duration(days: 12))),
    ],
    'unread_count': 2,
    'pagination': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 5},
  });
}

Map<String, Object?> _promosJson() => _ok([
      {
        'id': 41,
        'code': 'KIRANA50',
        'description': 'On orders above ₹499 from local kirana stores.',
        'discount_type': 'flat',
        'discount_amount': '50.00',
        'min_order_total': '499.00',
        'max_discount_value': '50.00',
        'start_date': '2026-11-25',
        'end_date': '2026-12-31',
      },
      {
        'id': 42,
        'code': 'FRESH10',
        'description': 'Fresh fruits, vegetables and dairy.',
        'discount_type': 'percentage',
        'discount_amount': '10.00',
        'min_order_total': '299.00',
        'max_discount_value': '100.00',
        'start_date': '2026-11-25',
        'end_date': '2026-12-15',
      },
      {
        'id': 43,
        'code': 'WELCOME25',
        'description': 'Welcome offer for your first order.',
        'discount_type': 'percentage',
        'discount_amount': '25.00',
        'min_order_total': null,
        'max_discount_value': null,
        'start_date': '2026-11-01',
        'end_date': null,
      },
    ]);

void registerB5Fixtures(ShotBackend backend) {
  backend.getJson('user/wallet/transactions', _walletTransactionsJson);
  backend.getJson('user/order-transactions', _orderTransactionsJson);
  backend.getJson('user/referral', _referJson);
  backend.getJson('user/khata', _khataSummaryJson);
  backend.getJson(r'user/khata/[^/]+', _khataPassbookJson);
  backend.getJson('user/notifications', _notificationsJson);
  backend.getJson('user/promos/available', _promosJson);
}
