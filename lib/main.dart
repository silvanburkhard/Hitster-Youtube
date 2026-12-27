import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/pages/homepage.dart';
import 'package:hitster_youtube/pages/qr_code_scanner_page.dart';
import 'package:hitster_youtube/pages/audio_player_page.dart';
import 'package:hitster_youtube/pages/offline_page.dart';
import 'package:hitster_youtube/pages/settings_page.dart';
import 'package:hitster_youtube/pages/solo_start_page.dart';
import 'package:hitster_youtube/pages/stack_start_page.dart';
import 'package:hitster_youtube/pages/team_start_page.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/connection_status.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Die Seiten sind nur für das Hochformat gebaut
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await AppSettings.load();
  WakelockPlus.toggle(enable: AppSettings.instance.keepScreenOn);
  watchConnection();
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _connection = Listenable.merge([isOffline, needsConnection]);

  @override
  void initState() {
    super.initState();
    _connection.addListener(_showOfflinePage);
    // Falls die Verbindung schon vor dem ersten Bild gefehlt hat
    WidgetsBinding.instance.addPostFrameCallback((_) => _showOfflinePage());
  }

  @override
  void dispose() {
    _connection.removeListener(_showOfflinePage);
    super.dispose();
  }

  void _showOfflinePage() {
    if (!isOffline.value || !needsConnection.value) return;
    haptic(HapticFeedback.warningNotification);
    _navigatorKey.currentState?.pushNamed('/offline_page');
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: chosenLocale,
      builder: (context, locale, _) => MaterialApp(
        locale: locale,
        theme: appTheme.copyWith(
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
        debugShowCheckedModeBanner: false,
        title: 'Hitster Youtube',
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeListResolutionCallback: resolveAppLocale,
        navigatorKey: _navigatorKey,
        home: const Homepage(),
        routes: {
          '/homepage': (context) => const Homepage(),
          '/qr_code_scanner_page': (context) => const QrCodeScannerPage(),
          '/audio_player_page': (context) => const AudioPlayerPage(),
          '/solo_start_page': (context) => const SoloStartPage(),
          '/team_start_page': (context) => const TeamStartPage(),
          '/stack_start_page': (context) => const StackStartPage(),
          '/settings_page': (context) => const SettingsPage(),
          '/offline_page': (context) => const OfflinePage(),
        },
      ),
    );
  }
}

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
