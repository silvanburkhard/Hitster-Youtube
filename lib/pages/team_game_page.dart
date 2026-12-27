import 'dart:async';

import 'package:hitster_youtube/pages/appear.dart';
import 'package:hitster_youtube/pages/game_table.dart';
import 'package:hitster_youtube/pages/team_chip.dart';
import 'package:hitster_youtube/pages/team_sheet.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/services/team_game.dart';
import 'package:hitster_youtube/services/team_rounds.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Partie mehrerer Teams an einem Handy, nach den offiziellen Regeln.
class TeamGamePage extends StatefulWidget {
  const TeamGamePage({super.key, required this.songs, required this.teams});

  final List<SoloSong> songs;
  final int teams;

  @override
  State<TeamGamePage> createState() => _TeamGamePageState();
}

class _TeamGamePageState extends GameTableState<TeamGamePage> {
  @override
  late TeamGame game = _newGame();

  late final _badges = [
    for (var team = 0; team < widget.teams; team++) GlobalKey(),
  ];

  /// Team, das gerade eine Stelle für seinen Chip sucht.
  int? _challenger;

  /// Festlegen und Aufdecken liegen auf demselben Knopf. Ein Doppeltipp würde
  /// sonst niemandem Zeit zum Anzweifeln lassen.
  Timer? _lock;

  TeamGame _newGame() => TeamGame(widget.songs, teams: widget.teams);

  /// In breiten Fenstern hat unten alles nebeneinander Platz.
  bool get _isWide => tableSize.width >= 760;

  @override
  void dispose() {
    _lock?.cancel();
    super.dispose();
  }

  // --- Ablauf -------------------------------------------------------------

  @override
  void startGame() => game = _newGame();

  /// Hat niemand einen Chip, gibt es nichts zu fragen.
  @override
  (String, VoidCallback) get placedAction => game.canBeChallenged
      ? (context.l10n.lockIn, _askForDoubts)
      : super.placedAction;

  void _askForDoubts() {
    final gap = openGap;
    if (!isPlaced || gap == null) return;
    haptic(HapticFeedback.mediumImpact);
    _lock = Timer(const Duration(milliseconds: 600), () {});
    setState(() {
      game.lock(gap);
      _challenger = null;
      phase = TablePhase.challenging;
    });
  }

  @override
  Future<void> reveal() async {
    if (_lock?.isActive ?? false) return;
    await super.reveal();
  }

  @override
  bool judge(int gap) {
    game
      ..lock(gap)
      ..reveal();
    return game.receiver == game.turn;
  }

  @override
  void onFinished() {
    if (game.winner != null) celebrate();
  }

  /// Wählt das zweifelnde Team; hat es schon einen Chip gelegt, kommt er
  /// zurück.
  void _tapChallenger(int team) {
    haptic(HapticFeedback.selectionClick);
    setState(() {
      if (_challenger == team) {
        _challenger = null;
      } else {
        game.withdraw(team);
        if (game.canChallenge(team)) _challenger = team;
      }
    });
  }

  void _challenge(int team, int gap) {
    haptic(HapticFeedback.mediumImpact);
    setState(() {
      game.challenge(team, gap);
      _challenger = null;
    });
  }

  Future<void> _openTeam(int team) async {
    if (isDragging) return;
    haptic(HapticFeedback.lightImpact);
    await showTeamSheet(
      context,
      game: game,
      team: team,
      canBuy: () => phase == TablePhase.choosing && game.canBuy(team),
      onBuy: () {
        haptic(HapticFeedback.successNotification);
        // Die gewählte Lücke könnte jetzt eine andere sein
        if (team == game.turn) takeBack();
        late final SoloSong? card;
        setState(() => card = game.buy(team));
        return card;
      },
    );
  }

  // --- Oberfläche ---------------------------------------------------------

  @override
  double get footerHeight => _isWide ? super.footerHeight : 168;

  @override
  double get hintHeight => _hint.isEmpty ? super.hintHeight : 88;

  @override
  Color get timelineBorder => teamColors[game.turn].withValues(alpha: 0.7);

  @override
  String get skipText => context.l10n.skipForChip;

