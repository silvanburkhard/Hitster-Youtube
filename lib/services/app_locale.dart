import 'package:flutter/widgets.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

/// Deutsch, wenn die Hauptsprache des Geräts (Schweizer-)Deutsch ist, sonst
/// Englisch. Weitere Sprachen in der Liste des Geräts zählen bewusst nicht.
Locale resolveAppLocale(List<Locale>? preferred, [Iterable<Locale>? _]) {
  final main = preferred?.firstOrNull?.languageCode;
  return Locale(main == 'de' || main == 'gsw' ? 'de' : 'en');
}

/// In den Einstellungen gewählte Sprache; null = wie das Gerät.
final chosenLocale = ValueNotifier<Locale?>(null);

/// Texte für Stellen ohne [BuildContext].
AppLocalizations get currentL10n => lookupAppLocalizations(
  chosenLocale.value ??
      resolveAppLocale(WidgetsBinding.instance.platformDispatcher.locales),
);

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
