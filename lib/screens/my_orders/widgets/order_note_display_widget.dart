import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

class OrderNoteDisplayWidget extends StatelessWidget {
  final String? orderNote;
  final EdgeInsets? margin;

  const OrderNoteDisplayWidget({
    super.key,
    this.orderNote,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    // If no note, show nothing.
    if (orderNote == null || orderNote!.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    final ds = context.ds;

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: DsCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
              child: Icon(TablerIcons.note, size: 20, color: ds.brandText),
            ),
            const SizedBox(width: DsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.orderNote, style: DsText.label(ds)),
                  const SizedBox(height: DsSpace.xs),
                  Text(orderNote!.trim(), style: DsText.body(ds)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
