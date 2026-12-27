import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/pages/game_table.dart';
import 'package:hitster_youtube/pages/homepage.dart';
import 'package:hitster_youtube/pages/solo_card.dart';
import 'package:hitster_youtube/pages/team_game_page.dart';
import 'package:hitster_youtube/pages/team_start_page.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/services/team_game.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player_platform_interface/youtube_player_platform_interface.dart';

import 'fake_player.dart';

void main() {
  late FakePlayer player;

  List<SoloSong> songs() => [
    for (var i = 0; i < 120; i++)
      SoloSong(
        url: 'https://www.youtube.com/watch?v=${'$i'.padLeft(11, 'a')}',
        title: 'Titel $i',
        artist: 'Interpret $i',
        year: 1900 + i,
      ),
  ];

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> show(
    WidgetTester tester,
    Widget page, {
    Size size = const Size(393, 852),
  }) async {
    tester.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    player = FakePlayer();
    YoutubePlayerPlatform.instance = player;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: appTheme,
        home: page,
      ),
    );
    await tester.pump();
    await tester.pump();
    player.add(const ReadyEvent());
    await settle(tester);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({'knowsSolo': true});
    await AppSettings.load();
  });

  TeamGame game(WidgetTester tester) =>
      (tester.state(find.byType(TeamGamePage)) as GameTableState).game
          as TeamGame;

  int wrongGap(TeamGame game) => [
    for (var i = 0; i <= game.timeline.length; i++) i,
  ].firstWhere((gap) => !game.fits(gap));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  /// Beschreibung der Lücke, wie sie ein Screenreader vorliest.
  String describe(TeamGame game, int gap) {
    final cards = game.timeline;
    if (gap == 0) return 'vor ${cards.first.year}';
    if (gap == cards.length) return 'nach ${cards.last.year}';
    return 'zwischen ${cards[gap - 1].year} und ${cards[gap].year}';
  }

  Future<void> tapGap(WidgetTester tester, String label) async {
    final button = find.bySemanticsLabel(label);
    await tester.ensureVisible(button);
    await tester.pump();
    await tap(tester, button);
  }

  Future<void> place(WidgetTester tester, {required bool right}) async {
    final current = game(tester);
    final gap = right ? current.correctGap : wrongGap(current);
    await tapGap(tester, 'Einordnen ${describe(current, gap)}');
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.text('WEITER'));
    await settle(tester);
    await settle(tester);
  }

  Finder challenger(int team) => find.byKey(ValueKey('challenger-$team'));

  String status(WidgetTester tester, int team) => tester
      .getSemantics(find.bySemanticsLabel('Team ${team + 1}').first)
      .value;

  testWidgets('festlegen, niemand zweifelt, aufdecken, nächstes Team', (
    tester,
  ) async {
    await show(tester, TeamGamePage(songs: songs(), teams: 2));
    expect(find.text('Team 1 ist dran'), findsOneWidget);
    expect(status(tester, 0), '1 von 10 Karten, 2 Chips');

    await place(tester, right: true);
    await tap(tester, find.text('FESTLEGEN'));
    expect(find.text('Zweifelt jemand?'), findsOneWidget);
    expect(challenger(0), findsNothing);
    expect(challenger(1), findsOneWidget);
    // Die Karte liegt fest
    expect(find.bySemanticsLabel(RegExp('^Einordnen')), findsNothing);

    await tap(tester, find.text('AUFDECKEN'));
    expect(find.text('Richtig!'), findsOneWidget);
    await tap(tester, find.text('Titel und Interpret gewusst: +1 Chip'));
    expect(status(tester, 0), '2 von 10 Karten, 3 Chips');
    await next(tester);
    expect(find.text('Team 2 ist dran'), findsOneWidget);
    expect(status(tester, 0), '2 von 10 Karten, 3 Chips');
    expect(status(tester, 1), '1 von 10 Karten, 2 Chips');
    // Jetzt liegt die Zeitleiste von Team 2 auf dem Tisch
    expect(find.byType(SoloCardFront), findsOneWidget);
  });

  testWidgets('anzweifeln und die Karte klauen', (tester) async {
    await show(tester, TeamGamePage(songs: songs(), teams: 3));
    final current = game(tester);
    final card = current.current;
    await place(tester, right: false);
    final right = describe(current, current.correctGap);
    await tap(tester, find.text('FESTLEGEN'));

    // Umentscheiden kostet nichts
    await tap(tester, challenger(2));
    expect(find.text('Team 3: Wo gehört die Karte hin?'), findsOneWidget);
    await tapGap(tester, 'Chip von Team 3 $right');
    expect(status(tester, 2), '1 von 10 Karten, 1 Chip');
    await tap(tester, challenger(2));
    expect(status(tester, 2), '1 von 10 Karten, 2 Chips');
    await tap(tester, challenger(2));

    await tap(tester, challenger(1));
    await tapGap(tester, 'Chip von Team 2 $right');
    // Bei einer einzigen Karte gibt es keine zweite freie Stelle
    await tap(tester, challenger(2));
    expect(find.bySemanticsLabel(RegExp('^Chip von')), findsNothing);

    await tap(tester, find.text('AUFDECKEN'));
    expect(find.text('Team 2 klaut die Karte!'), findsOneWidget);
    await next(tester);
    expect(current.timelineOf(1), contains(card));
    expect(status(tester, 1), '2 von 10 Karten, 1 Chip');
    expect(find.text('Team 2 ist dran'), findsOneWidget);
    expect(find.bySemanticsLabel('Ablage, 0 Karten'), findsOneWidget);
  });

  testWidgets('falsch ohne Zweifel landet auf der Ablage', (tester) async {
    await show(tester, TeamGamePage(songs: songs(), teams: 2));
    await place(tester, right: false);
    await tap(tester, find.text('FESTLEGEN'));
    await tap(tester, find.text('AUFDECKEN'));
    expect(find.text('Leider falsch'), findsOneWidget);
    // Der Knopf für den Chip flackert nicht, wenn die Erklärung erscheint
    final knows = find.byKey(const Key('knows-song'));
    final element = tester.element(knows);
    while (find.textContaining('Sie gehört').evaluate().isEmpty) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.element(knows), same(element));
    await next(tester);
    expect(find.bySemanticsLabel('Ablage, 1 Karte'), findsOneWidget);
  });

  testWidgets('ein Doppeltipp überspringt die Frage nicht', (tester) async {
    await show(tester, TeamGamePage(songs: songs(), teams: 2));
    await place(tester, right: true);
    await tester.tap(find.text('FESTLEGEN'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(tester.getCenter(find.text('AUFDECKEN')));
    await settle(tester);
    expect(find.text('Zweifelt jemand?'), findsOneWidget);
  });

  testWidgets('überspringen kostet einen Chip', (tester) async {
    await show(tester, TeamGamePage(songs: songs(), teams: 2));
    final skip = find.bySemanticsLabel('Song überspringen für 1 Chip');
    for (var chips = 1; chips >= 0; chips--) {
      await tap(tester, find.byKey(const Key('pile')));
      expect(game(tester).chipsOf(0), chips);
      expect(find.text('Team 1 ist dran'), findsOneWidget);
    }
    expect(skip, findsNothing);
  });

  testWidgets('eine Karte kaufen holt die gelegte zurück', (tester) async {
    await show(tester, TeamGamePage(songs: songs(), teams: 2));
    await place(tester, right: true);
    await tap(tester, find.text('FESTLEGEN'));
    await tap(tester, find.text('AUFDECKEN'));
    await tap(tester, find.text('Titel und Interpret gewusst: +1 Chip'));
    await next(tester);
    await place(tester, right: true);
    await tap(tester, find.text('FESTLEGEN'));
    await tap(tester, find.text('AUFDECKEN'));
    await next(tester);

    expect(find.textContaining('Tippt oben auf euer Team'), findsOneWidget);
    await place(tester, right: true);
    await tap(tester, find.bySemanticsLabel('Team 1').first);
    await tap(tester, find.text('KARTE KAUFEN: 3 CHIPS'));
    final current = game(tester);
    expect((current.cardsOf(0), current.chipsOf(0)), (3, 0));
    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'KARTE KAUFEN: 3 CHIPS'),
    );
    expect(button.onPressed, isNull);
    await tester.tapAt(const Offset(200, 20));
    await settle(tester);
    expect(find.text('FESTLEGEN'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('^Einordnen')), findsNWidgets(4));
  });

  testWidgets('Partie mit Stechen bis zum Sieg', (tester) async {
    await show(tester, TeamGamePage(songs: songs(), teams: 2));
    Future<void> turn({required bool right}) async {
      await place(tester, right: right);
      await tap(tester, find.text('FESTLEGEN'));
      await tap(tester, find.text('AUFDECKEN'));
    }

    for (var card = 2; card <= 10; card++) {
      await turn(right: true);
      await next(tester);
      if (card == 10) {
        expect(find.text('Letzte Runde: Team 2 ist dran'), findsOneWidget);
      }
      await turn(right: true);
      await next(tester);
    }
    expect(find.text('Stechen: Team 1 ist dran'), findsOneWidget);
    await turn(right: false);
    await next(tester);
    await turn(right: true);
    await tap(tester, find.text('ZUM ERGEBNIS'));
    await settle(tester);
    expect(find.text('TEAM 2 GEWINNT!'), findsOneWidget);
    expect(find.byType(SoloCardFront), findsNWidgets(11));
    await tester.pump(const Duration(seconds: 3));

    await tap(tester, find.text('NOCHMAL SPIELEN'));
    expect(find.text('Team 1 ist dran'), findsOneWidget);
    expect(status(tester, 1), '1 von 10 Karten, 2 Chips');
  });

  testWidgets('defektes Video kostet weder Chip noch Zug', (tester) async {
    await show(tester, TeamGamePage(songs: songs(), teams: 2));
    final broken = game(tester).current;
    player.add(const ErrorEvent(YoutubeError.videoNotFound));
    await settle(tester);
    expect(game(tester).current, isNot(broken));
    expect(status(tester, 0), '1 von 10 Karten, 2 Chips');
    expect(find.text('Team 1 ist dran'), findsOneWidget);
  });

  testWidgets('von der Startseite zur Teamwahl', (tester) async {
    await show(tester, Builder(builder: (_) => const Homepage()));
    expect(find.text('TEAMSPIEL'), findsOneWidget);
    await show(tester, const TeamStartPage());
    await tester.ensureVisible(find.text('5'));
    await tap(tester, find.text('5'));
    await AppSettings.load();
    expect(AppSettings.instance.teams, 5);
  });

  const sizes = [
    Size(320, 568),
    Size(360, 640),
    Size(393, 852),
    Size(844, 390),
    Size(768, 1024),
    Size(1280, 620),
    Size(1920, 1080),
    Size(3440, 1440),
  ];
  for (final teams in [2, 6]) {
    testWidgets('mit $teams Teams passt jeder Schritt in jedes Fenster', (
      tester,
    ) async {
      for (final size in sizes) {
        await show(
          tester,
          TeamGamePage(key: UniqueKey(), songs: songs(), teams: teams),
          size: size,
        );
        void fits(String step) =>
            expect(tester.takeException(), isNull, reason: '$step $size');
        fits('Wählen');
        await place(tester, right: false);
        await tap(tester, find.text('FESTLEGEN'));
        fits('Zweifeln');
        final last = tester.getRect(challenger(teams - 1));
        final button = tester.getRect(find.text('AUFDECKEN'));
        expect(last.bottom, lessThan(button.top), reason: '$size');
        await tap(tester, challenger(1));
        fits('Stelle wählen');
        await tap(tester, find.text('AUFDECKEN'));
        fits('Aufgedeckt');
        final knows = find.text('Titel und Interpret gewusst: +1 Chip');
        final card = tester.getRect(find.byType(SoloCardFront).last);
        final answer = tester.getRect(knows);
        final main = tester.getRect(
          find.widgetWithText(ElevatedButton, 'WEITER'),
        );
        expect(answer.overlaps(main), isFalse, reason: '$size');
        expect(answer.overlaps(card), isFalse, reason: '$size');
        await tap(tester, knows);
        await tap(tester, find.bySemanticsLabel('Team 1').first);
        fits('Teamblatt');
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('die Startseite des Modus passt in jedes Fenster', (
    tester,
  ) async {
    for (final size in sizes) {
      await show(tester, TeamStartPage(key: UniqueKey()), size: size);
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });
}
