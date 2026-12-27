import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:hitster_youtube/pages/appear.dart';
import 'package:hitster_youtube/pages/quit_dialog.dart';
import 'package:hitster_youtube/pages/solo_card.dart';
import 'package:hitster_youtube/pages/solo_table.dart';
import 'package:hitster_youtube/pages/stack_card.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/card_stack.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/services/team_rounds.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';

const _maxCardSize = 560.0;
const _smallCardSize = 84.0;

/// Handy in der Tischmitte: Es zeigt den QR-Code der obersten Karte, die ein
/// anderes Handy scannt, und mit [teams] auch deren Zeitleisten.
class CardStackPage extends StatefulWidget {
  const CardStackPage({super.key, required this.songs, this.teams = 0});

  final List<SoloSong> songs;

  /// Anzahl Teams mit eigener Zeitleiste; 0 = nur der Stapel.
  final int teams;

  @override
  State<CardStackPage> createState() => _CardStackPageState();
}

class _CardStackPageState extends State<CardStackPage>
    with SingleTickerProviderStateMixin {
  late CardStack _stack = _shuffle();
  late final _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  final _newCard = GlobalKey();

  /// Aufdecken und Weiter liegen auf demselben Knopf. Ein Doppeltipp würde
  /// sonst die nächste Karte verraten, bevor sie jemand gescannt hat.
  Timer? _lock;

  /// Angetipptes Team, dessen Zeitleiste statt jener am Zug zu sehen ist.
  int? _viewed;

  /// Team, dessen Sieg gerade gefeiert wird.
  int? _winner;

  CardStack _shuffle() => CardStack(widget.songs, teams: widget.teams);

  bool get _hasTeams => widget.teams > 0;

  @override
  void dispose() {
    _lock?.cancel();
    _confetti.dispose();
    super.dispose();
  }

  void _act(Future<void> Function() feedback, VoidCallback action) {
    if (_lock?.isActive ?? false) return;
    _lock = Timer(StackCard.flipDuration, () {});
    haptic(feedback);
    setState(() {
      _viewed = null;
      action();
    });
  }

  void _reveal() => _act(HapticFeedback.mediumImpact, _stack.reveal);

  void _next() => _act(HapticFeedback.lightImpact, _stack.next);

  void _swap() => _act(HapticFeedback.lightImpact, _stack.swap);

  void _reshuffle() => _act(HapticFeedback.mediumImpact, () {
    // Liegen alle Karten in den Zeitleisten, beginnt ein neues Spiel
    if (!_stack.reshuffle()) _stack = _shuffle();
  });

  void _celebrate() {
    _act(HapticFeedback.successNotification, () => _winner = _stack.winner);
    if (_winner != null && !isCalm(context)) _confetti.forward(from: 0);
  }

  void _restart() {
    haptic(HapticFeedback.mediumImpact);
    _confetti.reset();
    setState(() {
      _winner = null;
      _stack = _shuffle();
    });
  }

  /// Verdeckt zeigt es die Zeitleiste des Teams, aufgedeckt bekommt es die
  /// Karte.
  void _tapTeam(int team) {
    haptic(HapticFeedback.selectionClick);
    setState(() {
      if (_stack.isRevealed) {
        _stack.give(team);
      } else {
        _viewed = team;
      }
    });
    if (_stack.receiver == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final card = _newCard.currentContext;
      if (card == null) return;
      Scrollable.ensureVisible(
        card,
        alignment: 0.5,
        duration: Duration(milliseconds: isCalm(card) ? 0 : 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _close() async {
    if (_winner != null) {
      Navigator.pop(context);
      return;
    }
    haptic(HapticFeedback.lightImpact);
    final quit = await showQuitDialog(context);
    if (quit && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _winner != null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            const SoloTable(),
            SafeArea(
              child: _winner == null ? _buildGame() : _buildResult(_winner!),
            ),
            IgnorePointer(
              child: CustomPaint(painter: ConfettiPainter(_confetti)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGame() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final card = Center(child: _buildStack());
              final controls = _buildControls();
              // In breiten, niedrigen Fenstern bliebe über den Knöpfen kaum
              // Platz für den Code
              if (constraints.maxWidth > constraints.maxHeight * 1.2) {
                return Row(
                  children: [
                    Expanded(child: card),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(child: controls),
                      ),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(child: card),
                  controls,
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            // Ein Umbruch würde dem QR-Code Platz wegnehmen
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                context.l10n.cardsLeft(_stack.remaining),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (_stack.current != null && !_stack.isRevealed)
            TextButton(onPressed: _swap, child: Text(context.l10n.swapCard)),
          IconButton(
            tooltip: context.l10n.quitGame,
            onPressed: _close,
            icon: const Icon(Icons.close, color: Colors.white, size: 30),
          ),
        ],
      ),
    );
  }

  Widget _buildStack() {
    final song = _stack.current;
    if (song == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          context.l10n.stackEmpty,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxCardSize),
        child: AspectRatio(
          aspectRatio: 1,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Die nächsten Karten schauen schief unter der obersten hervor
              for (final (index, angle) in const [(2, -0.045), (1, 0.03)])
                if (_stack.remaining > index)
                  Transform.rotate(angle: angle, child: const StackCardShape()),
              Appear(
                key: ValueKey(song.cardUrl),
                child: StackCard(song: song, isRevealed: _stack.isRevealed),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    final l10n = context.l10n;
    final (label, action) = switch (_stack) {
      CardStack(current: null) => (l10n.reshuffle, _reshuffle),
      CardStack(isRevealed: false) => (l10n.reveal, _reveal),
      CardStack(winner: _?, receiver: null) => (l10n.nobodyResult, _celebrate),
      CardStack(winner: _?) => (l10n.toResult, _celebrate),
      CardStack(receiver: null) when _hasTeams => (l10n.nobodyNext, _next),
      _ => (l10n.nextCard, _next),
    };
    final hint = switch (_stack) {
      CardStack(current: null) => '',
      CardStack(isRevealed: true) => _hasTeams ? l10n.whoGetsCard : '',
      _ when !_hasTeams => l10n.scanStack,
      CardStack(isTieBreak: true) => l10n.tieBreak(_stack.turn + 1),
      CardStack(isLastRound: true) => l10n.lastRound(_stack.turn + 1),
      _ => l10n.teamTurn(_stack.turn + 1),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Semantics(
              liveRegion: true,
              child: Text(
                hint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (_hasTeams) ...[
            _buildTeams(),
            const SizedBox(height: 10),
            _buildTimeline(),
          ],
          const SizedBox(height: 14),
          ElevatedButton(onPressed: action, child: Text(label)),
        ],
      ),
    );
  }

  Widget _buildTeams() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (var team = 0; team < widget.teams; team++)
                Expanded(
                  child: _TeamChip(
                    name: context.l10n.team(team + 1),
                    cards: _stack.timelineOf(team).length,
                    isTurn: team == _stack.turn,
                    isPlaying: _stack.isPlaying(team),
                    isSelected:
                        team ==
                        (_stack.isRevealed
                            ? _stack.receiver
                            : _viewed ?? _stack.turn),
                    onTap: () => _tapTeam(team),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Zeitleiste des Teams am Zug, des angetippten oder dessen, das die Karte
  /// bekommt.
  Widget _buildTimeline() {
    final receiver = _stack.receiver;
    final team = receiver ?? _viewed ?? _stack.turn;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0x4D160A22),
        border: Border.symmetric(horizontal: BorderSide(color: Colors.white12)),
      ),
      child: ScrollConfiguration(
        // Die Leiste lässt sich auch mit der Maus schieben
        behavior: ScrollConfiguration.of(context).copyWith(
          scrollbars: false,
          dragDevices: PointerDeviceKind.values.toSet(),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            key: ValueKey(team),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: max(0, constraints.maxWidth - 32),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final song in _stack.timelineOf(team))
                    _buildSmallCard(
                      song,
                      isNew: receiver != null && song == _stack.current,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmallCard(SoloSong song, {bool isNew = false}) => Padding(
    key: isNew ? _newCard : null,
    padding: const EdgeInsets.symmetric(horizontal: 5),
    child: Transform.rotate(
      angle: cardTilt(song.url),
      child: SizedBox.square(
        dimension: _smallCardSize,
        child: FittedBox(
          child: SoloCardFront(
            song: song,
            glow: isNew ? const Color(0xCC7CF0C0) : null,
          ),
        ),
      ),
    ),
  );

  Widget _buildResult(int team) {
    return Appear(
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Column(
                  children: [
                    Text(
                      context.l10n.teamWins(team + 1),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 28),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        runSpacing: 10,
                        children: [
                          for (final song in _stack.timelineOf(team))
                            _buildSmallCard(song),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: _restart,
            child: Text(context.l10n.playAgain),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              haptic(HapticFeedback.lightImpact);
              Navigator.pop(context);
            },
            child: Text(context.l10n.done),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

/// Name und Kartenzahl eines Teams. Ein heller Rand markiert, wer am Zug ist;
/// wer im Stechen nicht mehr mitspielt, ist blass.
class _TeamChip extends StatelessWidget {
  const _TeamChip({
    required this.name,
    required this.cards,
    required this.isTurn,
    required this.isPlaying,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final int cards;
  final bool isTurn;
  final bool isPlaying;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? const Color(0xFF2E1A47)
        : isPlaying
        ? Colors.white
        : Colors.white60;
    // Im Stechen sammelt man über das Ziel hinaus
    final count = cards < TeamRounds.goal
        ? '$cards/${TeamRounds.goal}'
        : '$cards';
    return Semantics(
      button: true,
      selected: isSelected,
      label: name,
      value: count,
      excludeSemantics: true,
      onTap: onTap,
      child: ClickArea(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 56,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.white12,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isTurn || isSelected ? Colors.white : Colors.white24,
              width: 2,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  count,
                  style: TextStyle(color: color, fontSize: 14, height: 1.2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
