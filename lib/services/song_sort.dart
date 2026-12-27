import 'package:collection/collection.dart';
import 'package:hitster_youtube/services/solo_game.dart';

/// Wonach eine Songliste sortiert ist; [card] = Reihenfolge der Karten.
enum SongSort { card, year, title, artist }

/// [songs] müssen in der Reihenfolge der Karten kommen. Bei Gleichstand
/// bleibt sie erhalten.
List<SoloSong> sortSongs(
  List<SoloSong> songs,
  SongSort sort, {
  bool descending = false,
}) {
  final sorted = switch (sort) {
    SongSort.card => songs,
    SongSort.year => songs.sortedBy<num>((song) => song.year),
    SongSort.title => _byText(songs, (song) => song.title),
    SongSort.artist => _byText(songs, (song) => song.artist),
  };
  return descending ? sorted.reversed.toList() : sorted;
}

List<SoloSong> _byText(
  List<SoloSong> songs,
  String Function(SoloSong) textOf,
) => [
  for (final (_, song) in [
    for (final song in songs) (_sortKey(textOf(song)), song),
  ].sortedBy((entry) => entry.$1))
    song,
];

const _accents = 'àáâãäåæçèéêëìíîïñòóôõöøùúûüýąćęłńśźżčďěňřšťůžőűþð';
const _letters = 'aaaaaaaceeeeiiiinoooooouuuuyacelnszzcdenrstuzoutd';

/// Ohne Akzente und Satzzeichen, damit «Édith Piaf» bei E steht.
String _sortKey(String text) => text
    .toLowerCase()
    .split('')
    .map((char) {
      final index = _accents.indexOf(char);
      return index < 0 ? char : _letters[index];
    })
    .join()
    .replaceAll(RegExp(r'[^\p{L}\p{N} ]', unicode: true), '')
    .trim();
