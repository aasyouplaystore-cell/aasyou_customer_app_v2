import 'package:flutter/widgets.dart';

import 'package:aasyou/l10n/app_localizations.dart';

/// `context.l10n`: the app strings, for the ds kit (the vendor kit reads its strings the same way).
/// Falls back to English when a widget is pumped without the app's localization delegates (widget tests).
extension DsL10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}