  @override
  String get skipLabel => context.l10n.skipForChipLabel;

  @override
  String get verdict => isRight
      ? context.l10n.right
      : switch (game.receiver) {
          final team? => context.l10n.steals(team + 1),
          _ => context.l10n.wrong,
        };

  @override
  Color get verdictColor => switch (game.receiver) {
    final team? when !isRight => teamColors[team],
    _ => super.verdictColor,
  };

  /// Eine geklaute Karte fliegt zu ihrem neuen Team.
  @override
  Offset findExit() {
    final badge = switch (game.receiver) {
      final team? => _badges[team].currentContext?.findRenderObject(),
      _ => null,
    };
    return badge is RenderBox
        ? toTable(badge.localToGlobal(badge.size.center(Offset.zero)))
        : super.findExit();
  }

  @override
  Widget wrapTimeline(Widget timeline) =>
      Appear(key: ValueKey(game.turn), child: timeline);

  @override
  Widget buildStatus() => _buildBadges();

  Widget _buildBadges({bool isFinal = false}) {
    return Row(
      children: [
        for (var team = 0; team < widget.teams; team++)
          Expanded(
            child: _TeamBadge(
              key: isFinal ? null : _badges[team],
              team: team,
              cards: game.cardsOf(team),
              chips: game.chipsOf(team),
              isTurn: team == (isFinal ? game.winner : game.turn),
              isPlaying: game.rounds.isPlaying(team),
              showsGoal: widget.teams <= 4,
              onTap: () => _openTeam(team),
            ),
          ),
      ],
    );
  }

  String get _hint {
    if (!settings.knowsSolo) {
      return openGap == null ? context.l10n.dragHint : context.l10n.placedHint;
    }
    return game.canBuy(game.turn) ? context.l10n.buyHint : '';
  }

