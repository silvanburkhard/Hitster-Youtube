import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/pages/song_list_page.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/services/song_sort.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player/youtube_player.dart';
import 'package:youtube_player_platform_interface/youtube_player_platform_interface.dart'
    show
        ErrorEvent,
        PlayerMethod,
        ReadyEvent,
        StateChangeEvent,
        YoutubePlayerPlatform;

import 'fake_player.dart';

void main() {
  late FakePlayer player;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, {int count = 8}) async {
    tester.view
      ..physicalSize = const Size(1179, 2556)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // Die Einstellungen für das Spiel dürfen hier nichts ändern
    SharedPreferences.setMockInitialValues({
      'autoPlay': false,
      'playSeconds': 15,
    });
    await AppSettings.load();
    player = FakePlayer();
    YoutubePlayerPlatform.instance = player;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: appTheme,
        home: SongListPage(
          pack: SoloPack.editions.first,
          songs: [
            for (var i = 0; i < count; i++)
              SoloSong(
                url: 'https://www.youtube.com/watch?v=${'$i'.padLeft(11, 'a')}',
                title: 'Titel $i',
                artist: 'Interpret $i',
                year: 1980 + i,
              ),
          ],
        ),
      ),
    );
    await settle(tester);
  }

  /// Titel der markierten Zeile
  String? current(WidgetTester tester) => tester
      .widgetList<ListTile>(find.byType(ListTile))
      .where((tile) => tile.selected)
      .map((tile) => (tile.title! as Text).data)
      .singleOrNull;

  testWidgets('spielt erst nach dem Antippen und dann den nächsten Song', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('8 Songs'), findsOneWidget);
    expect(find.byType(YoutubePlayer), findsNothing);

    await tester.tap(find.text('Titel 2'));
    await settle(tester);
    expect(find.byType(YoutubePlayer), findsOneWidget);
    expect(current(tester), 'Titel 2');

    // Die Spielzeit aus dem Spiel gilt hier nicht
    player
      ..add(const ReadyEvent())
      ..play(20);
    await settle(tester);
    expect(player.calls, isNot(contains(PlayerMethod.pauseVideo)));

    player.add(const StateChangeEvent(PlayerState.ended));
    await settle(tester);
    expect(current(tester), 'Titel 3');
  });

  testWidgets('nach dem letzten Song ist Schluss', (tester) async {
    await open(tester);
    await tester.tap(find.text('Titel 7'));
    await settle(tester);
    player.add(const StateChangeEvent(PlayerState.ended));
    await settle(tester);
    expect(current(tester), 'Titel 7');
  });

  testWidgets('überspringt kaputte Videos nur, wenn sie von selbst kamen', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Titel 0'));
    await settle(tester);
    player.add(const ErrorEvent(YoutubeError.videoNotFound));
    await settle(tester);
    expect(current(tester), 'Titel 0');
    expect(find.text('In YouTube öffnen'), findsOneWidget);

    await tester.tap(find.text('Titel 1'));
    await settle(tester);
    player.add(const StateChangeEvent(PlayerState.ended));
    await settle(tester);
    expect(current(tester), 'Titel 2');
    player.add(const ErrorEvent(YoutubeError.videoNotFound));
    await settle(tester);
    expect(current(tester), 'Titel 3');
    expect(find.byType(YoutubePlayer), findsOneWidget);
  });

  testWidgets('sucht nach Titel, Interpret und Jahr', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'interpret 1984');
    await tester.pump();
    expect(find.byType(ListTile), findsOneWidget);
    expect(find.text('Titel 4'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump();
    expect(find.text('Kein Song gefunden'), findsOneWidget);
  });

  testWidgets('sortiert, kehrt um und spielt in dieser Reihenfolge', (
    tester,
  ) async {
    await open(tester);
    Future<void> sortByYear() async {
      await tester.tap(find.byTooltip('Sortieren'));
      await settle(tester);
      await tester.tap(find.text('Jahr'));
      await settle(tester);
    }

    await sortByYear();
    await sortByYear();
    expect(
      tester.getTopLeft(find.text('Titel 7')).dy,
      lessThan(tester.getTopLeft(find.text('Titel 6')).dy),
    );
    await tester.tap(find.text('Titel 5'));
    await settle(tester);
    player.add(const StateChangeEvent(PlayerState.ended));
    await settle(tester);
    expect(current(tester), 'Titel 4');
  });

  test('Sortierung beachtet Akzente, Satzzeichen und Gleichstand', () {
    SoloSong song(String artist, int year) =>
        SoloSong(url: '$artist$year', title: 'x', artist: artist, year: year);
    final songs = [
      song('Zucchero', 1987),
      song('Édith Piaf', 1960),
      song("'N Sync", 2000),
      song('falco', 1987),
    ];
    List<String> artists(SongSort sort, {bool descending = false}) => [
      for (final song in sortSongs(songs, sort, descending: descending))
        song.artist,
    ];
    expect(artists(SongSort.artist), [
      'Édith Piaf',
      'falco',
      "'N Sync",
      'Zucchero',
    ]);
    expect(artists(SongSort.year), [
      'Édith Piaf',
      'Zucchero',
      'falco',
      "'N Sync",
    ]);
    expect(artists(SongSort.card, descending: true).first, 'falco');
  });
}
