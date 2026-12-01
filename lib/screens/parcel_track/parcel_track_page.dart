import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import 'package:aasyou/config/constant.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/theme.dart';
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
      body = Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inventory_2_outlined, size: 40.r, color: Colors.grey),
              SizedBox(height: 8.h),
              Text(
                l10n?.parcelLoadFailed ?? 'Parcel not found',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              TextButton(onPressed: _retry, child: Text(l10n?.retry ?? 'Retry')),
            ],
          ),
        ),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n?.parcelTrackTitle ?? 'Parcel tracking')),
      body: body,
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
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7);
    final storeName = parcel.storeName.toStoreDisplayName();
    final headline = parcel.isReceive
        ? (l10n?.parcelForStore(storeName) ?? storeName)
        : (l10n?.parcelSentBy(storeName) ?? storeName);
    final steps = parcel.visibleSteps;
    final current = steps.indexOf(parcel.status);
    final cod = parcel.codAmount;

    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [
        if (parcel.storeLogo != null)
          Center(
            child: ClipOval(
              child: Image.network(
                parcel.storeLogo!,
                width: 56.r,
                height: 56.r,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        SizedBox(height: 8.h),
        Text(
          headline,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 12.h),
        if (parcel.riderFirstName != null || parcel.etaMinutes != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.delivery_dining, color: AppTheme.primaryColor),
              title: parcel.riderFirstName != null
                  ? Text(l10n?.parcelRider(parcel.riderFirstName!) ?? parcel.riderFirstName!)
                  : null,
              subtitle: parcel.etaMinutes != null
                  ? Text(l10n?.parcelEta(parcel.etaMinutes!) ?? '~${parcel.etaMinutes} min')
                  : null,
            ),
          ),
        Card(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                for (var i = 0; i < steps.length; i++)
                  _StepRow(
                    label: statusLabel(steps[i]),
                    time: i <= current ? parcel.timeOf(steps[i]) : null,
                    reached: i <= current,
                    done: i < current || (i == current && parcel.isFinal),
                    cancelled: steps[i] == ParcelTracking.cancelled,
                    last: i == steps.length - 1,
                    muted: muted,
                  ),
              ],
            ),
          ),
        ),
        if (cod != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_balance_wallet_outlined, color: AppTheme.primaryColor),
              title: Text(
                parcel.codPaid
                    ? (l10n?.parcelCodPaid(ParcelTracking.rupees(cod)) ?? ParcelTracking.rupees(cod))
                    : (l10n?.parcelCodDue(ParcelTracking.rupees(cod)) ?? ParcelTracking.rupees(cod)),
              ),
              trailing: parcel.codPaid ? const Icon(Icons.check_circle, color: Colors.green) : null,
            ),
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.time,
    required this.reached,
    required this.done,
    required this.cancelled,
    required this.last,
    required this.muted,
  });

  final String label;
  final DateTime? time;
  final bool reached;
  final bool done;
  final bool cancelled;
  final bool last;
  final Color? muted;

  @override
  Widget build(BuildContext context) {
    final Color dot = cancelled
        ? Colors.red
        : done
            ? Colors.green
            : reached
                ? AppTheme.primaryColor
                : Colors.grey.shade300;
    final IconData icon = cancelled
        ? Icons.close
        : done
            ? Icons.check
            : Icons.circle;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 12.r,
                backgroundColor: dot,
                child: Icon(icon, size: 14.r, color: Colors.white),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    color: done ? Colors.green : Colors.grey.shade300,
                  ),
                ),
            ],
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: reached ? FontWeight.w600 : FontWeight.w400,
                      color: reached ? null : muted,
                    ),
                  ),
                  if (time != null)
                    Text(
                      DateFormat('d MMM, h:mm a').format(time!),
                      style: TextStyle(fontSize: 12.sp, color: muted),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
