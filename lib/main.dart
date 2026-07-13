import 'package:flutter/material.dart';
import 'package:hitster_youtube/pages/homepage.dart';
import 'package:hitster_youtube/pages/qr_code_scanner_page.dart';
import 'package:hitster_youtube/pages/audio_player_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Seitenübergänge global deaktivieren
      theme: ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: NoAnimationPageTransitionsBuilder(),
            TargetPlatform.iOS: NoAnimationPageTransitionsBuilder(),
            TargetPlatform.linux: NoAnimationPageTransitionsBuilder(),
            TargetPlatform.macOS: NoAnimationPageTransitionsBuilder(),
            TargetPlatform.windows: NoAnimationPageTransitionsBuilder(),
          },
        ),
      ),
      home: const Homepage(),
      routes: {
        '/homepage': (context) => const Homepage(),
        '/qr_code_scanner_page': (context) => const QrCodeScannerPage(),
        '/audio_player_page': (context) => const AudioPlayerPage(),
      },
    );
  }
}

/// Zeigt Seiten sofort ohne Übergangsanimation an.
class NoAnimationPageTransitionsBuilder extends PageTransitionsBuilder {
  const NoAnimationPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
