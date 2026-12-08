// Shopping building blocks of the customer redesign (docs/CUSTOMER-APP-REDESIGN-2026-12.md): sticky cart
// bar, store card, category tile, offer banner, delivery-address header / chip and the order timeline.
// Draw-only: screens keep their blocs, routes and handlers and pass formatted strings in.
import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/config/image_aspects.dart';
import 'package:aasyou/widgets/ds/ds_commerce.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:flutter/material.dart';

/// Sticky cart bar (Blinkit "View cart"): brand bar with item thumbnails, "5 items · ₹695" and "View cart ›".
/// Sits above the bottom nav / at the bottom of a list; one 64dp button.
///
/// ```dart
/// DsCartBar(itemCount: 5, total: '₹695', thumbnails: [for (final p in items.take(3)) DsNetImage(...)],
///     savings: '₹70', onTap: () => context.push(AppRoutes.cart))
/// ```
class DsCartBar extends StatelessWidget {
  const DsCartBar({
    super.key,
    required this.itemCount,
    required this.onTap,
    this.total,
    this.savings,
    this.thumbnails = const [],
    this.actionLabel,
  });

  final int itemCount;
  final VoidCallback onTap;

  /// Formatted cart total ("₹695"); hidden when null (count only).
  final String? total;

  /// Formatted savings ("₹70") shown as "You save ₹70".
  final String? savings;

  /// Up to three product pictures (stacked circles).
  final List<Widget> thumbnails;

  /// Replaces "View cart".
  final String? actionLabel;

  static const double height = 64;

  /// Bottom padding a scroll view needs so its last row is not hidden under the bar (+ 16 margin).
  static const double reservedHeight = height + DsSpace.lg * 2;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    final count = l10n.dsItemCount(itemCount);
    final action = actionLabel ?? l10n.dsViewCart;
    final thumbs = thumbnails.take(3).toList();
    final label = [action, count, if (total != null) total!, if (savings != null) l10n.dsYouSave(savings!)].join(', ');
    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: ds.brand,
          borderRadius: DsRadius.cardAll,
          boxShadow: DsShadow.floating(ds),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: DsRadius.cardAll,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: DsSpace.md),
              child: Row(
                children: [
                  if (thumbs.isNotEmpty) ...[
                    SizedBox(
                      width: 40.0 + (thumbs.length - 1) * 18,
                      height: 40,
                      child: Stack(
                        children: [
                          for (var i = 0; i < thumbs.length; i++)
                            Positioned(
                              left: i * 18.0,
                              child: Container(
                                width: 40,
                                height: 40,
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: ds.brand, width: 1.5),
                                ),
                                child: ClipOval(child: thumbs[i]),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: DsSpace.md),
                  ],
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          total == null ? count : '$count · ${total!}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ds.onBrand, height: 1.2),
                        ),
                        if (savings != null)
                          Text(
                            l10n.dsYouSave(savings!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: ds.onBrand, height: 1.3),
                          ),
                      ],
                    ),
                  ),
                  Text(action, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ds.onBrand)),
                  const SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, color: ds.onBrand),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Layout of a [DsStoreCard].
enum DsStoreCardLayout {
  /// Logo left, name + meta right (store lists, search).
  row,

  /// Banner on top, name + meta below (horizontal carousels on home).
  tile,
}

/// Store card: logo / banner, name in CAPITALS (pass `name.toStoreDisplayName()`), rating, distance, ETA and
/// open / closed.
///
/// ```dart
/// DsStoreCard(
///   image: DsNetImage(path: store.logo, fallbackText: store.name),
///   name: store.name.toStoreDisplayName(),
///   subtitle: 'Grocery · Raja Park',
///   rating: 4.6, distance: '0.6 km', eta: '25 min', isOpen: true,
///   trailing: StoreFollowHeart(...),
///   onTap: openStore,
/// )
/// ```
class DsStoreCard extends StatelessWidget {
  const DsStoreCard({
    super.key,
    required this.image,
    required this.name,
    this.subtitle,
    this.rating,
    this.distance,
    this.eta,
    this.isOpen,
    this.tags = const [],
    this.trailing,
    this.onTap,
    this.layout = DsStoreCardLayout.row,
    this.width,
  });

  final Widget image;
  final String name;
  final String? subtitle;
  final double? rating;

  /// Formatted ("0.6 km").
  final String? distance;

  /// Formatted ("25 min").
  final String? eta;

  /// Open / closed pill; null hides it.
  final bool? isOpen;

  /// Extra small labels (e.g. a pickup-only tag widget).
  final List<Widget> tags;

  /// Follow heart or similar, top-right (bring a 48dp tap area and a label).
  final Widget? trailing;
  final VoidCallback? onTap;
  final DsStoreCardLayout layout;

