import 'dart:math';

import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/services/team_rounds.dart';

/// Kartenstapel auf dem Handy in der Tischmitte, ohne Oberfläche. Mit [teams]
/// grösser als 0 führt er auch die Zeitleisten.
class CardStack {
  CardStack(List<SoloSong> songs, {int teams = 0, Random? random})
    : assert(songs.length > teams),
      _random = random,
      _deck = [...songs]..shuffle(random) {
    // Wie am Tisch beginnt jedes Team mit einer offenen Karte
    _timelines = [
      for (var i = 0; i < teams; i++) [_deck.removeLast()],
    ];
    _draw();
  }

  final Random? _random;
  final List<SoloSong> _deck;
  final _discarded = <SoloSong>[];
  late final List<List<SoloSong>> _timelines;

  /// Oberste Karte; null = der Stapel ist leer.
  SoloSong? get current => _current;
  SoloSong? _current;

  bool get isRevealed => _isRevealed;
  bool _isRevealed = false;

  late final _rounds = TeamRounds(teams, (team) => timelineOf(team).length);

  bool get isTieBreak => _rounds.isTieBreak;
  bool get isLastRound => _rounds.isLastRound;
  bool isPlaying(int team) => _rounds.isPlaying(team);

  /// Team am Zug.
  int get turn => _rounds.turn;

  /// Team, das die aufgedeckte Karte bekommt; null = niemand.
  int? get receiver => _receiver;
  int? _receiver;

  int get teams => _timelines.length;

  /// Karten im Stapel, die oberste mitgezählt.
  int get remaining => _deck.length + (_current == null ? 0 : 1);

  /// Zeitleiste nach Jahr, samt der Karte, die das Team gerade bekommt.
  List<SoloSong> timelineOf(int team) {
    final cards = [..._timelines[team]];
    if (_receiver != team) return cards;
    final card = _current!;
    final gap = cards.indexWhere((other) => other.year > card.year);
    return cards..insert(gap < 0 ? cards.length : gap, card);
  }

  /// Sieger, wenn die Runde mit der aufgedeckten Karte zu Ende geht. Bei
  /// Gleichstand gibt es noch keinen.
  int? get winner => switch (_rounds.leaders) {
    [final team] when _isRevealed && _rounds.isRoundEnd => team,
    _ => null,
  };

  void reveal() => _isRevealed = _current != null;

  /// Gibt die aufgedeckte Karte [team]; beim gleichen Team nochmals wieder weg.
  void give(int team) {
    if (!_isRevealed || !isPlaying(team)) return;
    _receiver = _receiver == team ? null : team;
  }

  /// Legt die aufgedeckte Karte ab und zieht die nächste.
  void next() {
    if (!_isRevealed || winner != null) return;
    _rounds.next();
    if (_receiver case final team?) {
      _timelines[team] = timelineOf(team);
    } else {
      _discarded.add(_current!);
    }
    _draw();
  }

  /// Ersetzt eine Karte, deren Song nicht läuft. Das Team bleibt am Zug.
  void swap() {
    if (_isRevealed || _current == null) return;
    _discarded.add(_current!);
    _draw();
  }

  /// Mischt alle abgelegten Karten zu einem neuen Stapel. false, wenn keine
  /// abgelegt sind.
  bool reshuffle() {
    if (_discarded.isEmpty) return false;
    _deck
      ..addAll(_discarded)
      ..shuffle(_random);
    _discarded.clear();
    _draw();
    return true;
  }

  void _draw() {
    _receiver = null;
    _isRevealed = false;
    _current = _deck.isEmpty ? null : _deck.removeLast();
  }
}
