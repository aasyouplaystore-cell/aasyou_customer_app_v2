import 'package:flutter/material.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../../../config/helper.dart';

/// Rider card of the tracking page: picture, name, "Delivery partner" and the call button.
class DeliveryPartnerSection extends StatelessWidget {
  final String name;
  final String? phone;
  final String? deliveryBoyProfile;

  const DeliveryPartnerSection({
    super.key,
    required this.name,
    this.phone,
    this.deliveryBoyProfile,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    final hasPhone = phone != null && phone!.trim().isNotEmpty && phone != 'null';
    final hasPicture = deliveryBoyProfile?.isNotEmpty ?? false;

    return DsCard(
      child: Row(
        children: [
          ClipOval(
            child: Container(
              width: 56,
              height: 56,
              color: ds.surfaceMuted,
              child: hasPicture
                  ? Image.network(
                      deliveryBoyProfile!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _fallback(),
                    )
                  : _fallback(),
            ),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.cardTitle(ds)),
                const SizedBox(height: 2),
                Text(l10n.deliveryPartner, style: DsText.subtitle(ds)),
              ],
            ),
          ),
          if (hasPhone)
            IconButton.filled(
              tooltip: l10n.a11yCallDeliveryPartner,
              style: IconButton.styleFrom(
                backgroundColor: ds.brand,
                foregroundColor: ds.onBrand,
                minimumSize: const Size(DsSize.tapTarget, DsSize.tapTarget),
              ),
              icon: const Icon(Icons.call_rounded, size: 22),
              onPressed: () => makePhoneCall(phoneNumber: phone!, context: context),
            )
          else
            SizedBox(
              width: DsSize.tapTarget,
              height: DsSize.tapTarget,
              child: Icon(Icons.phone_disabled, color: ds.textMuted),
            ),
        ],
      ),
    );
  }

  Widget _fallback() => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Image.asset('assets/images/delivery-man.png', fit: BoxFit.contain),
      );
}
