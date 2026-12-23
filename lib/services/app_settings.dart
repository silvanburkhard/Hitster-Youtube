import 'package:shared_preferences/shared_preferences.dart';

/// Einstellungen des Users, dauerhaft auf dem Gerät gespeichert.
class AppSettings {
  AppSettings._(this._prefs);

  static late AppSettings instance;

  static Future<void> load() async =>
      instance = AppSettings._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  bool get autoPlay => _prefs.getBool('autoPlay') ?? true;
  set autoPlay(bool value) => _prefs.setBool('autoPlay', value);

  /// Sekunden bis zur automatischen Pause; 0 = ganzer Song.
  int get playSeconds => _prefs.getInt('playSeconds') ?? 0;
  set playSeconds(int value) => _prefs.setInt('playSeconds', value);

  bool get showSolutionButton => _prefs.getBool('showSolutionButton') ?? true;
  set showSolutionButton(bool value) =>
      _prefs.setBool('showSolutionButton', value);

  /// Display in der ganzen App anlassen, nicht nur während ein Song läuft.
  bool get keepScreenOn => _prefs.getBool('keepScreenOn') ?? false;
  set keepScreenOn(bool value) => _prefs.setBool('keepScreenOn', value);

  bool get vibrateOnScan => _prefs.getBool('vibrateOnScan') ?? true;
  set vibrateOnScan(bool value) => _prefs.setBool('vibrateOnScan', value);
}
