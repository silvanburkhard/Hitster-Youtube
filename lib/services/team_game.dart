import 'dart:math';

import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/services/team_rounds.dart';

/// Chip, den ein zweifelndes Team in eine Lücke der fremden Zeitleiste legt.
typedef Challenge = ({int team, int gap});

/// Partie mehrerer Teams an einem Handy nach den offiziellen Regeln, ohne
/// Oberfläche. Reihenfolge und Stechen regelt [TeamRounds].
class TeamGame extends TimelineGame {
  TeamGame(List<SoloSong> songs, {required this.teams, Random? random})
    : assert(teams > 1),
      assert(songs.length > teams),
      _random = random,
      _deck = [...songs]..shuffle(random) {
    _timelines = [
      for (var i = 0; i < teams; i++) [_deck.removeLast()],
    ];
    current = _deck.removeLast();
  }

  static const startChips = 2;
  static const maxChips = 5;
  static const cardPrice = 3;

  final int teams;
  final Random? _random;
  final List<SoloSong> _deck;
  late final List<List<SoloSong>> _timelines;
  late final _chips = List.filled(teams, startChips);
  late final rounds = TeamRounds(teams, cardsOf);

  /// Chips auf der Zeitleiste, der schnellste zuerst.
  final challenges = <Challenge>[];

  /// Lücke, auf die sich das Team am Zug festgelegt hat.
  int? get lockedGap => _lockedGap;
  int? _lockedGap;

  bool get isRevealed => _isRevealed;
  bool _isRevealed = false;

  /// Team, das die aufgedeckte Karte bekommt; null = niemand.
  int? get receiver => _receiver;
  int? _receiver;

  /// Das Team am Zug hat Titel und Interpret genannt.
  bool get knowsSong => _knowsSong;
  bool _knowsSong = false;

  @override
  bool get isOver => _isOver;
  bool _isOver = false;

  /// Sieger, sobald die Partie vorbei ist. null dann nur, wenn die Karten bei
  /// Gleichstand ausgegangen sind.
  int? get winner => _winner;
  int? _winner;

  int get turn => rounds.turn;

  @override
  List<SoloSong> get timeline => _timelines[turn];

  List<SoloSong> timelineOf(int team) => _timelines[team];

  int cardsOf(int team) =>
      _timelines[team].length + (_receiver == team ? 1 : 0);

  int chipsOf(int team) => _chips[team] + (_knowsSong && team == turn ? 1 : 0);

  bool get _hasCards => _deck.isNotEmpty || discarded.isNotEmpty;

  /// Zieht eine Karte. Ist der Stapel leer, wird die Ablage neu gemischt.
  SoloSong _draw() {
    if (_deck.isEmpty) {
      _deck
        ..addAll(discarded)
        ..shuffle(_random);
      discarded.clear();
    }
    return _deck.removeLast();
  }

  void _insert(int team, SoloSong song) {
    final cards = _timelines[team];
    final gap = cards.indexWhere((other) => other.year > song.year);
    cards.insert(gap < 0 ? cards.length : gap, song);
  }

  // --- Vor dem Aufdecken --------------------------------------------------

  @override
  bool get canSkip => _lockedGap == null && _chips[turn] > 0 && _hasCards;

  /// Für einen Chip kommt ein anderer Song.
  @override
  void skip() {
    if (!canSkip) return;
    _chips[turn]--;
    discarded.add(current);
    current = _draw();
  }

  @override
  bool replaceBroken() {
    if (!_hasCards) return false;
    current = _draw();
    return true;
  }

  /// Kaufen darf jedes Team, auch wenn es nicht am Zug ist.
  bool canBuy(int team) =>
      _lockedGap == null &&
      !_isOver &&
      rounds.isPlaying(team) &&
      _chips[team] >= cardPrice &&
      _hasCards;

  /// Legt die nächste Karte vom Stapel ohne Raten in die Zeitleiste.
  SoloSong? buy(int team) {
    if (!canBuy(team)) return null;
    _chips[team] -= cardPrice;
    final card = _draw();
    _insert(team, card);
    return card;
  }

  /// Das Team am Zug legt sich fest. Ab jetzt dürfen die anderen zweifeln.
  void lock(int gap) => _lockedGap = gap;

  /// Mindestens ein anderes Team hat einen Chip zum Anzweifeln.
  bool get canBeChallenged =>
      [for (var team = 0; team < teams; team++) team].any(canChallenge);

  bool canChallenge(int team) =>
      !_isRevealed &&
      team != turn &&
      rounds.isPlaying(team) &&
      _chips[team] > 0 &&
      // Pro Lücke ein Chip, und eine gehört dem Team am Zug
      challenges.length < timeline.length &&
      challenges.every((challenge) => challenge.team != team);

  bool isFree(int gap) =>
      gap != _lockedGap &&
      challenges.every((challenge) => challenge.gap != gap);

  void challenge(int team, int gap) {
    if (_lockedGap == null || !canChallenge(team) || !isFree(gap)) return;
    _chips[team]--;
    challenges.add((team: team, gap: gap));
  }

  /// Nimmt den Chip vor dem Aufdecken wieder zurück.
  void withdraw(int team) {
    if (_isRevealed) return;
    final before = challenges.length;
    challenges.removeWhere((challenge) => challenge.team == team);
    _chips[team] += before - challenges.length;
  }

  // --- Aufdecken ----------------------------------------------------------

  /// Liegt das Team am Zug richtig, behält es die Karte. Sonst bekommt sie der
  /// schnellste Zweifler an einer richtigen Stelle. Chips sind so oder so weg.
  void reveal() {
    final gap = _lockedGap;
    if (gap == null || _isRevealed) return;
    _isRevealed = true;
    _receiver = fits(gap)
        ? turn
        : challenges
              .where((challenge) => fits(challenge.gap))
              .firstOrNull
              ?.team;

    final isOutOfCards = _receiver != null && !_hasCards;
    final leaders = isOutOfCards ? rounds.front : rounds.leaders;
    if (isOutOfCards || rounds.isRoundEnd && leaders.length == 1) {
      _isOver = true;
      _winner = leaders.length == 1 ? leaders.single : null;
    }
  }

  /// Wer Titel und Interpret nennt, bekommt einen Chip, egal wo die Karte lag.
  bool get canEarnChip => _isRevealed && _chips[turn] < maxChips;

  void toggleKnowsSong() {
    if (canEarnChip) _knowsSong = !_knowsSong;
  }

  /// Räumt die aufgedeckte Karte weg; ausser am Ende ist das nächste Team dran.
  @override
  void next() {
    if (!_isRevealed) return;
    _chips[turn] = chipsOf(turn);
    if (_receiver case final team? when team == turn) {
      timeline.insert(_lockedGap!, current);
    } else if (_receiver case final team?) {
      _insert(team, current);
    } else {
      discarded.add(current);
    }
    _receiver = null;
    _knowsSong = false;
    challenges.clear();
    if (_isOver) return;
    _isRevealed = false;
    _lockedGap = null;
    rounds.next();
    current = _draw();
  }
}
