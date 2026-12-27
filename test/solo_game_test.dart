import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/services/solo_game.dart';

SoloSong song(int year, {String? url, String? title}) => SoloSong(
  url: url ?? 'url$year',
  title: title ?? 'Titel $year',
  artist: 'Interpret',
  year: year,
);

void main() {
  test('gleiche Jahre passen auf beiden Seiten', () {
    final game = SoloGame([song(1980), song(1990)]);
    game.timeline
      ..clear()
      ..addAll([song(1970), song(1980), song(1990)]);
    game.current = song(1980, url: 'b');
    expect([0, 1, 2, 3].map(game.fits), [false, true, true, false]);
  });

  test('richtig gibt Punkte mit Serie, falsch kostet ein Leben', () {
    final game = SoloGame([for (var y = 1960; y < 2000; y++) song(y)]);
    int right() => [
      for (var gap = 0; gap <= game.timeline.length; gap++)
        if (game.fits(gap)) gap,
    ].first;
    int wrong() => game.fits(0) ? game.timeline.length : 0;

    expect(game.guess(right()), 100);
    game.next();
    expect(game.guess(right()), 120);
    game.next();
    expect(game.timeline, hasLength(3));

    expect(game.guess(wrong()), 0);
    game.next();
    expect(game.timeline, hasLength(3));
    expect(game.lives, 2);
    expect(game.guess(right()), 100);
    game.next();

    while (!game.isOver) {
      game.guess(right());
      game.next();
    }
    expect(game.isWon, isTrue);
    expect(game.correct, SoloGame.goal);
    final years = [for (final s in game.timeline) s.year];
    expect(years, [...years]..sort());
  });

  test('drei Fehler beenden das Spiel, Überspringen geht nur einmal', () {
    final game = SoloGame([for (var y = 1960; y < 2000; y++) song(y)]);
    final first = game.current;
    game.skip();
    final second = game.current;
    expect(second, isNot(first));
    game.skip();
    expect(game.current, second);

    for (var i = 0; i < 3; i++) {
      expect(game.isOver, isFalse);
      game.guess(game.fits(0) ? 1 : 0);
      game.next();
    }
    expect(game.isOver, isTrue);
    expect(game.isWon, isFalse);
  });

  test('Songfilter behält nur verlässliche Songs', () {
    SoloRow row(SoloSong song, {String set = 'ch', String status = ''}) =>
        (set: set, status: status, song: song);
    final songs = selectSoloSongs([
      row(song(1980)),
      row(song(1980)),
      row(song(0)),
      row(song(1981), status: 'offen'),
      // Widerspruch mit einer anderen Ausgabe
      row(song(1982, url: 'x', title: 'X')),
      row(
        song(1983, url: 'x', title: 'Y'),
        set: 'de',
      ),
      row(song(1984), set: 'de'),
    ], SoloPack.swiss);
    expect(songs.map((s) => s.year), [1980]);
  });

  test('beim deutschen Original gilt bei Widerspruch das eigene Jahr', () {
    final rows = <SoloRow>[
      (set: 'ch', status: '', song: song(2007, url: 'x', title: 'X')),
      (set: 'de', status: '', song: song(1975, url: 'x', title: 'X')),
    ];
    final original = SoloPack.editions.firstWhere((pack) => pack.id == 'de');
    expect(selectSoloSongs(rows, original).single.year, 1975);
    expect(selectSoloSongs(rows, SoloPack.all).single.year, 1975);
    expect(selectSoloSongs(rows, SoloPack.swiss), isEmpty);
  });
}
