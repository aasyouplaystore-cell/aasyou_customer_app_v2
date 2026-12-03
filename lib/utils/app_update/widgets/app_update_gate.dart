import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/app_update_bloc.dart';
import '../bloc/app_update_event.dart';
import '../bloc/app_update_state.dart';
import '../model/update_config.dart';
import 'app_update_dialog.dart';

/// What the splash does with the update check (#164). The splash routes
/// nowhere until this says [proceed].
enum LaunchUpdateAction {
  /// No answer yet: stay on the splash.
  wait,

  /// No update, the check failed (fail open), or the soft prompt was handled.
  proceed,

  /// A newer version exists: show the "Update / Later" dialog once.
  showSoftUpdate,

  /// Must update: stay on the splash; [AppUpdateGate] blocks the app.
  holdForForcedUpdate,
}

LaunchUpdateAction launchUpdateActionFor(
  AppUpdateState state, {
  required bool softUpdateShown,
}) {
  if (state is AppUpdateFailed) return LaunchUpdateAction.proceed;
  if (state is! AppUpdateConfigLoaded) return LaunchUpdateAction.wait;
  if (!state.isUpdateAvailable) return LaunchUpdateAction.proceed;
  if (state.isForced) return LaunchUpdateAction.holdForForcedUpdate;
  return softUpdateShown
      ? LaunchUpdateAction.proceed
      : LaunchUpdateAction.showSoftUpdate;
}

/// App-wide force-update block (#164), placed in `MaterialApp.builder` above
/// the navigator. While the server says the installed version is below its
/// minimum, the whole app sits behind the "Update required" dialog: no route,
/// deep link or notification underneath can be reached, and Back only leaves
/// the app. Every resume asks the server again, so an install that is new
/// enough (or a lowered minimum) gets in.
class AppUpdateGate extends StatefulWidget {
  const AppUpdateGate({super.key, required this.child});

  final Widget child;

  @override
  State<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends State<AppUpdateGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    final bloc = context.read<AppUpdateBloc>();
    if (isForcedUpdateState(bloc.state)) bloc.add(CheckAppUpdate());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppUpdateBloc, AppUpdateState>(
      builder: (context, state) {
        final forced = isForcedUpdateState(state);
        return Stack(
          fit: StackFit.expand,
          children: [
            ExcludeFocus(
              excluding: forced,
              child: ExcludeSemantics(
                excluding: forced,
                child: IgnorePointer(ignoring: forced, child: widget.child),
              ),
            ),
            if (forced)
              Positioned.fill(
                child: ForceUpdateBlocker(
                  config: (state as AppUpdateConfigLoaded).config,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The existing update dialog, forced (no "Later"), on a barrier that cannot
/// be dismissed.
class ForceUpdateBlocker extends StatelessWidget {
  const ForceUpdateBlocker({super.key, required this.config});

  final UpdateConfig config;

  static void _stay() {}

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ModalBarrier(dismissible: false, color: Colors.black54),
        AppUpdateDialog(config: config, isForced: true, onLater: _stay),
      ],
    );
  }
}
