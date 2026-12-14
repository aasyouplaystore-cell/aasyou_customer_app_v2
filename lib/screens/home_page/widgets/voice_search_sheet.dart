// Home voice search (owner, 15 Dec 2026: "Search me jo mic laga h vo bhi kam nhi kr rha h"): the mic on the home
// search bar listens in a bottom sheet and hands what was said to the shop search. The pure picks below are
// unit-tested in test/home_voice_search_test.dart; the recognizer is injectable so the sheet is too.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Why the sheet stopped listening without a result.
enum VoiceSearchProblem { permissionDenied, unavailable, offline, noMatch }

/// The recognizer languages to try, best first. The shop search matches the Latin shop names in the database,
/// so an English or Hinglish app asks Indian English first (Hinglish comes back in Latin letters); a Hindi app
/// asks Hindi first. Each falls back to the other.
List<String> voiceLocalePreference(Locale appLocale) {
  final hindiScript = appLocale.languageCode == 'hi' && appLocale.scriptCode != 'Latn';
  return hindiScript ? const ['hi_IN', 'en_IN'] : const ['en_IN', 'hi_IN'];
}

/// The first of [preferred] the phone can recognise (ids come as `hi_IN` or `hi-IN`), as the phone spells it;
/// null = the phone's default language.
String? pickVoiceLocale(Iterable<String> available, List<String> preferred) {
  String norm(String id) => id.replaceAll('-', '_').toLowerCase();
  final byNorm = {for (final id in available) norm(id): id};
  for (final want in preferred) {
    final hit = byNorm[norm(want)];
    if (hit != null) return hit;
  }
  return null;
}

/// A recognizer error (`error_permission`, `error_no_match`, `error_network`, ...) as what to tell the customer.
VoiceSearchProblem voiceProblemFor(String error) {
  final e = error.toLowerCase();
  if (e.contains('permission')) return VoiceSearchProblem.permissionDenied;
  if (e.contains('network') || e.contains('server')) return VoiceSearchProblem.offline;
  if (e.contains('not_available') || e.contains('unavailable') || e.contains('recognizer_busy')) {
    return VoiceSearchProblem.unavailable;
  }
  return VoiceSearchProblem.noMatch;
}

/// The phone's speech recognizer, behind an interface so tests need no platform channel.
abstract class VoiceRecognizer {
  /// False when speech recognition cannot be used (no permission, no recognizer on the phone).
  Future<bool> initialize({
    required void Function(String error) onError,
    required void Function(String status) onStatus,
  });

  Future<List<String>> localeIds();

  Future<void> listen({String? localeId, required void Function(String words, bool isFinal) onResult});

  Future<void> cancel();

  Future<bool> micPermissionGranted();
}

/// [VoiceRecognizer] on the `speech_to_text` plugin.
class SpeechToTextVoiceRecognizer implements VoiceRecognizer {
  SpeechToTextVoiceRecognizer([SpeechToText? speech]) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;

  @override
  Future<bool> initialize({
    required void Function(String error) onError,
    required void Function(String status) onStatus,
  }) async {
    void error(SpeechRecognitionError e) => onError(e.errorMsg);
    final ok = await _speech.initialize(onError: error, onStatus: onStatus);
    // SpeechToText is one shared instance and keeps the listeners of its first initialize; take them over.
    _speech.errorListener = error;
    _speech.statusListener = onStatus;
    return ok;
  }

  @override
  Future<List<String>> localeIds() async => [for (final l in await _speech.locales()) l.localeId];

  @override
  Future<void> listen({String? localeId, required void Function(String words, bool isFinal) onResult}) =>
      _speech.listen(
        onResult: (SpeechRecognitionResult r) => onResult(r.recognizedWords, r.finalResult),
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          listenFor: const Duration(seconds: 20),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.search,
        ),
      );

  @override
  Future<void> cancel() => _speech.cancel();

  @override
  Future<bool> micPermissionGranted() async => (await Permission.microphone.status).isGranted;
}

/// Listens once and returns what was said (trimmed, non-empty), or null when the customer closed the sheet.
Future<String?> showVoiceSearchSheet(BuildContext context, {VoiceRecognizer? recognizer}) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => VoiceSearchSheet(recognizer: recognizer ?? SpeechToTextVoiceRecognizer()),
  );
}

/// The listening sheet: a mic, "Listening..." and the words as they come; on a problem a friendly line and
/// Try again (plus Open settings when the microphone permission is off).
class VoiceSearchSheet extends StatefulWidget {
  const VoiceSearchSheet({super.key, required this.recognizer, this.openSettings = openAppSettings});

  final VoiceRecognizer recognizer;

  /// Opens the app's settings page (permission_handler); injected by tests.
  final Future<bool> Function() openSettings;

