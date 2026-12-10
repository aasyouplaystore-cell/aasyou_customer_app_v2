import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:aasyou/config/constant.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/l10n/app_localizations.dart';

import 'parcel_tracking.dart';
import 'package:aasyou/utils/store_name_display.dart';

/// Loads the raw GET /api/parcels/track/{token} body. Injectable for tests.
typedef ParcelTrackLoader = Future<dynamic> Function(String token);

Future<dynamic> _loadFromApi(String token) async {
  final response = await AppHelpers.apiBaseHelper
      .getAPICall('${AppConstant.baseUrl}parcels/track/${Uri.encodeComponent(token)}', {});
  return response?.data;
}

/// #123: tracking screen for `aasyou.com/parcel/<token>/` (Android App Link).
/// Same as the website: status steps, rider first name, ETA, COD amount.
/// Refreshes every 30 s until the parcel is delivered or cancelled.
class ParcelTrackPage extends StatefulWidget {
  const ParcelTrackPage({super.key, required this.token, this.loader});

  final String token;
  final ParcelTrackLoader? loader;

  @override
  State<ParcelTrackPage> createState() => _ParcelTrackPageState();
}

class _ParcelTrackPageState extends State<ParcelTrackPage> {
  static const Duration _pollEvery = Duration(seconds: 30);

  ParcelTracking? _parcel;
  bool _failed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    ParcelTracking? parcel;
    try {
      parcel = widget.token.isEmpty
          ? null
          : ParcelTracking.fromResponse(await (widget.loader ?? _loadFromApi)(widget.token));
    } catch (_) {
      parcel = null;
    }
    if (!mounted) return;
    setState(() {
      if (parcel != null) {
        _parcel = parcel;
        _failed = false;
      } else if (_parcel == null) {
        // Once a parcel is shown, a failed refresh keeps the last known state.
        _failed = true;
      }
    });
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    final parcel = _parcel;
    if (parcel == null || parcel.isFinal) return;
    _timer = Timer(_pollEvery, _load);
  }

  void _retry() {
    setState(() => _failed = false);
    _load();
  }

  String _statusLabel(AppLocalizations? l10n, String status) {
    switch (status) {
      case ParcelTracking.pending:
        return l10n?.parcelStatusPending ?? 'Finding a rider';
      case ParcelTracking.assigned:
        return l10n?.parcelStatusAssigned ?? 'Rider is on the way to pick it up';
      case ParcelTracking.pickedUp:
        return l10n?.parcelStatusPickedUp ?? 'On the way';
      case ParcelTracking.delivered:
        return l10n?.parcelStatusDelivered ?? 'Delivered';
      default:
        return l10n?.parcelStatusCancelled ?? 'Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final parcel = _parcel;

    Widget body;
    if (parcel != null) {
      body = _ParcelDetails(parcel: parcel, statusLabel: (s) => _statusLabel(l10n, s));
    } else if (_failed) {
      body = DsEmptyState(
        icon: Icons.inventory_2_outlined,
        title: l10n?.parcelLoadFailed ?? 'Parcel not found',
        actionLabel: l10n?.retry ?? 'Retry',
        onAction: _retry,
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: context.ds.bg,
      appBar: AppBar(title: Text(l10n?.parcelTrackTitle ?? 'Parcel tracking')),
      body: DsContent(
  maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
  child: body,
),
    );
  }
}

class _ParcelDetails extends StatelessWidget {
  const _ParcelDetails({required this.parcel, required this.statusLabel});

  final ParcelTracking parcel;
  final String Function(String status) statusLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final storeName = parcel.storeName.toStoreDisplayName();
    final headline = parcel.isReceive
        ? (l10n?.parcelForStore(storeName) ?? storeName)
        : (l10n?.parcelSentBy(storeName) ?? storeName);
    final allSteps = parcel.visibleSteps;
    final cancelled = parcel.status == ParcelTracking.cancelled;
    final steps = [for (final st in allSteps) if (st != ParcelTracking.cancelled) st];
    final current = allSteps.indexOf(parcel.status);
    final cod = parcel.codAmount;

    String? timeText(String step) {
      final t = parcel.timeOf(step);
      return t == null ? null : DateFormat('d MMM, h:mm a').format(t);
    }

    final timeline = DsOrderTimeline(steps: [
      for (var i = 0; i < steps.length; i++)
        DsTimelineStep(
          title: statusLabel(steps[i]),
          subtitle: i <= current ? timeText(steps[i]) : null,
          state: cancelled
              ? DsStepState.done
              : (i < current || (i == current && parcel.isFinal)
                  ? DsStepState.done
                  : (i == current ? DsStepState.current : DsStepState.upcoming)),
        ),
    ]);

    return ListView(
      padding: const EdgeInsets.all(DsSpace.lg),
      children: [
        if (parcel.storeLogo != null)
          Center(
            child: ClipOval(
              child: Image.network(
                parcel.storeLogo!,
                width: 64,
                height: 64,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        const SizedBox(height: DsSpace.sm),
        Semantics(
          header: true,
          child: Text(
            headline,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.25, color: ds.textStrong),
          ),
        ),
        const SizedBox(height: DsSpace.lg),
        if (parcel.riderFirstName != null || parcel.etaMinutes != null) ...[
          DsCard(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                  child: Icon(Icons.delivery_dining, size: 26, color: ds.brandText),
                ),
                const SizedBox(width: DsSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (parcel.riderFirstName != null)
                        Text(
                          l10n?.parcelRider(parcel.riderFirstName!) ?? parcel.riderFirstName!,
                          style: DsText.cardTitle(ds),
                        ),
                      if (parcel.etaMinutes != null)
                        Text(
                          l10n?.parcelEta(parcel.etaMinutes!) ?? '~${parcel.etaMinutes} min',
                          style: DsText.subtitle(ds),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DsSpace.md),
        ],
        DsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (cancelled) ...[
                DsStatusPill(
                  label: [statusLabel(ParcelTracking.cancelled), if (timeText(ParcelTracking.cancelled) != null) timeText(ParcelTracking.cancelled)!]
                      .join(' · '),
                  tone: DsTone.error,
                  icon: Icons.close_rounded,
                ),
                const SizedBox(height: DsSpace.lg),
              ],
              timeline,
            ],
          ),
        ),
        if (cod != null) ...[
          const SizedBox(height: DsSpace.md),
          DsCard(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                  child: Icon(Icons.account_balance_wallet_outlined, size: 24, color: ds.brandText),
                ),
                const SizedBox(width: DsSpace.md),
                Expanded(
                  child: Text(
                    parcel.codPaid
                        ? (l10n?.parcelCodPaid(ParcelTracking.rupees(cod)) ?? ParcelTracking.rupees(cod))
                        : (l10n?.parcelCodDue(ParcelTracking.rupees(cod)) ?? ParcelTracking.rupees(cod)),
                    style: DsText.label(ds),
                  ),
                ),
                if (parcel.codPaid) Icon(Icons.check_circle, color: ds.success),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
