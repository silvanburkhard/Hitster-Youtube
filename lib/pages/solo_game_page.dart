import 'package:hitster_youtube/pages/game_table.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Partie für eine Person mit Leben und Punkten.
class SoloGamePage extends StatefulWidget {
  const SoloGamePage({super.key, required this.songs, required this.pack});

  final List<SoloSong> songs;
  final SoloPack pack;

  @override
  State<SoloGamePage> createState() => _SoloGamePageState();
}

class _SoloGamePageState extends GameTableState<SoloGamePage> {
  @override
  late SoloGame game = SoloGame(widget.songs);

  int _points = 0;
  bool _isNewBest = false;

  @override
  void startGame() {
    _isNewBest = false;
    game = SoloGame(widget.songs);
  }

  @override
  bool judge(int gap) {
    _points = game.guess(gap);
    if (game.isOver && game.score > settings.soloBest(widget.pack)) {
      _isNewBest = true;
      settings.setSoloBest(widget.pack, game.score);
    }
    return _points > 0;
  }

  @override
  void onRevealed() {
    if (game.isWon) celebrate();
  }

  @override
  void onFinished() {
    if (_isNewBest) haptic(HapticFeedback.successNotification);
  }

  @override
  String get skipText => context.l10n.tapToSkip;

  @override
  String get skipLabel => context.l10n.skipSong;

  @override
  String get verdict =>
      isRight ? context.l10n.correct(_points) : context.l10n.wrong;

  @override
  List<SoloSong> get resultTimeline => game.timeline;

  /// Nur für die ersten Züge.
  @override
  Widget buildHint() => TableHint(
    settings.knowsSolo
        ? ''
        : openGap == null
        ? context.l10n.dragHint
        : context.l10n.placedHint,
  );

  @override
  Widget buildStatus() {
    return Row(
      children: [
        Semantics(
          label: context.l10n.livesLeft(game.lives, SoloGame.maxLives),
          child: Row(
            children: [
              for (var i = 0; i < SoloGame.maxLives; i++)
                _LifeChip(isLost: i >= game.lives),
            ],
          ),
        ),
        Expanded(
          child: TweenAnimationBuilder(
            tween: IntTween(begin: 0, end: game.score),
            duration: Duration(milliseconds: calm ? 0 : 700),
            builder: (context, score, _) => Text(
              '$score',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        Text(
          '${game.correct}/${SoloGame.goal}',
          semanticsLabel: context.l10n.correctOf(game.correct, SoloGame.goal),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  @override
  List<Widget> buildSummary() => [
    Text(
      game.isWon ? context.l10n.won : context.l10n.gameOver,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 34,
        fontWeight: FontWeight.w900,
      ),
    ),
    TweenAnimationBuilder(
      tween: IntTween(begin: 0, end: game.score),
      duration: Duration(milliseconds: calm ? 0 : 900),
      curve: Curves.easeOutCubic,
      builder: (context, score, _) => Text(
        '$score',
        semanticsLabel: '${game.score}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 72,
          height: 1.15,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
    Text(
      context.l10n.pointsWith(game.correct, SoloGame.goal),
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontSize: 17),
    ),
    const SizedBox(height: 6),
    Text(
      _isNewBest
          ? context.l10n.newRecord(widget.pack.fullName(context.l10n))
          : context.l10n.record(settings.soloBest(widget.pack)),
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Color(0xFFFFC53D),
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
    ),
    const SizedBox(height: 28),
    Text(
      context.l10n.yourTimeline,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    ),
  ];
}

/// Spielchip für ein Leben; verloren schrumpft er zu einem leeren Ring.
class _LifeChip extends StatelessWidget {
  const _LifeChip({required this.isLost});

  final bool isLost;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white30, width: 1.5),
      ),
      child: AnimatedScale(
        scale: isLost ? 0 : 1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInBack,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accentColor,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 3,
                offset: Offset(1, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