  /// Fixed width for [DsStoreCardLayout.tile] in a horizontal list.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    final meta = <Widget>[
      if (rating != null && rating! > 0) DsRating(rating: rating!, pill: true),
      if (distance != null) _MetaText(icon: Icons.location_on_outlined, text: distance!),
      if (eta != null) _MetaText(icon: Icons.schedule_rounded, text: eta!),
    ];
    final openPill = isOpen == null ? null : _OpenPill(open: isOpen!);
    final title = Text(
      name,
      maxLines: layout == DsStoreCardLayout.tile ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
          fontSize: 14.5, fontWeight: FontWeight.w700, color: ds.textStrong, height: 1.25, letterSpacing: 0.2),
    );
    final details = <Widget>[
      title,
      if (subtitle != null && subtitle!.isNotEmpty) ...[
        const SizedBox(height: 2),
        Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.caption(ds)),
      ],
      if (meta.isNotEmpty || openPill != null) ...[
        const SizedBox(height: DsSpace.sm - 2),
        Wrap(
          spacing: DsSpace.sm,
          runSpacing: DsSpace.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [...meta, if (openPill != null) openPill],
        ),
      ],
      if (tags.isNotEmpty) ...[
        const SizedBox(height: DsSpace.xs + 2),
        Wrap(spacing: DsSpace.xs, runSpacing: DsSpace.xs, children: tags),
      ],
    ];

    final Widget body;
    if (layout == DsStoreCardLayout.tile) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: ImageAspects.storeBanner, // every shop banner is uploaded 2:1; any other frame cuts the name off
            child: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(opacity: isOpen == false ? 0.55 : 1, child: image),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(DsSpace.md, DsSpace.sm + 2, DsSpace.md, DsSpace.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: details),
          ),
        ],
      );
    } else {
      body = Padding(
        padding: const EdgeInsets.all(DsSpace.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: Opacity(opacity: isOpen == false ? 0.55 : 1, child: image),
            ),
            const SizedBox(width: DsSpace.md),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: details)),
            // Room for the trailing control drawn on top (see the Stack below).
            if (trailing != null) const SizedBox(width: 36),
          ],
        ),
      );
    }

    final label = [
      name,
      if (subtitle != null) subtitle!,
      if (rating != null && rating! > 0) l10n.dsRatingA11y(rating!.toStringAsFixed(1)),
      if (distance != null) distance!,
      if (eta != null) eta!,
      if (isOpen != null) isOpen! ? l10n.dsOpenNow : l10n.storeClosed,
    ].join(', ');

    return SizedBox(
      width: width,
      child: Container(
        decoration: BoxDecoration(
          color: ds.surface,
          borderRadius: DsRadius.cardAll,
          boxShadow: DsShadow.card(ds),
          border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            excludeFromSemantics: true,
            child: Stack(
              children: [
                // The card reads as one button; the trailing control keeps its own semantics on top.
                Semantics(
                  container: true,
                  button: onTap != null,
                  label: label,
                  onTap: onTap,
                  excludeSemantics: true,
                  child: body,
                ),
                if (trailing != null) Positioned(top: 0, right: 0, child: Semantics(container: true, child: trailing!)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: ds.textMuted),
        const SizedBox(width: 2),
        Text(text, style: DsText.caption(ds).copyWith(fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _OpenPill extends StatelessWidget {
  const _OpenPill({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    final fg = open ? ds.success : ds.error;
    final bg = open ? ds.successSoft : ds.errorSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(open ? l10n.dsOpenNow : l10n.storeClosed, style: DsText.pill(fg).copyWith(fontSize: 11)),
    );
  }
}

/// Category tile (4 per row): picture on a soft square, 2-line name under it; one button.
class DsCategoryTile extends StatelessWidget {
  const DsCategoryTile({super.key, required this.image, required this.label, this.onTap, this.background});

  final Widget image;
  final String label;
  final VoidCallback? onTap;

  /// Square colour; defaults to the soft tint picked from the label (stable per category).
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final tint = background ?? (ds.isDark ? ds.surfaceMuted : const Color(0xFFEEF3F8));
    return Semantics(
      container: true,
      button: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: DsRadius.tileAll,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(color: tint, borderRadius: DsRadius.tileAll),
                padding: const EdgeInsets.all(DsSpace.sm),
                child: image,
              ),
            ),
            const SizedBox(height: DsSpace.xs + 2),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: DsText.iconLabel(ds).copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Look of a [DsOfferCard].
enum DsOfferStyle {
  /// Brand fill with white text (hero offers).
  filled,

  /// Soft tint with dark text (quiet promos).
  soft,
}

/// Offer / promo banner: title, subtitle, a CTA pill and an optional picture on the right. One button.
///
/// ```dart
/// DsOfferCard(title: 'Monthly ration in 30 min', subtitle: 'Up to 20% off on atta, dal & oil',
///     ctaLabel: 'Shop now', image: DsNetImage(...), onTap: openOffer)
/// ```
/// For server banners that are only a picture, use [DsOfferCard.image].
class DsOfferCard extends StatelessWidget {
  const DsOfferCard({
    super.key,
    required this.title,
    this.subtitle,
    this.ctaLabel,
    this.image,
    this.onTap,
    this.style = DsOfferStyle.filled,
    this.height = 152,
  }) : _pictureOnly = false;

  /// A banner that is only a picture (server banners carry their own text).
  const DsOfferCard.image({super.key, required Widget this.image, required this.title, this.onTap, this.height = 152})
      : subtitle = null,
        ctaLabel = null,
        style = DsOfferStyle.soft,
        _pictureOnly = true;

  /// Also the screen-reader name of a picture-only banner.
  final String title;
  final String? subtitle;
  final String? ctaLabel;
  final Widget? image;
  final VoidCallback? onTap;
  final DsOfferStyle style;
  final double height;
  final bool _pictureOnly;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final filled = style == DsOfferStyle.filled;
    final fg = filled ? ds.onBrand : ds.textStrong;
    final Widget content;
    if (_pictureOnly) {
      content = image!;
    } else {
      content = Row(
        children: [
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(DsSpace.xl, DsSpace.md, DsSpace.sm, DsSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: fg, height: 1.2),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: DsSpace.xs),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: filled ? ds.onBrand : ds.text, height: 1.3),
                    ),
                  ],
                  if (ctaLabel != null) ...[
                    const SizedBox(height: DsSpace.md),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: DsSpace.md, vertical: 6),
                      decoration: BoxDecoration(
                        color: filled ? Colors.white : ds.brand,
                        borderRadius: DsRadius.pillAll,
                      ),
                      child: Text(
                        ctaLabel!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: filled ? DsPalette.light.brand : ds.onBrand,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (image != null)
            Expanded(
              flex: 4,
              child: Padding(padding: const EdgeInsets.all(DsSpace.md), child: image),
            ),
        ],
      );
    }
    return Semantics(
      container: true,
      button: onTap != null,
      label: [title, if (subtitle != null) subtitle!, if (ctaLabel != null) ctaLabel!].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: filled ? ds.brand : ds.surfaceTint,
          gradient: filled && !_pictureOnly
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFC2410C), Color(0xFF9A2D0A)],
                )
              : null,
          borderRadius: DsRadius.cardAll,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }
}

/// Home header: delivery place + address (one button that opens the location sheet) with optional
/// actions on the right. With [etaMinutes] the first line reads "Delivery in 25 min" (Blinkit).
/// With [label] the first line reads "Deliver to HOME" (muted label, bold place).
///
/// ```dart
/// DsAddressHeader(place: 'C-Scheme', address: 'B-42, Shanti Nagar, Jaipur', onTap: openLocationSheet,
///     actions: [bellButton, cartButton])
/// ```
class DsAddressHeader extends StatelessWidget {
  const DsAddressHeader({
    super.key,
    required this.place,
    required this.address,
    required this.onTap,
    this.etaMinutes,
    this.actions = const [],
    this.foreground,
    this.label,
  });

  final String place;

  /// The line under the place; an empty address hides the line.
  final String address;
  final VoidCallback onTap;
  final String? etaMinutes;
  final List<Widget> actions;

  /// Text colour over a coloured / photo header (admin home background); defaults to the strong text.
  final Color? foreground;

  /// Muted words before [place] on the first line ("Deliver to"); not shown with [etaMinutes].
  final String? label;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    final fg = foreground ?? ds.textStrong;
    final sub = foreground ?? ds.textMuted;
    final first = etaMinutes != null ? l10n.dsDeliveryIn(etaMinutes!) : place;
    final second = etaMinutes != null ? (address.isEmpty ? place : '$place · $address') : address;
    final lead = etaMinutes == null && label != null && label!.isNotEmpty ? label : null;
    const firstStyle = TextStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.2);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            container: true,
            button: true,
            label: [l10n.deliverTo, first, if (second.isNotEmpty) second, l10n.change].join(', '),
            onTap: onTap,
            excludeSemantics: true,
            child: InkWell(
              onTap: onTap,
              borderRadius: DsRadius.tileAll,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: DsSpace.xs),
                  child: Row(
                    children: [
                      Icon(Icons.location_on_rounded, color: foreground ?? ds.brandText, size: 26),
                      const SizedBox(width: DsSpace.sm - 2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: lead == null
                                      ? Text(
                                          first,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: firstStyle.copyWith(color: fg),
                                        )
                                      : Text.rich(
                                          TextSpan(children: [
                                            TextSpan(
                                              text: '$lead ',
                                              style: TextStyle(
                                                  fontSize: 14, fontWeight: FontWeight.w500, color: sub, height: 1.2),
                                            ),
                                            TextSpan(text: first, style: firstStyle.copyWith(color: fg)),
                                          ]),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                ),
                                Icon(Icons.keyboard_arrow_down_rounded, color: foreground ?? ds.brandText, size: 22),
                              ],
                            ),
                            if (second.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                second,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400, color: sub, height: 1.3),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        ...actions,
      ],
    );
  }
}

