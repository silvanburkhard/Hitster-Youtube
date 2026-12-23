import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';

/// true, solange YouTube nicht erreichbar ist.
final isOffline = ValueNotifier(false);

/// Prüft die Verbindung sofort und danach alle 5 Sekunden, solange die App
/// sichtbar ist.
void watchConnection() {
  checkConnection();
  Timer.periodic(const Duration(seconds: 5), (_) {
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      checkConnection();
    }
  });
}

/// Fragt nach der Adresse von YouTube statt nach dem WLAN-Status: Ein WLAN
/// ohne Internet gilt damit auch als offline.
Future<void> checkConnection() async {
  // Zwei Versuche, damit ein kurzer Aussetzer nicht das Spiel unterbricht
  for (var attempt = 0; attempt < 2; attempt++) {
    try {
      await InternetAddress.lookup(
        'www.youtube.com',
      ).timeout(const Duration(seconds: 2));
      isOffline.value = false;
      return;
    } on Exception {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
  }
  isOffline.value = true;
}
