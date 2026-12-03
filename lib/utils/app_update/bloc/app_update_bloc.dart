import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repo/app_version_repository.dart';
import 'app_update_event.dart';
import 'app_update_state.dart';
import '../model/update_config.dart';

class AppUpdateBloc extends Bloc<AppUpdateEvent, AppUpdateState> {
  /// #164: the splash waits for this check before it routes anywhere, so it
  /// has its own limit; past it the app fails open.
  static const Duration checkTimeout = Duration(seconds: 6);

  final AppVersionRepository _repository;
  final Duration _timeout;

  AppUpdateBloc({
    AppVersionRepository? repository,
    Duration? timeout,
  })  : _repository = repository ?? AppVersionRepository(),
        _timeout = timeout ?? checkTimeout,
        super(AppUpdateInitial()) {
    on<CheckAppUpdate>(_onCheckAppUpdate);
  }

  Future<void> _onCheckAppUpdate(
      CheckAppUpdate event, Emitter<AppUpdateState> emit) async {
    // A re-check while a force update is showing (on resume) keeps the block
    // up until there is a new answer, and keeps it when there is none.
    final wasForced = isForcedUpdateState(state);
    if (!wasForced) emit(AppUpdateLoading());
    try {
      final config = await _repository.fetchUpdateConfig().timeout(_timeout);
      log('[AppUpdateBloc] config status: ${config.status}');

      if (config.status == UpdateStatus.upToDate) {
        emit(AppUpdateConfigLoaded(
          config: config,
          isForced: false,
          isUpdateAvailable: false,
        ));
      } else {
        emit(AppUpdateConfigLoaded(
          config: config,
          isForced: config.status == UpdateStatus.forceUpdate,
          isUpdateAvailable: true,
        ));
      }
    } catch (e) {
      log('[AppUpdateBloc] Error: $e');
      if (wasForced) return;
      // Launch check: fail open.
      emit(AppUpdateFailed(error: e.toString()));
    }
  }
}

/// True while the app must stay blocked behind the "Update required" screen.
bool isForcedUpdateState(AppUpdateState state) =>
    state is AppUpdateConfigLoaded &&
    state.isUpdateAvailable &&
    state.isForced;
