import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/pages/homepage.dart';
import 'package:hitster_youtube/pages/remaining_time_bar.dart';
import 'package:hitster_youtube/pages/solo_card.dart';
import 'package:hitster_youtube/pages/solo_game_page.dart';
import 'package:hitster_youtube/pages/solo_start_page.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player_platform_interface/youtube_player_platform_interface.dart';

import 'fake_player.dart';

void main() {
  late FakePlayer player;
  late List<Object?> haptics;

  // Alle Songs im gleichen Jahr passen überall, sonst nirgends sicher
  List<SoloSong> songs({bool sameYear = true}) => [
    for (var i = 0; i < 40; i++)
      SoloSong(
        url: 'https://www.youtube.com/watch?v=${'$i'.padLeft(11, 'a')}',
        title: 'Titel $i',
        artist: 'Interpret $i',
        year: sameYear ? 1984 : 1960 + i,
      ),
  ];

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    bool sameYear = true,
    Size size = const Size(393, 852),
    Map<String, Object> settings = const {},
  }) async {
    tester.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(settings);
    await AppSettings.load();
    player = FakePlayer();
    YoutubePlayerPlatform.instance = player;
    haptics = recordHaptics(tester);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: appTheme,
        home: SoloGamePage(
          songs: songs(sameYear: sameYear),
          pack: SoloPack.rock,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    player.add(const ReadyEvent());
    await settle(tester);
  }

  Finder activeCard() => find.byKey(const Key('active-card'));

  Future<void> dragTo(WidgetTester tester, Offset target) async {
    final start = tester.getCenter(activeCard());
    final gesture = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(Offset.lerp(start, target, i / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await settle(tester);
  }

  /// Wählt die vorderste Lücke, auch wenn die Leiste gerade weiter rechts ist.
  Future<void> placeFirst(WidgetTester tester) async {
    final gap = find.bySemanticsLabel(RegExp('^Einordnen vor '));
    await tester.ensureVisible(gap);
    await tester.pump();
    await tester.tap(gap);
  }

  testWidgets('Karte ziehen, umlegen, aufdecken und weiterspielen', (
    tester,
  ) async {
    await open(tester);
    final home = tester.getCenter(activeCard());
    final row = tester.getCenter(find.byType(SoloCardFront)).dy;
    expect(find.text('AUFDECKEN'), findsNothing);

    await dragTo(tester, Offset(330, row));
    expect(tester.getCenter(activeCard()).dy, closeTo(row, 1));
    final right = tester.getCenter(activeCard()).dx;
    expect(right, greaterThan(tester.getCenter(find.byType(SoloCardFront)).dx));
    expect(haptics, contains('HapticFeedbackType.mediumImpact'));
    expect(haptics, contains('HapticFeedbackType.selectionClick'));

    await dragTo(tester, Offset(40, row));
    expect(tester.getCenter(activeCard()).dx, lessThan(right));
    expect(find.text('AUFDECKEN'), findsOneWidget);

    // Neben der Leiste losgelassen gleitet sie zurück
    await dragTo(tester, const Offset(200, 780));
    expect(tester.getCenter(activeCard()), offsetMoreOrLessEquals(home));
    expect(find.text('AUFDECKEN'), findsNothing);

    await dragTo(tester, Offset(330, row));
    await tester.tap(find.text('AUFDECKEN'));
    await settle(tester);
    expect(find.text('Richtig! +100'), findsOneWidget);
    expect(haptics, contains('HapticFeedbackType.successNotification'));
    await tester.tap(find.text('WEITER'));
    await settle(tester);
    expect(find.byType(SoloCardFront), findsNWidgets(2));
    expect(find.text('1/10'), findsOneWidget);
    expect(activeCard(), findsOneWidget);
  });

  testWidgets('kurzes Wischen verschiebt nichts, Tippen spielt ab', (
    tester,
  ) async {
    await open(tester);
    final home = tester.getCenter(activeCard());
    await tester.drag(activeCard(), const Offset(0, -300));
    await settle(tester);
    expect(tester.getCenter(activeCard()), offsetMoreOrLessEquals(home));
    player.calls.clear();
    await tester.tap(activeCard());
    await tester.pump();
    expect(player.calls, contains(PlayerMethod.playVideo));
  });

  testWidgets('Partie durchspielen und Rekord speichern', (tester) async {
    await open(tester, settings: {'haptics': false});
    for (var i = 0; i < SoloGame.goal; i++) {
      await tester.tap(find.byIcon(Icons.add).hitTestable().first);
      await settle(tester);
      await tester.tap(find.text('AUFDECKEN'));
      await settle(tester);
      await tester.tap(find.text(i == 9 ? 'ZUM ERGEBNIS' : 'WEITER'));
      await settle(tester);
    }
    expect(find.text('GESCHAFFT!'), findsOneWidget);
    // Startkarte und alle zehn richtigen
    expect(find.byType(SoloCardFront), findsNWidgets(11));
    // 10 × 100 plus Serie 20 + 40 + … + 180
    expect(AppSettings.instance.soloBest(SoloPack.rock), 1900);
    expect(haptics, isEmpty);
    await tester.tap(find.text('NOCHMAL SPIELEN'));
    await settle(tester);
    expect(find.text('0/10'), findsOneWidget);
  });

  testWidgets('drei Fehler beenden die Partie', (tester) async {
    await open(tester, sameYear: false);
    // Immer ganz vorne einordnen: Das geht bei verschiedenen Jahren schief
    while (find.text('ZUM ERGEBNIS').evaluate().isEmpty) {
      if (find.text('WEITER').evaluate().isNotEmpty) {
        await tester.tap(find.text('WEITER'));
        await settle(tester);
        await settle(tester);
      }
      await placeFirst(tester);
      await settle(tester);
      await tester.tap(find.text('AUFDECKEN'));
      await settle(tester);
    }
    expect(find.bySemanticsLabel('0 von 3 Leben'), findsOneWidget);
    await tester.tap(find.text('ZUM ERGEBNIS'));
    await settle(tester);
    await settle(tester);
    expect(find.text('SPIEL VORBEI'), findsOneWidget);
    expect(find.text('Deine Zeitleiste'), findsOneWidget);
  });

  testWidgets('defektes Video wird ohne Verlust ersetzt', (tester) async {
    await open(tester);
    player.add(const ErrorEvent(YoutubeError.videoNotFound));
    await settle(tester);
    expect(find.textContaining('gibt es auf YouTube nicht'), findsNothing);
    expect(activeCard(), findsOneWidget);
    expect(find.bySemanticsLabel('3 von 3 Leben'), findsOneWidget);
  });

  testWidgets('passt auf kleine Displays', (tester) async {
    await open(tester, size: const Size(320, 568));
    await tester.tap(find.byIcon(Icons.add).first);
    await settle(tester);
    await tester.tap(find.text('AUFDECKEN'));
    await settle(tester);
    expect(find.text('WEITER'), findsOneWidget);
    for (final page in const [Homepage(), SoloStartPage()]) {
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
    }
  });

  testWidgets('Beenden fragt nach, Weiterspielen behält die Partie', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byIcon(Icons.close));
    await settle(tester);
    expect(find.text('SPIEL BEENDEN?'), findsOneWidget);
    await tester.tap(find.text('WEITERSPIELEN'));
    await settle(tester);
    expect(find.text('SPIEL BEENDEN?'), findsNothing);
    expect(activeCard(), findsOneWidget);
  });

  testWidgets('Tippen auf den Stapel überspringt genau einmal', (tester) async {
    await open(tester);
    final skip = find.bySemanticsLabel(RegExp('Song überspringen'));
    expect(skip, findsOneWidget);
    player.calls.clear();
    await tester.tap(find.byKey(const Key('pile')));
    await settle(tester);
    expect(skip, findsNothing);
    expect(find.bySemanticsLabel('Ablage, 1 Karte'), findsOneWidget);
    expect(find.text('0/10'), findsOneWidget);
    expect(activeCard(), findsOneWidget);
  });

  testWidgets('Restzeit und Play liegen frei neben der Karte', (tester) async {
    for (final size in const [Size(393, 852), Size(320, 568)]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, size: size, settings: {'playSeconds': 30});
      final card = tester.getRect(activeCard());
      final bar = tester.getRect(find.byType(RemainingTimeBar));
      final play = tester.getRect(find.byTooltip('Abspielen'));
      expect(card.bottom, lessThanOrEqualTo(bar.top + 4), reason: '$size');
      expect(bar.bottom, lessThanOrEqualTo(play.top), reason: '$size');
    }
  });

  testWidgets('Platte dreht nur, solange der Song läuft', (tester) async {
    await open(tester);
    double turn() => tester
        .widget<SoloCardBack>(
          find.descendant(
            of: activeCard(),
            matching: find.byType(SoloCardBack),
          ),
        )
        .turn;
    final before = turn();
    await tester.pump(const Duration(milliseconds: 300));
    expect(turn(), before);
    player.play(3);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(turn(), isNot(before));
  });

  testWidgets(
    'Tonarm folgt dem Song und liegt beim nächsten neben der Platte',
    (tester) async {
      await open(tester);
      final back = find.descendant(
        of: activeCard(),
        matching: find.byType(SoloCardBack),
      );
      double? progress() => tester.widget<SoloCardBack>(back).progress;
      expect(progress(), isNull);
      // Der Testsong dauert 200 Sekunden
      for (final (seconds, expected) in const [(50.0, 0.25), (150.0, 0.75)]) {
        player.play(seconds);
        await settle(tester);
        expect(progress(), closeTo(expected, 0.001));
      }
      await tester.tap(find.byKey(const Key('pile')));
      await settle(tester);
      expect(progress(), isNull);
    },
  );

  testWidgets('falsche Karte zeigt ihre Stelle und landet auf der Ablage', (
    tester,
  ) async {
    await open(tester, sameYear: false);
    // Immer ganz vorne einordnen, bis es nicht mehr stimmt
    while (find.text('Leider falsch').evaluate().isEmpty) {
      if (find.text('WEITER').evaluate().isNotEmpty) {
        await tester.tap(find.text('WEITER'));
        await settle(tester);
      }
      await placeFirst(tester);
      await settle(tester);
      await tester.tap(find.text('AUFDECKEN'));
      await settle(tester);
    }
    expect(haptics, contains('HapticFeedbackType.errorNotification'));
    // Zuerst gross in der Mitte, dann in der Leiste nach der ersten Karte
    final cards = find.byType(SoloCardFront);
    expect(tester.getRect(cards.last).width, greaterThan(180));
    expect(find.textContaining('Sie gehört'), findsNothing);
    await settle(tester);
    await settle(tester);
    expect(
      find.textContaining(RegExp('Sie gehört (nach|zwischen) ')),
      findsOneWidget,
    );
    expect(
      tester.getCenter(cards.last).dx,
      greaterThan(tester.getCenter(cards.first).dx),
    );
    expect(
      tester.getCenter(cards.last).dy,
      closeTo(tester.getCenter(cards.first).dy, 1),
    );
    await settle(tester);
    await tester.tap(find.text('WEITER'));
    await settle(tester);
    expect(find.bySemanticsLabel('Ablage, 1 Karte'), findsOneWidget);
    expect(activeCard(), findsOneWidget);
  });

  testWidgets('Hinweis zum Ziehen verschwindet nach zwei Zügen', (
    tester,
  ) async {
    final hint = find.textContaining('gedrückt halten');
    await open(tester);
    for (var i = 0; i < 2; i++) {
      expect(hint, findsOneWidget);
      await tester.tap(find.byIcon(Icons.add).hitTestable().first);
      await settle(tester);
      await tester.tap(find.text('AUFDECKEN'));
      await settle(tester);
      await tester.tap(find.text('WEITER'));
      await settle(tester);
    }
    expect(hint, findsNothing);
    expect(AppSettings.instance.knowsSolo, isTrue);
  });

  testWidgets('das Jahr steht einzeilig in der Kartenmitte', (tester) async {
    await open(tester);
    final card = tester.getRect(find.byType(SoloCardFront));
    final year = tester.getRect(find.text('1984'));
    expect(year.height, lessThan(60));
    expect((year.center - card.center).distance, lessThan(2));
  });

  testWidgets('Version suchen und übernehmen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.load();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: appTheme,
        home: const SoloStartPage(),
      ),
    );
    final button = find.text('ALLE ${SoloPack.editions.length} VERSIONEN');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'frankreich rock');
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Frankreich: Rock'));
    await settle(tester);
    expect(find.text('Frankreich: Rock'), findsOneWidget);
  });

  test('Nadel wandert gleichmässig von aussen nach innen', () {
    double radius(double? progress) =>
        SoloLogoPainter.needleRadius(SoloLogoPainter.armAngle(progress));
    expect(radius(0), closeTo(32, 0.01));
    expect(radius(0.5), closeTo(24.5, 0.01));
    expect(radius(1), closeTo(17, 0.01));
    // Ruhestellung ausserhalb der Platte
    expect(radius(null), greaterThan(38));
  });

  test('Karten liegen verschieden schief, aber nie stark', () {
    final tilts = [for (final song in songs()) cardTilt(song.url)];
    expect(tilts.toSet().length, greaterThan(10));
    expect(tilts, contains(0));
    expect(tilts.every((tilt) => tilt.abs() < 0.1), isTrue);
    expect(cardTilt(songs().first.url), tilts.first);
  });
}
