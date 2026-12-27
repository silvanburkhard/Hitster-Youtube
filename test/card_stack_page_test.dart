import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/pages/card_stack_page.dart';
import 'package:hitster_youtube/pages/solo_card.dart';
import 'package:hitster_youtube/pages/stack_card.dart';
import 'package:hitster_youtube/pages/stack_start_page.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  List<SoloSong> songs(int count) => [
    for (var i = 0; i < count; i++)
      SoloSong(
        cardUrl: 'www.hitstergame.com/de/${'$i'.padLeft(5, '0')}',
        url: 'https://www.youtube.com/watch?v=${'$i'.padLeft(11, 'a')}',
        title: 'Ein ziemlich langer Titel Nummer $i',
        artist: 'Interpret $i',
        year: 1960 + i,
      ),
  ];

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> show(
    WidgetTester tester,
    Widget page, {
    Size size = const Size(393, 852),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: appTheme,
        home: page,
      ),
    );
    await settle(tester);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.load();
  });

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await settle(tester);
  }

  String code(WidgetTester tester) =>
      tester.widget<StackCard>(find.byType(StackCard)).song.cardUrl;

  testWidgets('nur der Stapel: scannen, aufdecken, nächste Karte', (
    tester,
  ) async {
    await show(tester, CardStackPage(songs: songs(3)));
    expect(find.text('Noch 3 Karten'), findsOneWidget);
    expect(find.bySemanticsLabel('QR-Code der obersten Karte'), findsOneWidget);
    expect(find.byType(SoloCardFront), findsNothing);
    expect(find.text('Team 1'), findsNothing);
    final first = code(tester);

    await tap(tester, 'AUFDECKEN');
    expect(find.byType(SoloCardFront), findsOneWidget);
    expect(find.bySemanticsLabel('QR-Code der obersten Karte'), findsNothing);

    await tap(tester, 'NÄCHSTE KARTE');
    expect(code(tester), isNot(first));
    expect(find.byType(SoloCardFront), findsNothing);

    await tap(tester, 'AUFDECKEN');
    await tap(tester, 'NÄCHSTE KARTE');
    expect(find.text('Letzte Karte'), findsOneWidget);
    await tap(tester, 'AUFDECKEN');
    await tap(tester, 'NÄCHSTE KARTE');
    expect(find.text('Der Stapel ist leer.'), findsOneWidget);
    await tap(tester, 'NEU MISCHEN');
    expect(find.text('Noch 3 Karten'), findsOneWidget);
  });

  testWidgets('ein Doppeltipp verrät die nächste Karte nicht', (tester) async {
    await show(tester, CardStackPage(songs: songs(9)));
    await tap(tester, 'AUFDECKEN');
    final button = tester.getCenter(find.text('NÄCHSTE KARTE'));
    await tester.tapAt(button);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(button);
    await settle(tester);
    expect(find.text('Noch 8 Karten'), findsOneWidget);
    expect(find.byType(SoloCardFront), findsNothing);
  });

  testWidgets('mit Zeitleisten bis zum Sieg', (tester) async {
    await show(tester, CardStackPage(songs: songs(40), teams: 2));
    expect(find.text('Team 1 ist dran'), findsOneWidget);
    expect(find.text('1/10'), findsNWidgets(2));

    await tap(tester, 'AUFDECKEN');
    expect(find.text('Wer bekommt die Karte?'), findsOneWidget);
    await tap(tester, 'NIEMAND, WEITER');
    expect(find.text('Team 2 ist dran'), findsOneWidget);
    expect(find.text('1/10'), findsNWidgets(2));

    for (var cards = 2; cards <= 10; cards++) {
      await tap(tester, 'AUFDECKEN');
      await tap(tester, 'Team 2');
      expect(find.text(cards < 10 ? '$cards/10' : '10'), findsOneWidget);
      if (cards < 10) await tap(tester, 'NÄCHSTE KARTE');
    }
    await tap(tester, 'ZUM ERGEBNIS');
    expect(find.text('TEAM 2 GEWINNT!'), findsOneWidget);
    expect(find.byType(SoloCardFront), findsNWidgets(10));
    await tester.pump(const Duration(seconds: 4));

    await tap(tester, 'NOCHMAL SPIELEN');
    expect(find.text('1/10'), findsNWidgets(2));
  });

  testWidgets('letzte Runde, Stechen und Sieg', (tester) async {
    await show(tester, CardStackPage(songs: songs(40), teams: 2));
    for (var cards = 2; cards <= 10; cards++) {
      await tap(tester, 'AUFDECKEN');
      await tap(tester, 'Team 1');
      await tap(tester, 'NÄCHSTE KARTE');
      if (cards == 10) {
        expect(find.text('Letzte Runde: Team 2 ist dran'), findsOneWidget);
      }
      await tap(tester, 'AUFDECKEN');
      if (cards == 10) {
        expect(find.text('NIEMAND, ZUM ERGEBNIS'), findsOneWidget);
      }
      await tap(tester, 'Team 2');
      await tap(tester, 'NÄCHSTE KARTE');
    }
    expect(find.text('Stechen: Team 1 ist dran'), findsOneWidget);
    expect(find.text('10'), findsNWidgets(2));

    await tap(tester, 'AUFDECKEN');
    await tap(tester, 'Team 1');
    await tap(tester, 'NÄCHSTE KARTE');
    await tap(tester, 'AUFDECKEN');
    await tap(tester, 'NIEMAND, ZUM ERGEBNIS');
    expect(find.text('TEAM 1 GEWINNT!'), findsOneWidget);
    expect(find.byType(SoloCardFront), findsNWidgets(11));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('fremde Zeitleiste ansehen und Karte tauschen ändern den Zug '
      'nicht', (tester) async {
    await show(tester, CardStackPage(songs: songs(40), teams: 2));
    int year() =>
        tester.widget<SoloCardFront>(find.byType(SoloCardFront)).song.year;
    final own = year();
    await tap(tester, 'Team 2');
    expect(year(), isNot(own));
    expect(find.text('Team 1 ist dran'), findsOneWidget);

    final first = code(tester);
    await tap(tester, 'Andere Karte');
    expect(code(tester), isNot(first));
    expect(year(), own);
    expect(find.text('Team 1 ist dran'), findsOneWidget);
    await tap(tester, 'AUFDECKEN');
    expect(find.text('Andere Karte'), findsNothing);
  });

  testWidgets('Beenden fragt nach', (tester) async {
    await show(tester, CardStackPage(songs: songs(9)));
    await tester.tap(find.byTooltip('Spiel beenden'));
    await settle(tester);
    expect(find.text('SPIEL BEENDEN?'), findsOneWidget);
    await tap(tester, 'WEITERSPIELEN');
    expect(find.byType(CardStackPage), findsOneWidget);
  });

  testWidgets('Zeitleisten lassen sich ausschalten, die Wahl bleibt', (
    tester,
  ) async {
    await show(tester, const StackStartPage());
    await tester.ensureVisible(find.text('4'));
    await tester.tap(find.text('4'));
    await tester.pump();
    expect(AppSettings.instance.teams, 4);

    await tester.tap(find.text('Zeitleisten führen'));
    await tester.pump();
    expect(find.text('Teams'), findsNothing);

    await AppSettings.load();
    expect(AppSettings.instance.stackTimelines, isFalse);
    expect(AppSettings.instance.teams, 4);
  });

  const sizes = [
    Size(360, 640),
    Size(844, 390),
    Size(768, 1024),
    Size(1280, 620),
    Size(1920, 1080),
    Size(3440, 1440),
  ];
  for (final teams in [0, 2, 6]) {
    testWidgets('mit $teams Teams passt alles in jedes Fenster', (
      tester,
    ) async {
      for (final size in sizes) {
        await show(
          tester,
          CardStackPage(key: UniqueKey(), songs: songs(40), teams: teams),
          size: size,
        );
        expect(tester.takeException(), isNull, reason: '$size');
        final card = tester.getSize(find.byType(StackCard));
        expect(card.width, greaterThanOrEqualTo(230), reason: '$size');
        await tap(tester, 'AUFDECKEN');
        expect(tester.takeException(), isNull, reason: '$size');
      }
    });
  }

  testWidgets('die Startseite passt in jedes Fenster', (tester) async {
    for (final size in sizes) {
      await show(tester, StackStartPage(key: UniqueKey()), size: size);
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });
}
