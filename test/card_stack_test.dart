import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/services/card_stack.dart';
import 'package:hitster_youtube/services/database_helper.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/services/team_rounds.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<SoloSong> songs(int count) => [
    for (var i = 0; i < count; i++)
      SoloSong(
        cardUrl: 'karte$i',
        url: 'url$i',
        title: 'Titel $i',
        artist: 'Interpret $i',
        year: 1960 + i,
      ),
  ];

  test('ohne Teams kommt jede Karte genau einmal, dann ist er leer', () {
    final stack = CardStack(songs(20));
    final seen = <String>{};
    expect(stack.remaining, 20);
    while (stack.current != null) {
      expect(stack.isRevealed, isFalse);
      seen.add(stack.current!.cardUrl);
      stack
        ..reveal()
        ..next();
    }
    expect(seen, hasLength(20));
    expect(stack.remaining, 0);
    stack
      ..reveal()
      ..next();
    expect(stack.isRevealed, isFalse);

    expect(stack.reshuffle(), isTrue);
    expect(stack.remaining, 20);
    expect(stack.current, isNotNull);
  });

  test('jedes Team beginnt mit einer Karte und ist reihum dran', () {
    final stack = CardStack(songs(30), teams: 3);
    expect(stack.remaining, 27);
    expect([0, 1, 2].map((t) => stack.timelineOf(t).length), [1, 1, 1]);
    final turns = [
      for (var i = 0; i < 4; i++)
        () {
          final turn = stack.turn;
          stack
            ..reveal()
            ..next();
          return turn;
        }(),
    ];
    expect(turns, [0, 1, 2, 0]);
  });

  test('Karten landen nach Jahr sortiert beim gewählten Team', () {
    final stack = CardStack(songs(40), teams: 2, random: Random(1));
    // Verdeckte Karten kann niemand bekommen
    stack.give(0);
    expect(stack.receiver, isNull);

    for (var i = 0; i < 5; i++) {
      final card = stack.current!;
      stack
        ..reveal()
        ..give(0)
        ..give(1);
      expect(stack.timelineOf(1), contains(card));
      expect(stack.timelineOf(0), isNot(contains(card)));
      stack.next();
      expect(stack.timelineOf(1), contains(card));
    }
    final years = [for (final song in stack.timelineOf(1)) song.year];
    expect(years, hasLength(6));
    expect(years, [...years]..sort());

    // Nochmals dasselbe Team nimmt die Karte zurück
    stack
      ..reveal()
      ..give(1)
      ..give(1)
      ..next();
    expect(stack.timelineOf(1), hasLength(6));
  });

  /// Spielt eine Karte aus; [receiver] bekommt sie.
  void play(CardStack stack, [int? receiver]) {
    stack.reveal();
    if (receiver != null) stack.give(receiver);
    stack.next();
  }

  /// Bringt jedes Team durch eigene Züge auf neun Karten.
  CardStack almostWon(int teams) {
    final stack = CardStack(songs(90), teams: teams);
    for (var i = 0; i < 8 * teams; i++) {
      play(stack, stack.turn);
    }
    expect(stack.timelineOf(0), hasLength(9));
    expect(stack.turn, 0);
    expect(stack.isLastRound, isFalse);
    return stack;
  }

  test('zehn Karten gewinnen erst, wenn die Runde zu Ende ist', () {
    final stack = almostWon(3)
      ..reveal()
      ..give(0);
    expect(stack.timelineOf(0), hasLength(TeamRounds.goal));
    expect(stack.winner, isNull);
    stack.next();
    expect(stack.isLastRound, isTrue);
    play(stack);
    expect(stack.turn, 2);
    stack.reveal();
    expect(stack.winner, 0);

    // Holt das letzte Team auf, ist wieder alles offen
    stack.give(2);
    expect(stack.winner, isNull);
    stack.give(2);
    expect(stack.winner, 0);
    final last = stack.current;
    stack.next();
    expect(stack.current, last, reason: 'nach dem Sieg geht es nicht weiter');
  });

  test('bei Gleichstand spielen nur diese Teams bis zur Entscheidung', () {
    final stack = almostWon(4);
    play(stack, 0);
    play(stack);
    play(stack, 2);
    play(stack, 3);
    expect(stack.isTieBreak, isTrue);
    expect([0, 1, 2, 3].map(stack.isPlaying), [true, false, true, true]);

    // Team 2 bekommt keine Karte mehr
    expect(stack.turn, 0);
    stack
      ..reveal()
      ..give(1);
    expect(stack.receiver, isNull);

    // Alle richtig oder alle falsch: nochmals eine Runde
    stack.next();
    expect(stack.turn, 2);
    play(stack);
    expect(stack.turn, 3);
    play(stack);
    expect([0, 1, 2, 3].map(stack.isPlaying), [true, false, true, true]);

    // Zwei ziehen gleich, das dritte scheidet aus
    play(stack, 0);
    play(stack);
    play(stack, 3);
    expect([0, 1, 2, 3].map(stack.isPlaying), [true, false, false, true]);

    play(stack);
    expect(stack.turn, 3);
    stack.reveal();
    expect(stack.winner, isNull);
    stack.give(3);
    expect(stack.winner, 3);
  });

  test('zwei Teams mit Gleichstand spielen ebenfalls weiter', () {
    final stack = almostWon(2);
    play(stack, 0);
    play(stack, 1);
    expect(stack.isTieBreak, isTrue);
    expect(stack.isLastRound, isFalse);
    play(stack, 0);
    stack.reveal();
    expect(stack.winner, 0);
  });

  test('eine getauschte Karte kostet keinen Zug', () {
    final stack = CardStack(songs(20), teams: 2);
    final first = stack.current;
    stack.swap();
    expect(stack.current, isNot(first));
    expect(stack.turn, 0);
    // Aufgedeckt ist es zu spät
    final second = stack.current;
    stack
      ..reveal()
      ..swap();
    expect(stack.current, second);
  });

  test('neu gemischt wird nur, was in keiner Zeitleiste liegt', () {
    final stack = CardStack(songs(12), teams: 2);
    final kept = stack.current!;
    stack
      ..reveal()
      ..give(0)
      ..next();
    while (stack.current != null) {
      stack
        ..reveal()
        ..next();
    }
    expect(stack.reshuffle(), isTrue);
    expect(stack.remaining, 9);
    while (stack.current != null) {
      expect(stack.current, isNot(kept));
      stack
        ..reveal()
        ..give(1)
        ..next();
    }
    expect(stack.reshuffle(), isFalse);
  });

  test('jeder QR-Code führt beim Scannen zum gleichen Song', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final folder = await Directory.systemTemp.createTemp('hitster_stack');
    await databaseFactory.setDatabasesPath(folder.path);
    final helper = DatabaseHelper.instance;
    addTearDown(() async {
      await (await helper.database).close();
      await folder.delete(recursive: true);
    });

    final packs = [...SoloPack.featured, ...SoloPack.editions];
    for (final pack in packs) {
      final songs = await helper.getSoloSongs(pack);
      expect(
        songs.map((song) => song.cardUrl).toSet(),
        hasLength(songs.length),
        reason: pack.id,
      );
      for (final song in [songs.first, songs[songs.length ~/ 2], songs.last]) {
        final card = await helper.getSongByHitsterUrl(song.cardUrl);
        expect(card?['URL'], song.url, reason: song.cardUrl);
        expect(card?['Year'], song.year, reason: song.cardUrl);
      }
    }
  });
}