/// Compact "Deliver to HOME · B-42 …  Change" row (cart, checkout).
class DsAddressChip extends StatelessWidget {
  const DsAddressChip({super.key, required this.label, required this.address, required this.onChange, this.icon});

  /// "HOME", "WORK" or the place name.
  final String label;
  final String address;
  final VoidCallback onChange;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
          child: Icon(icon ?? Icons.home_outlined, color: ds.onBrandSoft, size: 20),
        ),
        const SizedBox(width: DsSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${l10n.deliverTo} $label',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: ds.textStrong),
              ),
              Text(address, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.caption(ds)),
            ],
          ),
        ),
        Semantics(
          container: true,
          button: true,
          label: '${l10n.change}, ${l10n.deliverTo} $label',
          onTap: onChange,
          excludeSemantics: true,
          child: TextButton(
            onPressed: onChange,
            style: TextButton.styleFrom(
              foregroundColor: ds.brandText,
              minimumSize: const Size(DsSize.tapTarget, DsSize.tapTarget),
            ),
            child: Text(l10n.change, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}

/// State of one [DsTimelineStep].
enum DsStepState { done, current, upcoming }

/// One row of a [DsOrderTimeline].
class DsTimelineStep {
  const DsTimelineStep({required this.title, this.subtitle, this.state = DsStepState.upcoming, this.icon});

  final String title;

  /// Time or detail ("10:42 am", "Rider is 2 km away").
  final String? subtitle;
  final DsStepState state;

  /// Icon for a done step; defaults to a tick.
  final IconData? icon;
}

/// Vertical order-status timeline (placed → accepted → packed → out for delivery → delivered): done steps
/// in green with a tick, the current one in the brand colour, upcoming ones grey. Each step is read as
/// "Packed, Done, 10:42 am".
class DsOrderTimeline extends StatelessWidget {
  const DsOrderTimeline({super.key, required this.steps});

  final List<DsTimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _TimelineRow(
            step: steps[i],
            isFirst: i == 0,
            isLast: i == steps.length - 1,
            nextDone: i < steps.length - 1 && steps[i + 1].state != DsStepState.upcoming,
            ds: ds,
            stateLabel: switch (steps[i].state) {
              DsStepState.done => l10n.dsStepDone,
              DsStepState.current => l10n.dsStepNow,
              DsStepState.upcoming => l10n.dsStepPending,
            },
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.step,
    required this.isFirst,
    required this.isLast,
    required this.nextDone,
    required this.ds,
    required this.stateLabel,
  });

  final DsTimelineStep step;
  final bool isFirst;
  final bool isLast;
  final bool nextDone;
  final DsPalette ds;
  final String stateLabel;

  @override
  Widget build(BuildContext context) {
    final done = step.state == DsStepState.done;
    final current = step.state == DsStepState.current;
    final dot = switch (step.state) {
      DsStepState.done => Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(color: ds.successFill, shape: BoxShape.circle),
          child: Icon(step.icon ?? Icons.check_rounded, size: 15, color: Colors.white),
        ),
      DsStepState.current => Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: ds.brandSoft,
            shape: BoxShape.circle,
            border: Border.all(color: ds.brandText, width: 2),
          ),
          child: Center(
            child:
                Container(width: 9, height: 9, decoration: BoxDecoration(color: ds.brandText, shape: BoxShape.circle)),
          ),
        ),
      DsStepState.upcoming => Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: ds.surface,
            shape: BoxShape.circle,
            border: Border.all(color: ds.fieldBorder, width: 2),
          ),
        ),
    };
    return Semantics(
      container: true,
      label: [step.title, stateLabel, if (step.subtitle != null) step.subtitle!].join(', '),
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 24,
              child: Column(
                children: [
                  dot,
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        color: done && nextDone ? ds.successFill : ds.divider,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: DsSpace.md),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : DsSpace.lg, top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: current ? FontWeight.w700 : FontWeight.w600,
                        color: step.state == DsStepState.upcoming ? ds.textMuted : ds.textStrong,
                      ),
                    ),
                    if (step.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(step.subtitle!, style: DsText.caption(ds)),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
