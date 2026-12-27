import 'dart:js_interop';

import 'package:web/web.dart';

/// Wirft eine Exception, wenn YouTube nicht erreichbar ist.
///
/// Im Browser gibt es keine DNS-Abfrage. Mit «no-cors» bleibt die Antwort
/// unlesbar, aber ohne Verbindung schlägt die Anfrage fehl.
Future<void> reachYoutube() async {
  try {
    await window
        .fetch(
          'https://www.youtube.com/generate_204'.toJS,
          RequestInit(mode: 'no-cors', cache: 'no-store', credentials: 'omit'),
        )
        .toDart;
  } catch (e) {
    // JavaScript-Fehler sind in Dart keine Exception
    throw Exception('YouTube nicht erreichbar: $e');
  }
}
