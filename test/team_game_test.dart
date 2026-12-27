import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/services/team_game.dart';

void main() {
  SoloSong song(int i, int year) =>
      SoloSong(url: 'u$i', title: 'T$i', artist: 'I$i', year: year);

  TeamGame deal({int teams = 2, int cards = 120, bool sameYear = false}) =>
      TeamGame(
        [for (var i = 0; i < cards; i++) song(i, sameYear ? 1984 : 1900 + i)],
        teams: teams,
        random: Random(1),
      );

  int wrongGap(TeamGame game) => [
    for (var i = 0; i <= game.timeline.length; i++) i,
  ].firstWhere((gap) => !game.fits(gap));

  /// Spielt einen Zug ohne Zweifel.
  void play(TeamGame game, {required bool right, bool knowsSong = false}) {
    game
      ..lock(right ? game.correctGap : wrongGap(game))
      ..reveal();
    if (knowsSong) game.toggleKnowsSong();
    game.next();
  }

  /// Bringt jedes Team auf neun Karten.
  TeamGame almostWon(int teams) {
    final game = deal(teams: teams);
    for (var i = 0; i < 8 * teams; i++) {
      play(game, right: true);
    }
    expect(game.cardsOf(0), 9);
    expect(game.turn, 0);
    return game;
  }

  void expectSorted(TeamGame game) {
    for (var team = 0; team < game.teams; team++) {
      final years = [for (final song in game.timelineOf(team)) song.year];
      expect(years, [...years]..sort());
    }
  }

  test('jedes Team beginnt mit einer Karte und zwei Chips', () {
    final game = deal(teams: 3);
    for (var team = 0; team < 3; team++) {
      expect(game.cardsOf(team), 1);
      expect(game.chipsOf(team), 2);
    }
    expect(game.turn, 0);
  });

  test('richtig behält die Karte, falsch legt sie ab, dann ist das nächste '
      'Team dran', () {
    final game = deal();
    play(game, right: true);
    expect((game.cardsOf(0), game.turn), (2, 1));
    final lost = game.current;
    play(game, right: false);
    expect((game.cardsOf(1), game.turn), (1, 0));
    expect(game.discarded, [lost]);
    expectSorted(game);
  });

  test('Titel und Interpret geben einen Chip, auch bei falscher Stelle', () {
    final game = deal();
    play(game, right: false, knowsSong: true);
    expect(game.chipsOf(0), 3);
    // Nur nach dem Aufdecken und höchstens fünf
    game.toggleKnowsSong();
    expect(game.knowsSong, isFalse);
    for (var i = 0; i < 12; i++) {
      play(game, right: false, knowsSong: true);
    }
    expect((game.chipsOf(0), game.chipsOf(1)), (5, 5));
  });

  test('Überspringen kostet einen Chip und keinen Zug', () {
    final game = deal();
    final first = game.current;
    game.skip();
    expect(game.current, isNot(first));
    expect((game.chipsOf(0), game.turn), (1, 0));
    game.skip();
    expect(game.canSkip, isFalse);
    final last = game.current;
    game.skip();
    expect(game.current, last);
    expect(game.chipsOf(0), 0);
  });

  group('Kaufen', () {
    test('kostet drei Chips und geht auch ausserhalb des Zuges', () {
      final game = deal();
      expect(game.canBuy(1), isFalse);
      expect(game.buy(1), isNull);
      play(game, right: true);
      play(game, right: true, knowsSong: true);
      expect((game.turn, game.chipsOf(1)), (0, 3));
      final current = game.current;
      final card = game.buy(1);
      expect(card, isNotNull);
      expect(game.timelineOf(1), contains(card));
      expect((game.cardsOf(1), game.chipsOf(1)), (3, 0));
      expect(game.current, current, reason: 'der laufende Song bleibt');
      expectSorted(game);
    });

    test('ist nach dem Festlegen nicht mehr möglich', () {
      final game = deal();
      play(game, right: true, knowsSong: true);
      play(game, right: true);
      expect(game.canBuy(0), isTrue);
      game.lock(0);
      expect(game.canBuy(0), isFalse);
      expect(game.canSkip, isFalse);
    });
  });

  group('Anzweifeln', () {
    test('zu Recht: Die Karte wechselt das Team, der Chip ist weg', () {
      final game = deal(teams: 3);
      final card = game.current;
      game
        ..lock(wrongGap(game))
        ..challenge(1, game.correctGap)
        ..reveal();
      expect(game.receiver, 1);
      game.next();
      expect(game.timelineOf(1), contains(card));
      expect(
        [for (var team = 0; team < 3; team++) game.cardsOf(team)],
        [1, 2, 1],
      );
      expect(game.chipsOf(1), 1);
      expect(game.turn, 1);
      expectSorted(game);
    });

    test('zu Unrecht: Die Karte bleibt, der Chip ist weg', () {
      final game = deal();
      game
        ..lock(game.correctGap)
        ..challenge(1, wrongGap(game))
        ..reveal();
      expect(game.receiver, 0);
      game.next();
      expect((game.cardsOf(0), game.chipsOf(1)), (2, 1));
    });

    test('liegen alle falsch, bekommt niemand die Karte', () {
      final game = deal(teams: 3);
      play(game, right: true);
      play(game, right: true);
      play(game, right: true);
      final right = game.correctGap;
      final [first, second] = [
        for (var i = 0; i <= game.timeline.length; i++)
          if (i != right) i,
      ];
      game
        ..lock(first)
        ..challenge(2, second)
        ..reveal();
      expect(game.receiver, isNull);
      game.next();
      expect((game.cardsOf(2), game.chipsOf(2)), (2, 1));
    });

    test('bei gleichem Jahr behält das Team am Zug die Karte', () {
      final game = deal(sameYear: true)
        ..lock(0)
        ..challenge(1, 1)
        ..reveal();
      expect(game.receiver, 0);
    });

    test('der schnellste Zweifler bekommt die Karte', () {
      // Zwei richtige Stellen neben der Karte mit dem gleichen Jahr
      for (final (gaps, winner) in const [
        ([(1, 1), (2, 2)], 1),
        ([(2, 2), (1, 1)], 2),
      ]) {
        final game = TeamGame([
          for (var i = 0; i < 4; i++) song(i, 1950),
          for (var i = 4; i < 30; i++) song(i, 1950),
        ], teams: 3);
        game.timeline
          ..clear()
          ..addAll([song(90, 1960), song(91, 1970)]);
        game.current = song(92, 1970);
        game.lock(0);
        for (final (team, gap) in gaps) {
          game.challenge(team, gap);
        }
        game.reveal();
        expect(game.receiver, winner);
      }
    });

    test('pro Stelle ein Chip, pro Team ein Chip, nie das Team am Zug', () {
      final game = deal(teams: 4);
      for (var i = 0; i < 4; i++) {
        play(game, right: true);
      }
      // Erst nach dem Festlegen
      game.challenge(1, 2);
      expect(game.challenges, isEmpty);
      game
        ..lock(0)
        ..challenge(0, 1)
        ..challenge(1, 0)
        ..challenge(1, 1)
        ..challenge(1, 2)
        ..challenge(2, 1);
      expect(game.challenges, [(team: 1, gap: 1)]);
      expect(game.canChallenge(3), isTrue);
      game.challenge(3, 2);
      expect(game.canChallenge(2), isFalse, reason: 'keine Stelle mehr frei');
      expect(game.chipsOf(2), 2);
    });

    test('vor dem Aufdecken lässt sich der Chip zurücknehmen', () {
      final game = deal()
        ..lock(0)
        ..challenge(1, 1);
      expect(game.chipsOf(1), 1);
      game.withdraw(1);
      expect(game.chipsOf(1), 2);
      expect(game.isFree(1), isTrue);
      game
        ..challenge(1, 1)
        ..reveal()
        ..withdraw(1);
      expect(game.chipsOf(1), 1);
    });

    test('ohne Chips fragt niemand', () {
      final game = deal();
      for (var i = 0; i < 2; i++) {
        game
          ..lock(game.correctGap)
          ..challenge(1, wrongGap(game))
          ..reveal()
          ..next();
        play(game, right: true);
      }
      expect(game.chipsOf(1), 0);
      expect(game.canBeChallenged, isFalse);
    });
  });

  group('Ende', () {
    test('die Runde wird fertig gespielt', () {
      final game = almostWon(3);
      play(game, right: true);
      expect(game.isOver, isFalse);
      expect(game.rounds.isLastRound, isTrue);
      play(game, right: false);
      game
        ..lock(wrongGap(game))
        ..reveal();
      expect((game.isOver, game.winner), (true, 0));
      game.next();
      expect(game.cardsOf(0), 10);
    });

    test('bei Gleichstand spielen nur diese Teams weiter', () {
      final game = almostWon(3);
      play(game, right: true);
      play(game, right: false);
      play(game, right: true);
      expect(game.rounds.isTieBreak, isTrue);
      expect(game.turn, 0);

      // Das ausgeschiedene Team darf auch nicht mehr zweifeln oder kaufen
      game.lock(game.correctGap);
      expect(game.canChallenge(1), isFalse);
      expect(game.canChallenge(2), isTrue);
      expect(game.canBuy(1), isFalse);
      game
        ..reveal()
        ..next();
      expect(game.turn, 2);
      play(game, right: true);
      expect((game.isOver, game.turn), (false, 0));
      play(game, right: true);
      game
        ..lock(wrongGap(game))
        ..reveal();
      expect(game.winner, 0);
    });

    test('eine geklaute Karte kann entscheiden', () {
      final game = almostWon(2);
      play(game, right: true);
      game
        ..lock(wrongGap(game))
        ..challenge(0, game.correctGap)
        ..reveal();
      expect(game.winner, 0);
      game.next();
      expect(game.cardsOf(0), 11);
    });

    test('geht der Stapel aus, wird die Ablage neu gemischt', () {
      final game = deal(cards: 6);
      final seen = <SoloSong>{};
      for (var i = 0; i < 20; i++) {
        seen.add(game.current);
        play(game, right: false);
      }
      expect(game.isOver, isFalse);
      expect(seen, hasLength(4));
    });

    test('ohne Karten gewinnt, wer am meisten hat', () {
      final game = deal(cards: 5);
      play(game, right: true);
      play(game, right: false);
      play(game, right: true);
      game
        ..lock(game.correctGap)
        ..reveal();
      expect((game.isOver, game.winner), (true, 0));

      final tie = deal(cards: 4);
      play(tie, right: true);
      tie
        ..lock(tie.correctGap)
        ..reveal();
      expect((tie.isOver, tie.winner), (true, null));
    });
  });

  test('zufällige Partien enden, ohne dass Karten verloren gehen', () {
    for (var seed = 0; seed < 300; seed++) {
      final random = Random(seed);
      final teams = 2 + random.nextInt(5);
      final all = [for (var i = 0; i < 60; i++) song(i, 1950 + i ~/ 2)];
      final game = TeamGame(all, teams: teams, random: random);
      var turns = 0;
      while (true) {
        expect(++turns, lessThan(5000), reason: 'Partie $seed endet nicht');
        if (random.nextInt(6) == 0) game.skip();
        game.buy(random.nextInt(teams));
        game.lock(random.nextInt(game.timeline.length + 1));
        for (var team = 0; team < teams; team++) {
          game.challenge(team, random.nextInt(game.timeline.length + 1));
        }
        game.reveal();
        if (random.nextBool()) game.toggleKnowsSong();
        final isOver = game.isOver;
        game.next();
        expectSorted(game);
        for (var team = 0; team < teams; team++) {
          expect(game.chipsOf(team), inInclusiveRange(0, TeamGame.maxChips));
        }
        final placed = [
          for (var team = 0; team < teams; team++) ...game.timelineOf(team),
        ];
        expect(placed.toSet(), hasLength(placed.length));
        if (!isOver) continue;
        if (game.winner case final winner?) {
          for (var team = 0; team < teams; team++) {
            if (team == winner || !game.rounds.isPlaying(team)) continue;
            expect(game.cardsOf(team), lessThan(game.cardsOf(winner)));
          }
        }
        break;
      }
    }
  });
}
