// FILE: customer-app/lib/screens/my_orders/widgets/pickup_otp_card.dart
//
// 2026-06-20 — Patch 5/9 (self-pickup OTP).
//
// Rendered on the customer order detail screen ONLY when:
//   order.status       == 'ready_for_customer_pickup'
//   order.deliveryMode == 'self_pickup'
//
// Architecture (matches host convention — see delivery_tracking_bloc.dart):
//   * This widget is a StatelessWidget.
//   * Data fetch + state machine live in PickupOtpBloc (companion patch).
//   * The bloc is provided at order_detail_page.dart and dispatches
//     FetchPickupOtp(orderSlug) on mount (companion patch).
//
// User-visible strings are read from AppLocalizations. ARB keys
// (pickupOtpTitle, pickupOtpCopy, pickupOtpCopied, pickupAddressCopied,
//  pickupOtpLoading, pickupOtpFetchFailed, pickupCallStore, pickupOpenMaps,
//  pickupCallFailed, pickupMapsFailed) are added in the companion ARB
// patch — the null-coalesce English defaults below are defensive only.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/bloc/pickup_otp/pickup_otp_bloc.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/store_name_display.dart';
import 'package:aasyou/widgets/ds/ds.dart';

// PickupOtpData is canonical in pickup_otp_bloc.dart (imported above).
// The previous duplicate class + toDouble/toStr helpers were removed to
// resolve the ambiguous-import diagnostic.

class PickupOtpCard extends StatelessWidget {
  final String orderSlug;