  @override
  State<VoiceSearchSheet> createState() => _VoiceSearchSheetState();
}

class _VoiceSearchSheetState extends State<VoiceSearchSheet> {
  String _words = '';
  VoiceSearchProblem? _problem;
  bool _listening = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    // After the first frame: _start reads the app locale from the context.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_start());
    });
  }

  @override
  void dispose() {
    if (!_finished) unawaited(widget.recognizer.cancel().catchError((_) {}));
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _words = '';
      _problem = null;
      _listening = false;
    });
    final r = widget.recognizer;
    final preferred = voiceLocalePreference(Localizations.localeOf(context));
    bool ok;
    try {
      ok = await r.initialize(onError: _onError, onStatus: _onStatus);
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    if (!ok) {
      bool granted;
      try {
        granted = await r.micPermissionGranted();
      } catch (_) {
        granted = true;
      }
      if (mounted) _fail(granted ? VoiceSearchProblem.unavailable : VoiceSearchProblem.permissionDenied);
      return;
    }
    String? localeId;
    try {
      localeId = pickVoiceLocale(await r.localeIds(), preferred);
    } catch (_) {
      localeId = null;
    }
    if (!mounted) return;
    setState(() => _listening = true);
    try {
      await r.listen(localeId: localeId, onResult: _onResult);
    } catch (_) {
      if (mounted) _fail(VoiceSearchProblem.unavailable);
    }
  }

  void _fail(VoiceSearchProblem problem) {
    if (_finished) return;
    setState(() {
      _listening = false;
      _problem = problem;
    });
  }

  void _onResult(String words, bool isFinal) {
    if (!mounted || _finished) return;
    setState(() => _words = words);
    if (isFinal) _finish();
  }

  void _onStatus(String status) {
    if (!mounted || _finished) return;
    // "done" comes after the last result; "notListening" can come before it.
    if (status != 'done') return;
    if (_words.trim().isNotEmpty) {
      _finish();
    } else if (_problem == null) {
      _fail(VoiceSearchProblem.noMatch);
    }
  }

  void _onError(String error) {
    if (!mounted || _finished) return;
    _fail(voiceProblemFor(error));
  }

  void _finish() {
    final words = _words.trim();
    if (_finished || words.isEmpty) return;
    _finished = true;
    Navigator.of(context).pop(words);
  }

  String _problemText(AppLocalizations? l10n, VoiceSearchProblem problem) => switch (problem) {
        VoiceSearchProblem.permissionDenied =>
          l10n?.voiceSearchPermissionDenied ?? 'Allow microphone access to search by voice.',
        VoiceSearchProblem.unavailable =>
          l10n?.voiceSearchUnavailable ?? 'Voice search is not available on this phone.',
        VoiceSearchProblem.offline => l10n?.noInternetConnection ?? 'No internet connection',
        VoiceSearchProblem.noMatch => l10n?.voiceSearchNoMatch ?? "Didn't catch that. Please try again.",
      };

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final problem = _problem;
    final title = problem != null ? _problemText(l10n, problem) : (l10n?.listening ?? 'Listening...');
    final words = _words.trim();
    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.xl, 0, DsSpace.xl, DsSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: problem != null ? ds.surfaceMuted : ds.brandSoft,
              border: Border.all(color: _listening ? ds.brand : ds.divider, width: _listening ? 4 : 1),
            ),
            child: Icon(
              problem == null ? TablerIcons.microphone : TablerIcons.microphone_off,
              size: 34,
              color: problem == null ? ds.brand : ds.textMuted,
            ),
          ),
          const SizedBox(height: DsSpace.lg),
          Semantics(
            liveRegion: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: DsText.body(ds).copyWith(fontSize: 17, fontWeight: FontWeight.w700, color: ds.textStrong),
            ),
          ),
          const SizedBox(height: DsSpace.sm),
          Text(
            words.isNotEmpty ? '"$words"' : (l10n?.voiceSearchHint ?? 'Say a shop, market or product name'),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: DsText.body(ds).copyWith(color: words.isNotEmpty ? ds.textStrong : ds.textMuted),
          ),
          const SizedBox(height: DsSpace.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: DsSpace.sm,
            runSpacing: DsSpace.sm,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n?.cancel ?? 'Cancel'),
              ),
              if (problem == VoiceSearchProblem.permissionDenied)
                OutlinedButton(
                  onPressed: () => unawaited(widget.openSettings()),
                  child: Text(l10n?.openSettings ?? 'Open Settings'),
                ),
              if (problem != null)
                FilledButton.icon(
                  onPressed: _start,
                  icon: const Icon(TablerIcons.microphone, size: 18),
                  label: Text(l10n?.voiceSearchTryAgain ?? 'Try again'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