  @override
  Widget buildHint() {
    final number = game.turn + 1;
    return Column(
      children: [
        Semantics(
          liveRegion: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              game.rounds.isTieBreak
                  ? context.l10n.tieBreak(number)
                  : game.rounds.isLastRound
                  ? context.l10n.lastRound(number)
                  : context.l10n.teamTurn(number),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                height: 1.3,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        if (_hint.isNotEmpty) TableHint(_hint),
      ],
    );
  }

  /// Im Zweifel liegen auf der Zeitleiste die Chips und, solange ein Team
  /// wählt, dessen freie Stellen.
  @override
  Widget? buildGapMark(int gap) {
    if (phase == TablePhase.choosing) return super.buildGapMark(gap);
    for (final challenge in game.challenges) {
      if (challenge.gap == gap) {
        return Center(child: TeamChip(team: challenge.team, size: 32));
      }
    }
    final team = _challenger;
    if (phase != TablePhase.challenging || team == null || !game.isFree(gap)) {
      return null;
    }
    return GapButton(
      label: context.l10n.challengeAt(team + 1, describeGap(gap)),
      color: teamColors[team],
      iconColor: teamInk,
      size: 32,
      onTap: () => _challenge(team, gap),
    );
  }

  @override
  List<Widget> buildExtras() => [
    if (phase == TablePhase.challenging) _buildDoubts(),
    if (phase == TablePhase.revealed && game.canEarnChip)
      Positioned(
        // Bleibt stehen, wenn über ihm die Erklärung dazukommt
        key: const Key('knows-song'),
        left: _isWide ? tableSize.width / 2 + 150 : 16,
        right: 16,
        bottom: safeArea.bottom + (_isWide ? 28 : 94),
        child: Center(child: Appear(child: _buildKnowsSong())),
      ),
  ];

  /// Frage an die anderen Teams, dort wo vorher die neue Karte lag.
  Widget _buildDoubts() {
    final team = _challenger;
    return Positioned(
      top: timelineTop + timelineHeight + 12,
      bottom: safeArea.bottom + 96,
      left: 16,
      right: 16,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: (tableSize.width - 32).clamp(0, 460),
            child: Appear(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.anyDoubts,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      team == null
                          ? context.l10n.doubtHint
                          : context.l10n.doubtWhere(team + 1),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var team = 0; team < widget.teams; team++)
                        if (team != game.turn && game.rounds.isPlaying(team))
                          _buildChallenger(team),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChallenger(int team) {
    final hasPlaced = game.challenges.any((chip) => chip.team == team);
    final isActive = hasPlaced || team == _challenger;
    final isEnabled = isActive || game.canChallenge(team);
    final color = isActive ? teamInk : Colors.white;
    final onTap = isEnabled ? () => _tapChallenger(team) : null;
    return Semantics(
      button: true,
      enabled: isEnabled,
      selected: isActive,
      label: context.l10n.doubts(team + 1),
      excludeSemantics: true,
      onTap: onTap,
      child: ClickArea(
        onTap: onTap,
        child: Opacity(
          opacity: isEnabled ? 1 : 0.4,
          child: AnimatedContainer(
            key: ValueKey('challenger-$team'),
            duration: const Duration(milliseconds: 180),
            height: 52,
            padding: const EdgeInsets.fromLTRB(9, 0, 18, 0),
            decoration: BoxDecoration(
              color: isActive ? teamColors[team] : Colors.white12,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: teamColors[team], width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                hasPlaced
                    ? const SizedBox.square(
                        dimension: 30,
                        child: Icon(Icons.check, color: teamInk),
                      )
                    : TeamChip(team: team, size: 30),
                const SizedBox(width: 8),
                Text(
                  context.l10n.team(team + 1),
                  style: TextStyle(
                    color: color,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Das Handy hört nicht mit, also bestätigt der Tisch die Antwort.
  Widget _buildKnowsSong() {
    final isOn = game.knowsSong;
    void toggle() {
      haptic(HapticFeedback.selectionClick);
      setState(game.toggleKnowsSong);
    }

    return Semantics(
      button: true,
      checked: isOn,
      child: ClickArea(
        onTap: toggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isOn ? Colors.white : const Color(0xFF2B1B3D),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white54, width: 1.5),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Icon(
                  isOn ? Icons.check_circle : Icons.circle_outlined,
                  color: isOn ? teamInk : Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  context.l10n.knewSong,
                  style: TextStyle(
                    color: isOn ? teamInk : Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Ergebnis -----------------------------------------------------------

  @override
  List<SoloSong> get resultTimeline => switch (game.winner) {
    final team? => game.timelineOf(team),
    _ => const [],
  };

  @override
  List<Widget> buildSummary() => [
    FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        switch (game.winner) {
          final team? => context.l10n.teamWins(team + 1),
          _ => context.l10n.draw,
        },
        style: const TextStyle(
          color: Colors.white,
          fontSize: 34,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
    const SizedBox(height: 20),
    ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.teams * 110),
      child: SizedBox(height: 56, child: _buildBadges(isFinal: true)),
    ),
    const SizedBox(height: 14),
  ];
}

/// Nummer, Karten und Chips eines Teams in der Kopfzeile.
class _TeamBadge extends StatelessWidget {
  const _TeamBadge({
    super.key,
    required this.team,
    required this.cards,
    required this.chips,
    required this.isTurn,
    required this.isPlaying,
    required this.showsGoal,
    required this.onTap,
  });

  final int team;
  final int cards;
  final int chips;
  final bool isTurn;
  final bool isPlaying;

  /// Zeigt das Ziel neben der Kartenzahl, solange der Platz reicht.
  final bool showsGoal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = teamColors[team];
    return Semantics(
      button: true,
      selected: isTurn,
      label: context.l10n.team(team + 1),
      value: context.l10n.teamStatus(cards, TeamRounds.goal, chips),
      excludeSemantics: true,
      onTap: onTap,
      child: ClickArea(
        onTap: onTap,
        child: Opacity(
          opacity: isPlaying ? 1 : 0.45,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isTurn ? color.withValues(alpha: 0.28) : Colors.white10,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isTurn ? color : Colors.white24,
                width: 2,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Row(
                    children: [
                      TeamChip(team: team, size: 20),
                      const SizedBox(width: 5),
                      Text(
                        showsGoal && cards < TeamRounds.goal
                            ? '$cards/${TeamRounds.goal}'
                            : '$cards',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ChipCount(chips: chips, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
