
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:aasyou/model/user_data_model/user_data_model.dart';

import 'app_locales.dart';

class Global {
  static const String _boxName = 'UserDataBox';
  static const String _userKey = 'UserData';

  static UserDataModel? _userData;

  static final ValueNotifier<String?> tokenNotifier = ValueNotifier<String?>(null);

  /// Emits the latest [UserDataModel] whenever it is set or cleared.
  static final ValueNotifier<UserDataModel?> userDataNotifier =
      ValueNotifier<UserDataModel?>(null);

  static String? get token => tokenNotifier.value ?? _userData?.token;

  static set token(String? value) {
    tokenNotifier.value = value;
  }

  /// Initialize Hive data (user)
  static Future<void> initialize() async {
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(UserDataModelAdapter());
    }
    Box box = await Hive.openBox<UserDataModel>(_boxName);
    _userData = box.get(_userKey);
    userDataNotifier.value = _userData;
  }

  // ---------------- App Preferences (stored separately) ----------------
  static const String _prefsBoxName = 'AppPrefsBox';
  static const String _isFirstTimeKey = 'isFirstTime';
  static const String _languageKey = 'appLanguage';
  static bool? _isFirstTime;

  /// Device-level language choice (en / hi / hi_Latn). Kept in the prefs
  /// box, not in [UserDataModel], so a choice made before login survives
  /// login and logout. Null until the user picks a language.
  static String? _savedLanguage;

  /// Initialize preferences (should be called after Hive.initFlutter())
  static Future<void> initializePrefs() async {
    try {
      final Box prefsBox = await Hive.openBox(_prefsBoxName);
      _isFirstTime =
          prefsBox.get(_isFirstTimeKey, defaultValue: true) as bool? ?? true;
      _firstLaunchAtBoot = _isFirstTime!;
      final saved = prefsBox.get(_languageKey);
      _savedLanguage = saved is String && saved.isNotEmpty ? saved : null;
    } catch (e) {
      debugPrint('❌ Failed to initialize prefs: $e');
      _isFirstTime = true;
    }
  }

  static bool _firstLaunchAtBoot = false;

  /// True when this run is the app's very first launch on the device.
  /// Snapshot taken at start-up: the splash clears [isFirstTime] within a
  /// second, before anything later in the run can ask. False when the prefs
  /// box could not be read (unknown is treated as "not first").
  static bool get isFirstLaunchAtBoot => _firstLaunchAtBoot;

  /// True once the user has picked a language (first-launch picker or
  /// settings). The first-launch picker shows while this is false.
  static bool get hasChosenLanguage => _savedLanguage != null;

  /// Get whether this is the first time the user launched the app.
  static bool get isFirstTime => _isFirstTime ?? true;

  /// Set the first-time flag and persist it.
  static Future<void> setIsFirstTime(bool value) async {
    final Box prefsBox = await Hive.openBox(_prefsBoxName);
    await prefsBox.put(_isFirstTimeKey, value);
    _isFirstTime = value;
  }

  /// Save full user data
  static Future<void> setUserData(UserDataModel userData) async {
    Box box = await Hive.openBox<UserDataModel>(_boxName);
    await box.put(_userKey, userData);
    _userData = userData;
    token = userData.token;
    userDataNotifier.value = userData;
  }

  /// Clear user data
  static Future<void> clearUserData() async {
    Box box = await Hive.openBox<UserDataModel>(_boxName);
    await box.delete(_userKey);
    _userData = null;
    token = null;
    userDataNotifier.value = null;
  }

  /// Get current user (sync, cached)
  static UserDataModel? get userData => _userData;

  // /// Get token directly

  /// Current app language: en, hi or hi_Latn. The device choice wins; an
  /// older install that only stored it on the user record still gets it;
  /// a removed language (ar / fr / gu / te) falls back to English.
  static String get currentLanguage =>
      AppLocales.normalize(_savedLanguage ?? _userData?.language);

  /// Save the language choice on the device (works before login) and on the
  /// cached user record when someone is logged in.
  static Future<void> setLanguage(String languageCode) async {
    final code = AppLocales.normalize(languageCode);
    try {
      final Box prefsBox = await Hive.openBox(_prefsBoxName);
      await prefsBox.put(_languageKey, code);
    } catch (_) {
      // Prefs box unavailable: the choice still applies for this session.
    }
    _savedLanguage = code;
    if (_userData == null) return;
    final updatedUser = _userData!.copyWith(language: code);
    await setUserData(updatedUser);
  }

  /// Supported languages, in display order. `nativeName` is how the
  /// language is written in the list; `sample` is a short line in that
  /// language so a reader can tell Hindi and Hinglish apart at a glance.
  static List<Map<String, String>> get supportedLanguages => const [
        {
          'code': AppLocales.english,
          'name': 'English',
          'nativeName': 'English',
          'sample': 'Order, pay and track in English',
        },
        {
          'code': AppLocales.hindi,
          'name': 'Hindi',
          'nativeName': 'हिंदी',
          'sample': 'ऑर्डर करें, पेमेंट करें, सब हिंदी में',
        },
        {
          'code': AppLocales.hinglish,
          'name': 'Hinglish',
          'nativeName': 'Hinglish',
          'sample': 'Order karo, payment karo, sab Hinglish mein',
        },
      ];

  /// Convert languageCode -> Locale
  static Locale getLocaleFromLanguage(String languageCode) =>
      AppLocales.localeFor(languageCode);

  /// Convert Locale -> languageCode
  static String getLanguageFromLocale(Locale locale) =>
      AppLocales.codeFor(locale);
}
