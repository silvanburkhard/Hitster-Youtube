import 'dart:ui';

import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Einstellungen des Users, dauerhaft auf dem Gerät gespeichert.
class AppSettings {
  AppSettings._(this._prefs);

  static late AppSettings instance;

  static Future<void> load() async {
    instance = AppSettings._(await SharedPreferences.getInstance());
    chosenLocale.value = switch (instance.language) {
      '' => null,
      final language => Locale(language),
    };
  }

  final SharedPreferences _prefs;

  /// Kürzel der gewählten Sprache; leer = wie das Gerät.
  String get language => _prefs.getString('language') ?? '';
  set language(String value) {
    _prefs.setString('language', value);
    chosenLocale.value = value.isEmpty ? null : Locale(value);
  }

  bool get autoPlay => _prefs.getBool('autoPlay') ?? true;
  set autoPlay(bool value) => _prefs.setBool('autoPlay', value);

  /// Sekunden bis zur automatischen Pause; 0 = ganzer Song.
  int get playSeconds => _prefs.getInt('playSeconds') ?? 0;
  set playSeconds(int value) => _prefs.setInt('playSeconds', value);

  /// Balken mit der Restzeit; wirkt nur mit begrenzter Spielzeit.
  bool get showRemainingTime => _prefs.getBool('showRemainingTime') ?? true;
  set showRemainingTime(bool value) =>
      _prefs.setBool('showRemainingTime', value);

  bool get showSolutionButton => _prefs.getBool('showSolutionButton') ?? true;
  set showSolutionButton(bool value) =>
      _prefs.setBool('showSolutionButton', value);

  /// Display in der ganzen App anlassen, nicht nur während ein Song läuft.
  bool get keepScreenOn => _prefs.getBool('keepScreenOn') ?? false;
  set keepScreenOn(bool value) => _prefs.setBool('keepScreenOn', value);

  bool get vibrateOnScan => _prefs.getBool('vibrateOnScan') ?? true;
  set vibrateOnScan(bool value) => _prefs.setBool('vibrateOnScan', value);

  /// Spürbare Rückmeldung beim Verschieben der Karten im Solo-Modus.
  bool get haptics => _prefs.getBool('haptics') ?? true;
  set haptics(bool value) => _prefs.setBool('haptics', value);

  /// Hat schon Karten im Solo-Modus gelegt und braucht keine Hinweise mehr.
  bool get knowsSolo => _prefs.getBool('knowsSolo') ?? false;
  set knowsSolo(bool value) => _prefs.setBool('knowsSolo', value);

  /// Führt das Handy in der Tischmitte auch die Zeitleisten der Teams?
  bool get stackTimelines => _prefs.getBool('stackTimelines') ?? true;
  set stackTimelines(bool value) => _prefs.setBool('stackTimelines', value);

  /// Anzahl Teams, gemeinsam für Teamspiel und Kartenstapel.
  int get teams => _prefs.getInt('teams') ?? 2;
  set teams(int value) => _prefs.setInt('teams', value);

  /// Höchste Punktzahl im Solo-Modus für ein Songpaket.
  int soloBest(SoloPack pack) => _prefs.getInt('soloBest.${pack.id}') ?? 0;
  void setSoloBest(SoloPack pack, int score) =>
      _prefs.setInt('soloBest.${pack.id}', score);
}
