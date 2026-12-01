import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:aasyou/config/notification_service.dart';
import 'package:aasyou/services/store_referral/store_referral_service.dart';

class AppStartupListener extends StatefulWidget {
  const AppStartupListener({super.key, required this.child});

  final Widget child;

  @override
  State<AppStartupListener> createState() => _AppStartupListenerState();
}

class _AppStartupListenerState extends State<AppStartupListener> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeStartupServices();
    });
  }

  Future<void> _initializeStartupServices() async {
    if (_initialized || !mounted) return;
    _initialized = true;
    _startStoreReferrals();
    await NotificationService().initFirebaseMessaging(context);
  }

  /// Sends a store QR referral kept from before login as soon as the
  /// customer logs in (G3). Never blocks or breaks start-up.
  void _startStoreReferrals() {
    try {
      GetIt.instance<StoreReferralService>().start();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
