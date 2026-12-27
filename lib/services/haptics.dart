import 'package:hitster_youtube/services/app_settings.dart';

export 'package:flutter/services.dart' show HapticFeedback;

/// Spürbare Rückmeldung, ausser sie ist in den Einstellungen ausgeschaltet.
void haptic(Future<void> Function() feedback) {
  if (AppSettings.instance.haptics) feedback();
}
