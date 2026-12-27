import 'dart:math';

import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/services/solo_editions.dart';

/// Motive der selbst gezeichneten Titelbilder.
enum SoloCover {
  records,
  rock,
  heart,
  boombox,
  film,
  mountains,
  beach,
  tree,
  disco,
  balloons,
  bingo,
  versus,
  microphone;

  /// Passendes Motiv zum Namen einer Version.
  static SoloCover forName(String name) {
    final text = name.toLowerCase();
    bool has(List<String> words) => words.any(text.contains);
    if (has(['christmas'])) return tree;
    if (has(['summer'])) return beach;
    if (has(['rock', 'wacken'])) return rock;
    if (has(['soundtracks'])) return film;
    if (has(['hip hop', 'radio', 'bayern', 'los 40'])) return boombox;
    if (has(['guilty', 'disco'])) return disco;
    if (has(['celebration', 'festen'])) return balloons;
    if (has(['bingo'])) return bingo;
    if (has(['battle'])) return versus;
    if (has(['mic'])) return microphone;
    if (has(['schlager'])) return heart;
    return records;
  }
}

/// Songauswahl für den Solo-Modus. [sets] sind die Versionen in der
/// Datenbank; leer = alle Songs der [region].
class SoloPack {
  const SoloPack._(
    this.id,
    this._label,
    this.cover,
    this.sets, {
    this.region = 'de',
    this.country,
  });

  static const all = SoloPack._('all', 'Alles gemischt', SoloCover.records, []);
  static const rock = SoloPack._('rock', 'Rock', SoloCover.rock, [
    'de-aaaa0039',
    'de-aaaa0080',
  ]);
  static const schlager = SoloPack._('schlager', 'Schlager', SoloCover.heart, [
    'de-aaaa0007',
  ]);
  static const hipHop = SoloPack._('hipHop', 'Hip-Hop', SoloCover.boombox, [
    'de-aaaa0059',
  ]);
  static const soundtracks = SoloPack._(
    'soundtracks',
    'Soundtracks',
    SoloCover.film,
    ['de-aaaa0026', 'de-aaaa0027'],
  );
  static const swiss = SoloPack._('swiss', 'Schweiz', SoloCover.mountains, [
    'ch',
  ]);

  /// Schnellauswahl auf der Startseite des Modus.
  static const featured = [all, rock, schlager, hipHop, soundtracks, swiss];

  /// Jede einzelne Version, nach Land sortiert.
  static final editions = [
    for (final (country, label, set) in soloEditions)
      SoloPack._(
        set,
        label,
        set == 'ch' ? SoloCover.mountains : SoloCover.forName(label),
        [set],
        // Deutsche und Schweizer Versionen teilen sich eine Region
        region: set == 'ch' ? 'de' : set.split('-').first,
        country: country,
      ),
  ];

  /// Schlüssel für den gespeicherten Rekord.
  final String id;
  final String _label;
  final SoloCover cover;
  final List<String> sets;

  /// Songs dieser Region werden auf widersprüchliche Jahre verglichen.
  final String region;

  /// Deutscher Name des Landes; für die Anzeige siehe [countryName].
  final String? country;

  /// Kurzes Landeskürzel für die Kachel; null bei Paketen ohne Land.
  String? code(AppLocalizations l10n) => country == null
      ? null
      : switch (id.split('-').first) {
          'nordics' => 'NORD',
          'baltics' => 'BALT',
          'global' => l10n.codeGlobal,
          final code => code.toUpperCase(),
        };

  String label(AppLocalizations l10n) => switch (id) {
    'all' => l10n.packAll,
    'swiss' => l10n.packSwiss,
    _ => _label,
  };

  String? countryName(AppLocalizations l10n) =>
      l10n.localeName == 'de' ? country : englishCountries[country] ?? country;

  String fullName(AppLocalizations l10n) =>
      [?countryName(l10n), label(l10n)].join(': ');
}

class SoloSong {
  const SoloSong({
    required this.url,
    required this.title,
    required this.artist,
    required this.year,
    this.cardUrl = '',
  });

  /// Adresse des Songs auf YouTube.
  final String url;
  final String title;
  final String artist;
  final int year;

  /// Adresse im QR-Code der Karte. Nur geladen, wo der Kartenstapel sie
  /// braucht, siehe [DatabaseHelper.getSoloSongs].
  final String cardUrl;
}

/// Eine Zeile aus der Datenbank, bevor unbrauchbare Songs aussortiert sind.
typedef SoloRow = ({String set, String status, SoloSong song});

String _name(SoloSong song) => '${song.artist}\n${song.title}'.toLowerCase();

