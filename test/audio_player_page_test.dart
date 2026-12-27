import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/pages/audio_player_page.dart';
import 'package:hitster_youtube/pages/remaining_time_bar.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/database_helper.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:youtube_player_platform_interface/youtube_player_platform_interface.dart';

import 'fake_player.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    tempDir = await Directory.systemTemp.createTemp('hitster_page_test');
    await databaseFactory.setDatabasesPath(tempDir.path);
    await DatabaseHelper.instance.database;
  });

  tearDownAll(() async {
    await (await DatabaseHelper.instance.database).close();
    await tempDir.delete(recursive: true);
  });

  Future<FakePlayer> openCard(
    WidgetTester tester,
    Map<String, Object> settings,
  ) async {
    // Grösse eines üblichen Handys
    tester.view
      ..physicalSize = const Size(1084, 2412)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(settings);
    await AppSettings.load();
    final player = FakePlayer();
    YoutubePlayerPlatform.instance = player;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: appTheme,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          settings: const RouteSettings(
            arguments: 'www.hitstergame.com/de/00001',
          ),
          builder: (_) => const AudioPlayerPage(),
        ),
      ),
    );
    // Die Datenbank antwortet in echter Zeit
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.pump();
    player.add(const ReadyEvent());
    await tester.pump();
    return player;
  }

  Future<void> playTo(
    WidgetTester tester,
    FakePlayer player,
    double seconds,
  ) async {
    player.play(seconds);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('Balken läuft ab, pausiert den Song und beginnt neu', (
    tester,
  ) async {
    final player = await openCard(tester, {'playSeconds': 15});
    final haptics = recordHaptics(tester);
    await playTo(tester, player, 5);
    expect(find.text('Noch 10 s'), findsOneWidget);
    expect(haptics, isEmpty);
    expect(player.calls, isNot(contains(PlayerMethod.pauseVideo)));

    // Der Balken liegt frei zwischen Play-Knopf und «Lösung zeigen»
    final bar = tester.getRect(find.byType(RemainingTimeBar));
    expect(
      bar.top,
      greaterThan(tester.getRect(find.byIcon(Icons.pause)).bottom + 40),
    );
    expect(
      bar.bottom,
      lessThan(tester.getRect(find.text('Lösung zeigen')).top),
    );

    await playTo(tester, player, 15.05);
    expect(player.calls, contains(PlayerMethod.pauseVideo));
    // Genau einmal spürbar, dass die Spielzeit um ist
    expect(haptics, ['HapticFeedbackType.mediumImpact']);
    expect(find.text('Noch 15 s'), findsOneWidget);

    await playTo(tester, player, 20.05);
    expect(find.text('Noch 10 s'), findsOneWidget);
  });

  testWidgets('kein Balken, wenn ausgeschaltet oder ohne Zeitlimit', (
    tester,
  ) async {
    var player = await openCard(tester, {
      'playSeconds': 15,
      'showRemainingTime': false,
    });
    await playTo(tester, player, 5);
    expect(find.byIcon(Icons.pause), findsOneWidget);
    expect(find.byType(RemainingTimeBar), findsNothing);
    await playTo(tester, player, 15.05);
    expect(player.calls, contains(PlayerMethod.pauseVideo));

    await tester.pumpWidget(const SizedBox());
    player = await openCard(tester, {'playSeconds': 0});
    await playTo(tester, player, 90);
    expect(find.byIcon(Icons.pause), findsOneWidget);
    expect(find.byType(RemainingTimeBar), findsNothing);
    expect(player.calls, isNot(contains(PlayerMethod.pauseVideo)));
  });

  testWidgets('Lösung zeigt das Jahr und hebt das Zeitlimit auf', (
    tester,
  ) async {
    final player = await openCard(tester, {'playSeconds': 15});
    await playTo(tester, player, 5);
    expect(find.text('1975'), findsNothing);
    await tester.tap(find.text('Lösung zeigen'));
    await tester.pump();
    expect(find.text('1975'), findsOneWidget);
    expect(find.text('Rudi Carrell'), findsOneWidget);
    await playTo(tester, player, 40);
    expect(player.calls, isNot(contains(PlayerMethod.pauseVideo)));
  });
}