  const PickupOtpCard({
    super.key,
    required this.orderSlug,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: DsSpace.md),
      child: DsCard(
        child: BlocBuilder<PickupOtpBloc, PickupOtpState>(
          builder: (context, state) {
            if (state is PickupOtpLoading || state is PickupOtpInitial) {
              return _LoadingView(l10n: l10n);
            }
            if (state is PickupOtpFailed) {
              return _ErrorView(
                l10n: l10n,
                onRetry: () => context
                    .read<PickupOtpBloc>()
                    .add(FetchPickupOtp(orderSlug: orderSlug)),
              );
            }
            if (state is PickupOtpLoaded) {
              return _LoadedView(l10n: l10n, data: state.data);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  final AppLocalizations? l10n;

  const _LoadingView({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: ds.brandText),
        ),
        const SizedBox(width: DsSpace.md),
        Text(l10n?.pickupOtpLoading ?? 'Fetching pickup OTP…', style: DsText.body(ds)),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final AppLocalizations? l10n;
  final VoidCallback onRetry;

  const _ErrorView({required this.l10n, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n?.pickupOtpFetchFailed ?? "Couldn't fetch pickup OTP", style: DsText.label(ds)),
        const SizedBox(height: DsSpace.sm),
        Align(
          alignment: Alignment.centerRight,
          child: DsButton(
            label: l10n?.retry ?? 'Retry',
            icon: TablerIcons.refresh,
            variant: DsButtonVariant.outline,
            expand: false,
            onPressed: onRetry,
          ),
        ),
      ],
    );
  }
}

class _LoadedView extends StatelessWidget {
  final AppLocalizations? l10n;
  final PickupOtpData data;

  const _LoadedView({required this.l10n, required this.data});

  Future<void> _copyOtp(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: data.otp));
    if (!context.mounted) return;
    ToastManager.show(
      context: context,
      message: l10n?.pickupOtpCopied ?? 'OTP copied',
    );
  }

  Future<void> _copyAddress(BuildContext context, String address) async {
    await Clipboard.setData(ClipboardData(text: address));
    if (!context.mounted) return;
    ToastManager.show(
      context: context,
      message: l10n?.pickupAddressCopied ?? 'Address copied',
    );
  }

  Future<void> _callStore(BuildContext context, String phone) async {
    // RFC 3966: `+` is allowed in the path of a tel: URI; strip whitespace.
    final sanitized = phone.replaceAll(RegExp(r'\s+'), '');
    final uri = Uri(scheme: 'tel', path: sanitized);
    final ok = await canLaunchUrl(uri);
    if (ok) {
      await launchUrl(uri);
      return;
    }
    if (!context.mounted) return;
    ToastManager.show(
      context: context,
      message: l10n?.pickupCallFailed ?? "Couldn't open dialer",
      type: ToastType.error,
    );
  }

  Future<void> _openMaps(BuildContext context, double lat, double lng) async {
    final uri = Uri.parse('https://maps.google.com/?q=$lat,$lng');
    final ok = await canLaunchUrl(uri);
    if (ok) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    if (!context.mounted) return;
    ToastManager.show(
      context: context,
      message: l10n?.pickupMapsFailed ?? "Couldn't open maps",
      type: ToastType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final hasCoords = data.storeLatitude != null && data.storeLongitude != null;
    final hasPhone = data.storePhone != null && data.storePhone!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(TablerIcons.qrcode, size: 20, color: ds.brandText),
            const SizedBox(width: DsSpace.sm),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(l10n?.pickupOtpTitle ?? 'Show this code at the counter', style: DsText.cardTitle(ds)),
              ),
            ),
          ],
        ),
        const SizedBox(height: DsSpace.md),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: DsSpace.lg),
          decoration: BoxDecoration(color: ds.brandSoft, borderRadius: DsRadius.tileAll),
          child: Text(
            data.otp.isEmpty ? '----' : data.otp,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w700,
              letterSpacing: 8,
              color: ds.onBrandSoft,
            ),
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: data.otp.isEmpty ? null : () => _copyOtp(context),
            icon: const Icon(TablerIcons.copy, size: 18),
            label: Text(l10n?.pickupOtpCopy ?? 'Copy OTP'),
            style: TextButton.styleFrom(
              foregroundColor: ds.brandText,
              minimumSize: const Size(DsSize.tapTarget, DsSize.tapTarget),
            ),
          ),
        ),
        if (data.storeName != null) ...[
          Divider(height: DsSpace.lg, color: ds.divider),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(TablerIcons.building_store, size: 20, color: ds.textMuted),
              const SizedBox(width: DsSpace.sm),
              Expanded(child: Text(data.storeName!.toStoreDisplayName(), style: DsText.label(ds))),
            ],
          ),
        ],
        if (data.storeAddress != null) ...[
          const SizedBox(height: DsSpace.xs),
          InkWell(
            borderRadius: DsRadius.tileAll,
            onTap: () => _copyAddress(context, data.storeAddress!),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(TablerIcons.map_pin, size: 20, color: ds.textMuted),
                  const SizedBox(width: DsSpace.sm),
                  Expanded(child: Text(data.storeAddress!, style: DsText.body(ds))),
                  const SizedBox(width: DsSpace.sm),
                  Icon(TablerIcons.copy, size: 16, color: ds.textMuted),
                ],
              ),
            ),
          ),
        ],
        if (hasPhone || hasCoords) ...[
          const SizedBox(height: DsSpace.sm),
          Row(
            children: [
              if (hasPhone)
                Expanded(
                  child: DsButton(
                    label: l10n?.pickupCallStore ?? 'Call store',
                    icon: TablerIcons.phone,
                    variant: DsButtonVariant.outline,
                    onPressed: () => _callStore(context, data.storePhone!),
                  ),
                ),
              if (hasPhone && hasCoords) const SizedBox(width: DsSpace.sm),
              if (hasCoords)
                Expanded(
                  child: DsButton(
                    label: l10n?.pickupOpenMaps ?? 'Directions',
                    icon: TablerIcons.map_2,
                    variant: DsButtonVariant.outline,
                    onPressed: () => _openMaps(context, data.storeLatitude!, data.storeLongitude!),
                  ),
                ),
            ],
          ),
        ],
        if (data.pickupInstructions != null) ...[
          const SizedBox(height: DsSpace.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(DsSpace.md),
            decoration: BoxDecoration(color: ds.surfaceMuted, borderRadius: DsRadius.tileAll),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(TablerIcons.info_circle, size: 18, color: ds.textMuted),
                const SizedBox(width: DsSpace.sm),
                Expanded(child: Text(data.pickupInstructions!, style: DsText.subtitle(ds))),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