/// Behält Songs aus [pack], deren Jahr verlässlich ist, jeden nur einmal.
/// Widersprüche werden über alle übergebenen Zeilen hinweg gesucht; beim
/// deutschen Original gilt immer das eigene Jahr.
List<SoloSong> selectSoloSongs(List<SoloRow> rows, SoloPack pack) =>
    _songsOf(_reliableRows(rows), pack);

/// Anzahl Songs für jedes der [packs], die sich die Region der [rows] teilen.
Map<String, int> countSoloSongs(List<SoloRow> rows, List<SoloPack> packs) {
  final reliable = _reliableRows(rows);
  return {for (final pack in packs) pack.id: _songsOf(reliable, pack).length};
}

List<SoloRow> _reliableRows(List<SoloRow> rows) {
  final years = <String, Set<int>>{};
  for (final (set: _, status: _, :song) in rows) {
    if (song.year == 0) continue;
    years.putIfAbsent(song.url, () => {}).add(song.year);
    years.putIfAbsent(_name(song), () => {}).add(song.year);
  }
  return [
    for (final row in rows)
      if (row.status != 'offen' &&
          row.song.year != 0 &&
          // Titel mit kaputten Umlauten
          !_name(row.song).contains('\uFFFD') &&
          (row.set == 'de' ||
              years[row.song.url]!.length == 1 &&
                  years[_name(row.song)]!.length == 1))
        row,
  ];
}

List<SoloSong> _songsOf(List<SoloRow> reliable, SoloPack pack) {
  final seen = <String>{};
  return [
    for (final (:set, status: _, :song) in reliable)
      if ((pack.sets.isEmpty || pack.sets.contains(set)) &&
          !seen.contains(song.url) &&
          seen.add(_name(song)))
        () {
          seen.add(song.url);
          return song;
        }(),
  ];
}

/// Partie, in der verdeckte Songs in eine Zeitleiste kommen.
abstract class TimelineGame {
  /// Aufgedeckte Songs, in die der aktuelle gehört, nach Jahr sortiert.
  List<SoloSong> get timeline;
  late SoloSong current;

  /// Falsch eingeordnete und übersprungene Songs, der neuste zuletzt.
  final discarded = <SoloSong>[];

  bool get canSkip;
  bool get isOver;

  /// Lücke [gap] liegt vor der Karte mit diesem Index. Gleiche Jahre zählen
  /// auf beiden Seiten.
  bool fits(int gap) =>
      (gap == 0 || timeline[gap - 1].year <= current.year) &&
      (gap == timeline.length || timeline[gap].year >= current.year);

  /// Erste Lücke, in die der aktuelle Song passt.
  int get correctGap {
    var gap = 0;
    while (!fits(gap)) {
      gap++;
    }
    return gap;
  }

  /// Räumt den aufgedeckten Song weg und zieht den nächsten.
  void next();

  void skip();

  /// Ersetzt einen nicht abspielbaren Song, ohne dass es etwas kostet.
  bool replaceBroken();
}

/// Regeln und Spielstand einer Solo-Partie, ohne Oberfläche.
class SoloGame extends TimelineGame {
  SoloGame(List<SoloSong> songs, {Random? random})
    : assert(songs.length > 1),
      _deck = [...songs]..shuffle(random) {
    timeline.add(_deck.removeLast());
    current = _deck.removeLast();
  }

  static const maxLives = 3;
  static const goal = 10;

  final List<SoloSong> _deck;

  @override
  final timeline = <SoloSong>[];

  int lives = maxLives;
  int correct = 0;
  int score = 0;
  int streak = 0;

  @override
  bool canSkip = true;

  int? _correctGap;

  bool get isWon => correct >= goal;

  @override
  bool get isOver => isWon || lives == 0 || _deck.isEmpty;

  /// Wertet die Lücke und gibt die gewonnenen Punkte zurück, 0 = falsch.
  int guess(int gap) {
    if (!fits(gap)) {
      lives--;
      streak = 0;
      return 0;
    }
    _correctGap = gap;
    final points = 100 + 20 * streak;
    correct++;
    streak++;
    score += points;
    return points;
  }

  /// Legt einen richtigen Song fest in die Leiste, einen falschen auf die
  /// Ablage, und zieht den nächsten.
  @override
  void next() {
    if (_correctGap case final gap?) {
      timeline.insert(gap, current);
    } else {
      discarded.add(current);
    }
    _correctGap = null;
    if (!isOver) current = _deck.removeLast();
  }

  @override
  void skip() {
    if (!canSkip || _deck.isEmpty) return;
    canSkip = false;
    discarded.add(current);
    current = _deck.removeLast();
  }

  @override
  bool replaceBroken() {
    if (_deck.isEmpty) return false;
    current = _deck.removeLast();
    return true;
  }
}
