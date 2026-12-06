// Pieces of the store page header (client mockup "dukan", Dec 2026): the open / closed line under the store
// card and the row of four action buttons (Call, WhatsApp, Share, Follow).
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import '../utils/store_page_info.dart';

/// "Open Now · Closes at 9:00 PM" / "Closed · Opens at 9:00 AM" / "Closed · 9am - 9pm".
///
/// The server's next change (`status.closes_at` / `opens_at` + `opens_day`, from the vendor's weekly hours or
/// readable timing text, #175 follow-up) comes first. Without it the closing time is read from the `timing` text
/// when that is one plain daily range ([storeClosingTime]); any other non-empty timing text is shown as the
/// seller wrote it; no timing, no extra text. Open / closed itself is `status.is_open`.
class StoreStatusLine extends StatelessWidget {
  const StoreStatusLine({
    super.key,
    required this.isOpen,
    this.timing,
    this.closesAt,
    this.opensAt,
    this.opensDay,
  });

  final bool isOpen;
  final String? timing;

  /// "HH:MM" from the API (null = unknown).
  final String? closesAt;
  final String? opensAt;

  /// 'today' | 'tomorrow' | mon..sun, with [opensAt].
  final String? opensDay;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final status = isOpen ? (l10n?.shopOpenNow ?? 'Open Now') : (l10n?.storeClosed ?? 'Closed');
    String format(TimeOfDay t) => MaterialLocalizations.of(context).formatTimeOfDay(
          t,
          alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
        );
    final closesAt = isOpen ? (storeApiTime(this.closesAt) ?? storeClosingTime(timing)) : null;
    final opensAt = isOpen ? null : storeApiTime(this.opensAt);
    final String? detail;
    if (closesAt != null) {
      final time = format(closesAt);
      detail = l10n?.storeClosesAt(time) ?? 'Closes at $time';
    } else if (opensAt != null && l10n != null) {
      final time = format(opensAt);
      final day = switch (opensDay) {
        'mon' => l10n.storeDayMon,
        'tue' => l10n.storeDayTue,
        'wed' => l10n.storeDayWed,
        'thu' => l10n.storeDayThu,
        'fri' => l10n.storeDayFri,
        'sat' => l10n.storeDaySat,
        'sun' => l10n.storeDaySun,
        _ => null,
      };
      detail = opensDay == 'tomorrow'
          ? l10n.storeOpensTomorrowAt(time)
          : (day != null ? l10n.storeOpensDayAt(day, time) : l10n.storeOpensAt(time));
    } else {
      final raw = timing?.trim() ?? '';
      detail = raw.isEmpty ? null : raw;
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: status,
            style: TextStyle(fontWeight: FontWeight.w700, color: isOpen ? ds.success : ds.error),
          ),
          if (detail != null) TextSpan(text: '  ·  $detail', style: TextStyle(color: ds.textMuted)),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, height: 1.3),
    );
  }
}

/// The store page's action row: Call, WhatsApp, Share and Follow, equal width.
///
/// WhatsApp shows only when the store's number can be a WhatsApp number ([storeWhatsAppNumber]); without
/// one, Directions takes its place (when the store has a location). Call stays visible but disabled without a
/// number, as before.
class StoreActionsRow extends StatelessWidget {
  const StoreActionsRow({
    super.key,
    required this.phone,
    required this.onCall,
    required this.onWhatsApp,
    required this.onShare,
    this.onDirections,
    this.follow,
  });

  /// The store's `contact_number` as the API sends it.
  final String? phone;

  /// Called with the trimmed number.
  final ValueChanged<String> onCall;

  /// Called with the wa.me number (digits, country code first).
  final ValueChanged<String> onWhatsApp;
  final VoidCallback onShare;
  final VoidCallback? onDirections;

  /// The Follow button (a [StoreActionButton] bound to the follow state), or null for a store without an id.
  final Widget? follow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final number = phone?.trim() ?? '';
    final whatsApp = storeWhatsAppNumber(number);
    final buttons = <Widget>[
      StoreActionButton(
        icon: Icons.call_outlined,
        label: l10n?.shopCall ?? 'Call',
        onTap: number.isEmpty ? null : () => onCall(number),
      ),
      if (whatsApp != null)
        StoreActionButton(
          icon: RemixIcons.whatsapp_line,
          label: l10n?.storeWhatsApp ?? 'WhatsApp',
          onTap: () => onWhatsApp(whatsApp),
        )
      else if (onDirections != null)
        StoreActionButton(
          icon: Icons.directions_outlined,
          label: l10n?.shopDirections ?? 'Directions',
          onTap: onDirections,
        ),
      StoreActionButton(
        icon: Icons.share_outlined,
        label: l10n?.share ?? 'Share',
        onTap: onShare,
      ),
      if (follow != null) follow!,
    ];
    return Row(
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: DsSpace.sm + 2),
          Expanded(child: buttons[i]),
        ],
      ],
    );
  }
}

/// One store action: a white card with a brand icon over its label. [selected] (e.g. "Following") gives it
/// the soft brand fill and a brand outline; no [onTap] = disabled (muted).
class StoreActionButton extends StatelessWidget {
  const StoreActionButton({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final enabled = onTap != null;
    final shape = RoundedRectangleBorder(
      borderRadius: DsRadius.tileAll,
      side: selected
          ? BorderSide(color: ds.brandText)
          : (ds.isDark ? BorderSide(color: ds.divider, width: 0.5) : BorderSide.none),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: DsRadius.tileAll, boxShadow: DsShadow.card(ds)),
        child: Material(
          color: selected ? ds.brandSoft : ds.surface,
          shape: shape,
          child: InkWell(
            onTap: onTap,
            customBorder: shape,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: DsSpace.xs, vertical: DsSpace.sm),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 24, color: enabled ? ds.brandText : ds.textMuted),
                    const SizedBox(height: DsSpace.xs),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: !enabled ? ds.textMuted : (selected ? ds.onBrandSoft : ds.textStrong),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
