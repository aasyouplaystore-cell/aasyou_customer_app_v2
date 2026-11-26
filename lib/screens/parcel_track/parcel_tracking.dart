/// #123 "Parcel bhejo / mangwao": a parcel a shop sent with an AasYou rider,
/// tracked from the link it shares on WhatsApp (`aasyou.com/parcel/<token>/`).
///
/// Public GET /api/parcels/track/{token} sends only the store name/logo, the
/// status, the rider's first name, an ETA and the COD amount; never mobiles,
/// addresses, coordinates or codes. Only what is parsed here is shown.
class ParcelTracking {
  const ParcelTracking({
    required this.status,
    required this.direction,
    required this.storeName,
    this.storeLogo,
    this.riderFirstName,
    this.etaMinutes,
    this.codAmount,
    this.codPaid = false,
    this.createdAt,
    this.assignedAt,
    this.pickedUpAt,
    this.deliveredAt,
    this.cancelledAt,
  });

  static const String pending = 'pending';
  static const String assigned = 'assigned';
  static const String pickedUp = 'picked_up';
  static const String delivered = 'delivered';
  static const String cancelled = 'cancelled';

  static const List<String> statuses = [pending, assigned, pickedUp, delivered, cancelled];

  /// The stepper, in order. "cancelled" is shown as its own state.
  static const List<String> steps = [pending, assigned, pickedUp, delivered];

  final String status;

  /// "send" (the shop sent it to you) or "receive" (a parcel for the shop).
  final String direction;
  final String storeName;
  final String? storeLogo;
  final String? riderFirstName;
  final int? etaMinutes;

  /// Cash to pay on delivery (to the shop's own UPI); null when there is none.
  final double? codAmount;
  final bool codPaid;
  final DateTime? createdAt;
  final DateTime? assignedAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;
  final DateTime? cancelledAt;

  bool get isReceive => direction == 'receive';

  /// Polling stops once the parcel can no longer change.
  bool get isFinal => status == delivered || status == cancelled;

  /// When [step] was reached, as the API sent it.
  DateTime? timeOf(String step) {
    switch (step) {
      case pending:
        return createdAt;
      case assigned:
        return assignedAt;
      case pickedUp:
        return pickedUpAt;
      case delivered:
        return deliveredAt;
      case cancelled:
        return cancelledAt;
    }
    return null;
  }

  /// The rows of the stepper: the four steps, or for a cancelled parcel the
  /// steps it reached followed by "cancelled".
  List<String> get visibleSteps {
    if (status != cancelled) return steps;
    return [
      ...steps.where((s) => s == pending || timeOf(s) != null),
      cancelled,
    ];
  }

  static final RegExp _token = RegExp(r'^[A-Za-z0-9_-]{8,128}$');

  /// The token in an `aasyou.com/parcel/<token>/` link (trailing slash and
  /// query allowed), or null for any other link.
  static String? tokenFromLink(Uri uri) {
    final segments = uri.pathSegments.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (segments.length < 2 || segments.first.toLowerCase() != 'parcel') return null;
    final token = segments[1];
    return _token.hasMatch(token) ? token : null;
  }

  static String? _str(dynamic v) {
    if (v == null) return null;
    final s = '$v'.trim();
    return s.isEmpty ? null : s;
  }

  static DateTime? _time(dynamic v) {
    final s = _str(v);
    return s == null ? null : DateTime.tryParse(s)?.toLocal();
  }

  /// Parses the GET /api/parcels/track/{token} body; null when it is not a
  /// parcel (unknown token, error envelope, unexpected shape).
  static ParcelTracking? fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return null;
    final status = _str(data['status']);
    if (status == null || !statuses.contains(status)) return null;
    final store = data['store'] is Map ? data['store'] as Map : const {};
    final storeName = _str(store['name']);
    if (storeName == null) return null;
    final rider = data['rider'] is Map ? data['rider'] as Map : const {};
    final cod = data['cod'] is Map ? data['cod'] as Map : const {};
    final codAmount = double.tryParse('${cod['amount']}');
    final eta = double.tryParse('${data['eta_minutes']}');

    return ParcelTracking(
      status: status,
      direction: data['direction'] == 'receive' ? 'receive' : 'send',
      storeName: storeName,
      storeLogo: _str(store['logo']),
      riderFirstName: _str(rider['first_name']),
      etaMinutes: (eta == null || eta < 0) ? null : eta.round(),
      codAmount: (codAmount == null || codAmount <= 0) ? null : codAmount,
      codPaid: cod['paid'] == true || cod['paid'] == 1,
      createdAt: _time(data['created_at']),
      assignedAt: _time(data['assigned_at']),
      pickedUpAt: _time(data['picked_up_at']),
      deliveredAt: _time(data['delivered_at']),
      cancelledAt: _time(data['cancelled_at']),
    );
  }

  static String rupees(double value) =>
      '₹${value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(2)}';
}
