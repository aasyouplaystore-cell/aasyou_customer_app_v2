import 'dart:io';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/search_page/view/search_page.dart' show SearchPopUp;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Voice search for the store page's "Search in SHOP NAME" field: the search page's speech_to_text flow (same
/// permission requests, same "Speak now" dialog [SearchPopUp], same listen settings), started from the mic in
/// the field. Nothing is asked for until the mic is tapped. The recognised words go to [onResult].
class StoreVoiceSearch {
  StoreVoiceSearch({required this.onResult});

  final ValueChanged<String> onResult;

  final SpeechToText _speech = SpeechToText();
  final ValueNotifier<bool> _listening = ValueNotifier<bool>(false);
  bool _ready = false;
  bool _dialogOpen = false;
  bool _disposed = false;
  String _words = '';
  BuildContext? _dialogContext;

  // The search page's settings (search_page.dart), with its listen durations / locale moved into the options.
  final SpeechListenOptions _options = SpeechListenOptions(
    onDevice: false,
    listenMode: ListenMode.confirmation,
    cancelOnError: true,
    partialResults: true,
    autoPunctuation: true,
    enableHapticFeedback: true,
    listenFor: const Duration(seconds: 30),
    pauseFor: const Duration(seconds: 3),
    localeId: 'en_US',
  );

  Future<bool> _ensureReady() async {
    if (_ready) return true;
    bool granted = false;
    if (Platform.isAndroid) {
      final mic = await Permission.microphone.request();
      final speech = await Permission.speech.request();
      granted = mic == PermissionStatus.granted && speech == PermissionStatus.granted;
    } else if (Platform.isIOS) {
      granted = await Permission.microphone.request() == PermissionStatus.granted;
    }
    if (!granted) return false;
    try {
      _ready = await _speech.initialize(
        onStatus: _onStatus,
        onError: (_) => _setListening(false),
      );
    } catch (_) {
      _ready = false;
    }
    return _ready;
  }

  /// Mic tapped: listen in the "Speak now" dialog, or say the microphone is unavailable.
  Future<void> start(BuildContext context) async {
    if (_dialogOpen || _speech.isListening) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final unavailable = AppLocalizations.of(context)?.microphoneUnavailable ?? 'Microphone unavailable';
    if (!await _ensureReady()) {
      messenger?.showSnackBar(SnackBar(content: Text(unavailable)));
      return;
    }
    if (!context.mounted || _disposed) return;
    _dialogOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        _dialogContext = dialogContext;
        return SearchPopUp(isListening: _listening, onRetry: _listen, onClose: _close);
      },
    ).then((_) {
      _dialogOpen = false;
      _dialogContext = null;
      _stop();
    });
    _listen();
  }

  Future<void> _listen() async {
    if (_speech.isListening) await _speech.stop();
    _words = '';
    _setListening(true);
    try {
      await _speech.listen(onResult: _onResult, listenOptions: _options);
    } catch (_) {
      _setListening(false);
    }
  }

  void _onResult(SpeechRecognitionResult result) {
    _words = result.recognizedWords;
    if (result.finalResult && _words.trim().isNotEmpty) _finish();
  }

  void _onStatus(String status) {
    if (status != 'notListening' && status != 'done') return;
    _setListening(false);
    // iOS may end without a final result; use what was heard.
    if (_dialogOpen && _words.trim().isNotEmpty) _finish();
  }

  void _finish() {
    final words = _words.trim();
    _words = '';
    _close();
    if (words.isNotEmpty && !_disposed) onResult(words);
  }

  void _close() {
    _stop();
    final dialogContext = _dialogContext;
    if (_dialogOpen && dialogContext != null && dialogContext.mounted) Navigator.of(dialogContext).pop();
  }

  void _stop() {
    if (_speech.isListening) _speech.stop();
    _setListening(false);
  }

  void _setListening(bool value) {
    if (!_disposed) _listening.value = value;
  }

  void dispose() {
    _stop();
    _disposed = true;
    _listening.dispose();
  }
}
