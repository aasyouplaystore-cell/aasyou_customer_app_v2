import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/connectivity_service.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/widgets/ds/ds.dart';

class NoInternetConnection extends StatefulWidget {
  const NoInternetConnection({super.key});

  @override
  State<NoInternetConnection> createState() => _NoInternetConnectionState();
}

class _NoInternetConnectionState extends State<NoInternetConnection> {
  bool _isChecking = false;
  String? _errorMessage;

  Future<void> _handleRetry() async {
    if (_isChecking) {
      return;
    }

    setState(() {
      _isChecking = true;
      _errorMessage = null;
    });

    final connectivityService = ConnectivityService();
    bool isOnline = false;

    try {
      isOnline = await connectivityService.refreshStatus();
    } catch (error) {
      debugPrint('NoInternetConnection: retry check failed - $error');
    }

    if (!mounted) {
      return;
    }

    if (isOnline) {
      final router = GoRouter.of(context);
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(AppRoutes.splashScreen);
      }
      return;
    }

    setState(() {
      _isChecking = false;
      _errorMessage = AppLocalizations.of(context)?.cmnStillOffline ??
          'Still offline. Please check your connection and try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    return Scaffold(
      backgroundColor: ds.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: DsLayout.pageInsets(context, top: DsSpace.xxl, bottom: DsSpace.xxl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: Image.asset(
                    'assets/images/empty-states/no-internet-connection.png',
                    height: 190,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                      child: Icon(Icons.wifi_off_rounded, color: ds.brandText, size: 56),
                    ),
                  ),
                ),
                const SizedBox(height: DsSpace.xxl),
                Semantics(
                  header: true,
                  child: Text(
                    l10n?.noInternetConnection ?? 'No Internet Connection',
                    style: DsText.stat(ds),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: DsSpace.sm),
                Text(
                  l10n?.cmnOfflineDescription ??
                      'It seems you’re offline. Please check your network and try again.',
                  style: DsText.body(ds).copyWith(color: ds.textMuted, height: 1.5),
                  textAlign: TextAlign.center,
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: DsSpace.lg),
                  DsStatusCard(
                    icon: Icons.wifi_off_rounded,
                    title: _errorMessage!,
                    tone: DsTone.error,
                  ),
                ],
                const SizedBox(height: DsSpace.xxl),
                DsButton(
                  height: 52,
                  expand: false,
                  icon: _isChecking ? null : Icons.refresh_rounded,
                  loading: _isChecking,
                  label: _isChecking
                      ? (l10n?.cmnChecking ?? 'Checking…')
                      : (l10n?.retry ?? 'Retry'),
                  onPressed: _isChecking ? null : _handleRetry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
