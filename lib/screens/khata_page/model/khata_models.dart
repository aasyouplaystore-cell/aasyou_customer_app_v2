import 'package:aasyou/config/helper.dart';

/// "Mera Khata" (client ask, WhatsApp 2026-11-16): the udhaar each store keeps
/// for this customer. Read-only; GET user/khata and user/khata/{id}.
///
/// Balances are signed: positive = the customer owes the store, negative =
/// the store holds an advance. Entry amounts are signed the same way:
/// positive adds udhaar, negative is a payment or a reduction.
class KhataSummary {
  final bool mobileVerified;
  final double totalBalance;
  final double totalAdvance;
  final List<KhataAccountRow> accounts;

  const KhataSummary({
    required this.mobileVerified,
    required this.totalBalance,
    required this.totalAdvance,
    required this.accounts,
  });

  factory KhataSummary.fromJson(Map<String, dynamic> json) => KhataSummary(
        mobileVerified: json['mobile_verified'] == true,
        totalBalance: parseDouble(json['total_balance']) ?? 0,
        totalAdvance: parseDouble(json['total_advance']) ?? 0,
        accounts:
            _maps(json['accounts']).map(KhataAccountRow.fromJson).toList(),
      );
}

class KhataAccountRow {
  final int id;
  final String storeName;
  final String? storePhone;
  final double balance;
  final DateTime? updatedAt;

  const KhataAccountRow({
    required this.id,
    required this.storeName,
    required this.balance,
    this.storePhone,
    this.updatedAt,
  });

  factory KhataAccountRow.fromJson(Map<String, dynamic> json) =>
      KhataAccountRow(
        id: parseInt(json['id']) ?? 0,
        storeName: parseString(json['store_name']) ?? '',
        storePhone: parseString(json['store_phone']),
        balance: parseDouble(json['balance']) ?? 0,
        updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),
      );
}

class KhataEntryItem {
  final String title;
  final String? variantTitle;
  final double quantity;

  const KhataEntryItem({
    required this.title,
    required this.quantity,
    this.variantTitle,
  });

  factory KhataEntryItem.fromJson(Map<String, dynamic> json) => KhataEntryItem(
        title: parseString(json['title']) ?? '',
        variantTitle: parseString(json['variant_title']),
        quantity: parseDouble(json['quantity']) ?? 0,
      );
}

class KhataEntryRow {
  final int id;

  /// opening_balance | sale | payment | adjust
  final String type;
  final double amount;
  final double balanceAfter;
  final int? orderId;
  final List<KhataEntryItem> items;
  final String? note;
  final DateTime? createdAt;

  const KhataEntryRow({
    required this.id,
    required this.type,
    required this.amount,
    required this.balanceAfter,
    this.orderId,
    this.items = const [],
    this.note,
    this.createdAt,
  });

  factory KhataEntryRow.fromJson(Map<String, dynamic> json) => KhataEntryRow(
        id: parseInt(json['id']) ?? 0,
        type: parseString(json['type']) ?? '',
        amount: parseDouble(json['amount']) ?? 0,
        balanceAfter: parseDouble(json['balance_after']) ?? 0,
        orderId: parseInt(json['order_id']),
        items: _maps(json['items']).map(KhataEntryItem.fromJson).toList(),
        note: parseString(json['note']),
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      );
}

class KhataPassbook {
  final KhataAccountRow account;
  final List<KhataEntryRow> entries;

  const KhataPassbook({required this.account, required this.entries});

  factory KhataPassbook.fromJson(Map<String, dynamic> json) => KhataPassbook(
        account: KhataAccountRow.fromJson(
          json['account'] is Map
              ? Map<String, dynamic>.from(json['account'] as Map)
              : const {},
        ),
        entries: _maps(json['entries']).map(KhataEntryRow.fromJson).toList(),
      );
}

List<Map<String, dynamic>> _maps(dynamic value) => value is List
    ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : const [];
