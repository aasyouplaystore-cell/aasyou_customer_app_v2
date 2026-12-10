import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/repo/order_repo.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Loads the delivery code payload (`data` of GET .../delivery-otp) for a slug.
typedef DeliveryOtpLoader = Future<Map<String, dynamic>> Function(String orderSlug);

/// Delivery code (#6): the customer tells it to the rider at the door, and the
/// rider can mark the order Delivered only with it. Shown only while the
/// server asks riders for it (`required`) and the order is not done yet;
/// anything else (old orders, setting off, errors) renders nothing.
class DeliveryOtpCard extends StatefulWidget {
  const DeliveryOtpCard({super.key, required this.orderSlug, this.loader});

  final String orderSlug;

  /// Test seam; defaults to [OrderRepository.fetchDeliveryOtp].
  final DeliveryOtpLoader? loader;

  /// The code to show, or null when the card should stay hidden.
  static String? codeToShow(Map<String, dynamic> data) {
    final code = data['delivery_otp']?.toString().trim() ?? '';
    final required = data['required'] == true;
    final delivered = data['delivered'] == true;
    if (!required || delivered || code.isEmpty) return null;
    return code;
  }

  @override
  State<DeliveryOtpCard> createState() => _DeliveryOtpCardState();
}

class _DeliveryOtpCardState extends State<DeliveryOtpCard> {
  late final Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    final loader = widget.loader ?? OrderRepository().fetchDeliveryOtp;
    _future = loader(widget.orderSlug);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _future,
      builder: (context, snapshot) {
        final code = snapshot.hasData ? DeliveryOtpCard.codeToShow(snapshot.data!) : null;
        if (code == null) return const SizedBox.shrink();
        return _DeliveryOtpView(code: code);
      },
    );
  }
}

class _DeliveryOtpView extends StatelessWidget {
  const _DeliveryOtpView({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;

    return Padding(
      padding: const EdgeInsets.only(top: DsSpace.md),
      child: DsCard(
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: ds.brandSoft, borderRadius: DsRadius.tileAll),
              child: Icon(TablerIcons.shield_check, color: ds.brandText, size: 24),
            ),
            const SizedBox(width: DsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n?.deliveryOtpTitle ?? 'Delivery code', style: DsText.label(ds)),
                  const SizedBox(height: DsSpace.xs),
                  Text(
                    code,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 6,
                      color: ds.brandText,
                    ),
                  ),
                  const SizedBox(height: DsSpace.xs),
                  Text(
                    l10n?.deliveryOtpHint ?? 'Tell this code to the delivery partner at your door',
                    style: DsText.caption(ds),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
