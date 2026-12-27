import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/pages/homepage.dart';
import 'package:hitster_youtube/pages/offline_page.dart';
import 'package:hitster_youtube/pages/settings_page.dart';
import 'package:hitster_youtube/pages/solo_editions_page.dart';
import 'package:hitster_youtube/pages/solo_game_page.dart';
import 'package:hitster_youtube/pages/solo_start_page.dart';
import 'package:hitster_youtube/pages/song_list_page.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/database_helper.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player_platform_interface/youtube_player_platform_interface.dart';

import 'fake_player.dart';

/// Jede Seite muss in jedes Browserfenster passen, ohne überzulaufen.
void main() {
  final pages = <String, Widget Function()>{
    'Start': () => const Homepage(),
    'Einstellungen': () => const SettingsPage(),
    'Offline': () => const OfflinePage(),
    'Einzelspiel': () => const SoloStartPage(),
    'Versionen': () => SoloEditionsPage(
      selected: SoloPack.all,
      songCounts: DatabaseHelper.instance.soloCounts,
    ),
    'Songliste': () => SongListPage(
      pack: SoloPack.editions.first,
      songs: const [
        SoloSong(
          url: 'https://www.youtube.com/watch?v=aaaaaaaaaaa',
          title: 'Ein sehr langer Titel, der nicht auf eine Zeile passt',
          artist: 'Ein ebenso langer Name einer Band mit vielen Gästen',
          year: 1984,
        ),
      ],
    ),
    'Partie': () => SoloGamePage(
      pack: SoloPack.rock,
      songs: [
        for (var i = 0; i < 40; i++)
          SoloSong(
            url: 'https://www.youtube.com/watch?v=${'$i'.padLeft(11, 'a')}',
            title: 'Titel $i',
            artist: 'Interpret $i',
            year: 1960 + i,
          ),
      ],
    ),
  };
  const sizes = [
    Size(360, 640),
    Size(844, 390),
    Size(768, 1024),
    Size(1280, 620),
    Size(1920, 1080),
    Size(3440, 1440),
  ];

  for (final MapEntry(key: name, value: build) in pages.entries) {
    testWidgets('$name passt in jede Fenstergrösse', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await AppSettings.load();
      YoutubePlayerPlatform.instance = FakePlayer();
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final size in sizes) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: appTheme,
            home: build(),
          ),
        );
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(tester.takeException(), isNull, reason: '$name bei $size');
      }
    });
  }
}
