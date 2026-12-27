import 'dart:math';

/// Reihenfolge der Teams bis zum Sieg. Jede Runde wird fertig gespielt; bei
/// Gleichstand geht es nur mit diesen Teams weiter, bis eines allein vorne ist.
class TeamRounds {
  /// [cardsOf] zählt die Karten eines Teams.
  TeamRounds(int teams, this._cardsOf)
    : _contenders = [for (var i = 0; i < teams; i++) i];

  /// So viele Karten braucht ein Team für den Sieg, die erste mitgezählt.
  static const goal = 10;

  final int Function(int team) _cardsOf;

  /// Teams, die noch um den Sieg spielen: alle, im Stechen nur jene mit
  /// Gleichstand.
  List<int> _contenders;

  bool get isTieBreak => _isTieBreak;
  bool _isTieBreak = false;

  /// Team am Zug.
  int get turn => _turn;
  int _turn = 0;

  bool isPlaying(int team) => _contenders.contains(team);

  bool get isRoundEnd => _contenders.isNotEmpty && _turn == _contenders.last;

  /// Teams mit den meisten Karten.
  List<int> get front {
    final most = _contenders.map(_cardsOf).fold(0, max);
    return [
      for (final team in _contenders)
        if (_cardsOf(team) == most) team,
    ];
  }

  /// Teams mit den meisten Karten, sobald es für den Sieg reicht.
  List<int> get leaders => [
    for (final team in front)
      if (_cardsOf(team) >= goal) team,
  ];

  /// Ein Team hat genug Karten, aber die anderen sind noch einmal dran.
  bool get isLastRound => !_isTieBreak && leaders.isNotEmpty;

  /// Das nächste Team ist dran. Steht es am Ende einer Runde unentschieden,
  /// spielen nur noch diese Teams weiter.
  void next() {
    if (_contenders.isEmpty) return;
    if (!isRoundEnd) {
      _turn = _contenders[_contenders.indexOf(_turn) + 1];
      return;
    }
    final leaders = this.leaders;
    if (leaders.isNotEmpty) {
      _contenders = leaders;
      _isTieBreak = true;
    }
    _turn = _contenders.first;
  }
}
