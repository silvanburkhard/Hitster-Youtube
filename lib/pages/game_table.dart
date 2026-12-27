import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/pages/appear.dart';
import 'package:hitster_youtube/pages/playback_icon.dart';
import 'package:hitster_youtube/pages/quit_dialog.dart';
import 'package:hitster_youtube/pages/remaining_time_bar.dart';
import 'package:hitster_youtube/pages/solo_card.dart';
import 'package:hitster_youtube/pages/solo_table.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/connection_status.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/services/song_playback.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:youtube_player/youtube_player.dart';

const _pitch = 134.0;
const _edge = 40.0;
const timelineHeight = 156.0;
const _pileScale = 0.62;
const _homeScale = 1.5;

/// [challenging] gibt es nur im Team: Die anderen dürfen zweifeln.
enum TablePhase {
  choosing,
  challenging,
  revealing,
  revealed,
  leaving,
  skipping,
  finished,
}

/// Wohin die aktuelle Karte gehört: in ihre Lücke oder auf ihren Platz
/// darunter, gross in die Mitte, auf die Ablage oder dorthin, wo sie nach dem
/// Aufdecken verschwindet.
enum _Spot { table, stage, discard, exit }

/// Partie auf einem Tisch von oben, allein oder im Team. Die verdeckte Karte
/// liegt als eigene Ebene über der Zeitleiste, damit sie sich frei bewegen
/// kann. Was die Spielarten unterscheidet, legen die Unterklassen fest.
abstract class GameTableState<T extends StatefulWidget> extends State<T>
    with TickerProviderStateMixin<T> {
  // --- Spielart -----------------------------------------------------------

  TimelineGame get game;

  void startGame();

  /// Wertet die Karte in Lücke [gap]; true = sie bleibt dort liegen.
  bool judge(int gap);

  void onRevealed() {}

  void onFinished() {}

  /// Spielstand in der Kopfzeile, links vom Schliessen-Knopf.
  Widget buildStatus();

  /// Hinweis über der neuen Karte.
  Widget buildHint();

  /// Platz zwischen Zeitleiste und neuer Karte für den Hinweis.
  double get hintHeight => 56;

  /// Platz unter der neuen Karte.
  double get footerHeight => showsTime ? 144 : 104;

  /// Beschriftung des Stapels, auf den man zum Überspringen tippt.
  String get skipText;
  String get skipLabel;

  /// Knopf, sobald die Karte in einer Lücke liegt.
  (String, VoidCallback) get placedAction => (context.l10n.reveal, reveal);

  String get verdict;

  Color get verdictColor =>
      isRight ? const Color(0xFF7CF0C0) : const Color(0xFFFFB3C7);

  Color get timelineBorder => Colors.white12;

  Widget wrapTimeline(Widget timeline) => timeline;

  /// Was am Rand der Lücke [gap] liegt.
  Widget? buildGapMark(int gap) =>
      phase == TablePhase.choosing && !isDragging && gap != openGap
      ? GapButton(
          label: context.l10n.placeCard(describeGap(gap)),
          onTap: () => _place(gap),
        )
      : null;

  /// Weitere Ebenen über dem Tisch.
  List<Widget> buildExtras() => const [];

  /// Wohin eine falsch eingeordnete Karte verschwindet.
  Offset findExit() => discardPosition;

  List<Widget> buildSummary();

  List<SoloSong> get resultTimeline;

  // --- Zustand ------------------------------------------------------------

  final settings = AppSettings.instance;
  late final playback = SongPlayback(
    autoPlay: settings.autoPlay,
    playSeconds: settings.playSeconds,
    isAlwaysCovered: true,
  );

  final _tableKey = GlobalKey();
  final _scroll = ScrollController();
  late final _move = _controller(420);
  late final _lift = _controller(160);
  late final _flip = _controller(520, behavior: AnimationBehavior.preserve);
  late final _shake = _controller(420);
  late final _reels = _controller(soloRecordTurn.inMilliseconds);
  late final _confetti = _controller(3200);
  late final Ticker _edgeScroll = createTicker(_onEdgeScroll);

  var phase = TablePhase.choosing;
  var _spot = _Spot.table;

  /// Bringt eine falsche Karte nach kurzem Zeigen an ihre richtige Stelle.
  Timer? _correction;

  /// Lücke, in der die Karte liegt oder über der sie schwebt.
  int? openGap;
  bool isDragging = false;
  Offset _grab = Offset.zero;
  Offset _dragPosition = Offset.zero;
  double _sway = 0;
  Offset _from = Offset.zero;
  double _fromScale = _pileScale;
  Offset _exit = Offset.zero;
  int _played = 0;

  /// Die aufgedeckte Karte lag richtig.
  bool isRight = false;
  int _brokenInARow = 0;

  /// Grösse des Tisches vor der Vergrösserung mit [_zoomFor].
  Size tableSize = Size.zero;
  EdgeInsets safeArea = EdgeInsets.zero;

  AnimationController _controller(
    int milliseconds, {
    AnimationBehavior behavior = AnimationBehavior.normal,
  }) => AnimationController(
    vsync: this,
    duration: Duration(milliseconds: milliseconds),
    animationBehavior: behavior,
  );

  /// «Bewegung reduzieren» ist am Gerät eingeschaltet.
  bool get calm => isCalm(context);

  bool get isPlaced =>
      openGap != null && !isDragging && phase == TablePhase.choosing;

  @override
  void initState() {
    super.initState();
    playback.addListener(_onPlayback);
    isOffline.addListener(_retryWhenOnline);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _deal();
    });
  }

  @override
  void dispose() {
    _correction?.cancel();
    isOffline.removeListener(_retryWhenOnline);
    playback.dispose();
    _edgeScroll.dispose();
    for (final controller in [_move, _lift, _flip, _shake, _reels, _confetti]) {
      controller.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  // --- Song ---------------------------------------------------------------

  void _onPlayback() {
    if (!mounted) return;
    if (playback.isPlaying) {
      _brokenInARow = 0;
      if (!_reels.isAnimating && !calm) _reels.repeat();
    } else {
      _reels.stop();
    }
    setState(() {});
    if (playback.isVideoBroken && phase == TablePhase.choosing) {
      // Nicht mitten in der Meldung des Players den Player austauschen
      WidgetsBinding.instance.addPostFrameCallback((_) => _replaceBroken());
      WidgetsBinding.instance.ensureVisualUpdate();
    }
  }

  void _replaceBroken() {
    if (!mounted || !playback.isVideoBroken || phase != TablePhase.choosing) {
      return;
    }
    // Scheitern viele Songs hintereinander, liegt es nicht am Video
    if (_brokenInARow >= 4 || !game.replaceBroken()) return;
    _brokenInARow++;
    _deal();
  }

  void _retryWhenOnline() {
    if (!isOffline.value && playback.error != null) _retry();
  }

  void _retry() {
    _brokenInARow = 0;
    playback.open(game.current.url);
  }

  // --- Ablauf -------------------------------------------------------------

  /// Schiebt die aktuelle Karte vom Stapel und startet ihren Song.
  void _deal() {
    _endDrag();
    _flip.value = 0;
    _shake.value = 0;
    _lift.value = 0;
    setState(() {
      phase = TablePhase.choosing;
      _spot = _Spot.table;
      openGap = null;
      _from = _pilePosition;
      _fromScale = _pileScale;
    });
    _startMove();
    playback.open(game.current.url);
  }

  TickerFuture _startMove() {
    _move.duration = Duration(milliseconds: calm ? 1 : 420);
    return _move.forward(from: 0);
  }

  /// Lässt die Karte von dort, wo sie gerade ist, an ihren neuen Ort gleiten.
  TickerFuture _glideTo(_Spot spot, {int? gap}) {
    _from = _position;
    _fromScale = _scale;
    if (spot == _Spot.exit) _exit = findExit();
    setState(() {
      _spot = spot;
      openGap = gap;
    });
    if (spot == _Spot.table) _showGap();
    return _startMove();
  }

  /// Holt die Karte aus der Zeitleiste zurück, falls sie schon dort liegt.
  void takeBack() {
    if (isPlaced) _glideTo(_Spot.table);
  }

  void _place(int gap) {
    if (phase != TablePhase.choosing || isDragging) return;
    _from = _position;
    _fromScale = _scale;
    setState(() => openGap = gap);
    _startMove();
    haptic(HapticFeedback.lightImpact);
    _showGap();
  }

  /// Rollt die Zeitleiste, bis die gewählte Lücke ganz sichtbar ist.
  void _showGap() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gap = openGap;
      if (!mounted || gap == null || !_scroll.hasClients) return;
      final left = _pad + gap * _pitch;
      final position = _scroll.position;
      final target = position.pixels.clamp(
        left + _pitch + 24 - tableSize.width,
        left - 24,
      );
      final offset = target.clamp(0.0, position.maxScrollExtent);
      if (calm) {
        _scroll.jumpTo(offset);
      } else {
        _scroll.animateTo(
          offset,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> reveal() async {
    final gap = openGap;
    if (gap == null || !isPlaced && phase != TablePhase.challenging) return;
    haptic(HapticFeedback.mediumImpact);
    setState(() => phase = TablePhase.revealing);
    // Nach der Auflösung darf der Song ganz laufen
    playback.pauseAt = null;
    _flip.duration = Duration(milliseconds: calm ? 200 : 520);
    _glideTo(_Spot.stage, gap: gap);
    await _flip.forward(from: 0);
    if (!mounted) return;

    setState(() {
      isRight = judge(gap);
      phase = TablePhase.revealed;
    });
    onRevealed();
    if (isRight) {
      haptic(HapticFeedback.successNotification);
    } else {
      haptic(HapticFeedback.errorNotification);
      if (!calm) _shake.forward(from: 0);
      _correction = Timer(
        const Duration(milliseconds: 1400),
        () => _glideTo(_Spot.table, gap: game.correctGap),
      );
    }
  }

  /// Konfetti für den Sieg.
  Future<void> celebrate() async {
    if (!calm) _confetti.forward(from: 0);
    for (var i = 0; i < 3; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 130));
      if (!mounted) return;
      haptic(HapticFeedback.mediumImpact);
    }
  }

  Future<void> _continue() async {
    if (phase != TablePhase.revealed) return;
    _correction?.cancel();
    haptic(HapticFeedback.lightImpact);
    setState(() => phase = TablePhase.leaving);
    if (isRight) {
      await _glideTo(_Spot.table, gap: openGap);
    } else {
      if (_spot == _Spot.stage) {
        // Auch wer sofort weiterspielt, sieht kurz die richtige Stelle
        await _glideTo(_Spot.table, gap: game.correctGap);
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!mounted) return;
      }
      await _glideTo(_Spot.exit);
    }
    if (!mounted) return;

    final isOver = game.isOver;
    final timeline = game.timeline;
    game.next();
    if (++_played >= 2) settings.knowsSolo = true;
    if (isOver) {
      setState(() {
        phase = TablePhase.finished;
        openGap = null;
      });
      onFinished();
    } else {
      // Das nächste Team hat seine eigene Zeitleiste
      if (!identical(timeline, game.timeline)) _scroll.jumpTo(0);
      _deal();
    }
  }

  /// Deckt den Song auf dem Weg zur Ablage auf und zieht den nächsten.
  Future<void> _skip() async {
    if (phase != TablePhase.choosing || isDragging || !game.canSkip) return;
    setState(() => phase = TablePhase.skipping);
    haptic(HapticFeedback.lightImpact);
    _flip.duration = Duration(milliseconds: calm ? 200 : 520);
    _glideTo(_Spot.discard);
    await _flip.forward(from: 0);
    if (!mounted) return;
    game.skip();
    _deal();
  }

  void _restart() {
    haptic(HapticFeedback.mediumImpact);
    _confetti.value = 0;
    startGame();
    _deal();
  }

  Future<void> _close() async {
    if (phase == TablePhase.finished) {
      Navigator.pop(context);
      return;
    }
    haptic(HapticFeedback.lightImpact);
    final quit = await showQuitDialog(context);
    if (quit && mounted) Navigator.pop(context);
  }

  // --- Ziehen -------------------------------------------------------------

  Offset toTable(Offset global) =>
      (_tableKey.currentContext!.findRenderObject()! as RenderBox)
          .globalToLocal(global);

  void _onDragStart(LongPressStartDetails details) {
    if (phase != TablePhase.choosing) return;
    final position = _position;
    _grab = toTable(details.globalPosition) - position;
    _fromScale = _scale;
    _move.stop();
    setState(() {
      _dragPosition = position;
      isDragging = true;
    });
    _lift.forward();
    _edgeScroll.start();
    haptic(HapticFeedback.mediumImpact);
  }

  void _onDragUpdate(LongPressMoveUpdateDetails details) {
    if (!isDragging) return;
    final position = toTable(details.globalPosition) - _grab;
    setState(() {
      // Die Karte neigt sich leicht in die Richtung, in die sie gezogen wird
      if (!calm) {
        _sway = (_sway * 0.8 + (position.dx - _dragPosition.dx) * 0.012).clamp(
          -0.16,
          0.16,
        );
      }
      _dragPosition = position;
    });
    _updateHoveredGap();
  }

  void _onDragEnd() {
    if (!isDragging) return;
    _from = _dragPosition;
    _fromScale = 1;
    setState(_endDrag);
    _startMove();
    if (openGap != null) {
      haptic(HapticFeedback.lightImpact);
      _showGap();
    }
  }

  void _endDrag() {
    isDragging = false;
    _sway = 0;
    _edgeScroll.stop();
    _lift.reverse();
  }

  void _updateHoveredGap() {
    final top = timelineTop;
    final isOverTimeline =
        _dragPosition.dy > top - 50 &&
        _dragPosition.dy < top + timelineHeight + 50;
    final gap = isOverTimeline ? _gapAt(_dragPosition.dx) : null;
    if (gap == openGap) return;
    setState(() => openGap = gap);
    if (gap != null) haptic(HapticFeedback.selectionClick);
  }

  int _gapAt(double x) {
    final slot = (x + _scrollOffset - _pad) / _pitch;
    // Eine offene Lücke bleibt, bis die Karte über der Nachbarkarte liegt
    if (openGap case final gap? when slot > gap - 0.5 && slot < gap + 1.5) {
      return gap;
    }
    return (openGap == null ? slot.round() : slot.floor()).clamp(
      0,
      game.timeline.length,
    );
  }

  /// Scrollt die Leiste weiter, solange die Karte am Rand gehalten wird.
  void _onEdgeScroll(Duration _) {
    if (openGap == null || !_scroll.hasClients) return;
    final x = _dragPosition.dx;
    final speed = x < 70
        ? (x - 70) / 9
        : max(0.0, x - (tableSize.width - 70)) / 9;
    if (speed == 0) return;
    final position = _scroll.position;
    final offset = (position.pixels + speed.clamp(-9, 9)).clamp(
      0.0,
      position.maxScrollExtent,
    );
    if (offset == position.pixels) return;
    _scroll.jumpTo(offset);
    _updateHoveredGap();
  }

  // --- Geometrie ----------------------------------------------------------

  /// Vergrössert den Tisch in grossen Fenstern und verkleinert ihn in
  /// niedrigen, statt Karten winzig oder übereinander zu zeigen.
  static double _zoomFor(Size window) {
    final fit = min(window.width / 900, window.height / 720);
    return fit > 1 ? min(fit, 1.8) : min(1, window.height / 520);
  }

  int get _slots => game.timeline.length + (openGap == null ? 0 : 1);
  double get _pad => max(_edge, (tableSize.width - _slots * _pitch) / 2);
  double get _scrollOffset => _scroll.hasClients ? _scroll.offset : 0;

  /// Auf hohen Displays rückt alles etwas näher zur Mitte.
  double get _spare =>
      max(0.0, tableSize.height - safeArea.vertical - 560).clamp(0.0, 240.0);
  double get timelineTop => safeArea.top + 72 + _spare * 0.2;

  /// Platz zwischen Zeitleiste und Knopf, in dem die neue Karte liegt.
  double get _homeTop => timelineTop + timelineHeight + hintHeight;
  double get _homeBottom =>
      tableSize.height - safeArea.bottom - footerHeight - _spare * 0.1;
  bool get showsTime =>
      settings.showRemainingTime && playback.limit > Duration.zero;
  double get _homeFit => min(
    _homeScale,
    max(0.7, (_homeBottom - _homeTop) / (soloCardSize.height + 12)),
  );
  Offset get _homePosition =>
      Offset(tableSize.width / 2, (_homeTop + _homeBottom) / 2);

  /// Am Rand, in breiten Fenstern aber nahe bei der neuen Karte.
  double get _pileDistance => min(tableSize.width / 2 - 52, 260);
  Offset get _pilePosition => _homePosition - Offset(_pileDistance, 0);
  Offset get discardPosition => _homePosition + Offset(_pileDistance, 0);

  /// Grösse, in der die aufgedeckte Karte gezeigt wird.
  double get _stageScale =>
      ((_homeBottom - _homeTop) / (soloCardSize.height + 12)).clamp(1.0, 1.9);

  Offset get _target => switch ((_spot, openGap)) {
    (_Spot.discard, _) => discardPosition,
    (_Spot.exit, _) => _exit,
    (_Spot.stage, _) || (_, null) => _homePosition,
    (_, final gap?) => Offset(
      _pad + (gap + 0.5) * _pitch - _scrollOffset,
      timelineTop + timelineHeight / 2,
    ),
  };

  double get _progress => Curves.easeOutBack.transform(_move.value);
  Offset get _position =>
      isDragging ? _dragPosition : Offset.lerp(_from, _target, _progress)!;
  double get _scale {
    if (isDragging) return _fromScale + (1 - _fromScale) * _lift.value;
    final target = switch (_spot) {
      _Spot.stage => _stageScale,
      _Spot.discard || _Spot.exit => _pileScale,
      _Spot.table => openGap == null ? _homeFit : 1.0,
    };
    return _fromScale + (target - _fromScale) * _progress;
  }

  // --- Oberfläche ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final controller = playback.controller;
    return PopScope(
      canPop: phase == TablePhase.finished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            final zoom = _zoomFor(constraints.biggest);
            tableSize = constraints.biggest / zoom;
            safeArea = MediaQuery.paddingOf(context) / zoom;
            return Stack(
              fit: StackFit.expand,
              children: [
                // Läuft verdeckt unter dem Tisch
                if (controller != null)
                  ExcludeSemantics(
                    child: Center(
                      child: YoutubePlayer(
                        key: ObjectKey(controller),
                        controller: controller,
                      ),
                    ),
                  ),
                const SoloTable(),
                FittedBox(
                  fit: BoxFit.fill,
                  child: SizedBox.fromSize(
                    size: tableSize,
                    child: Stack(
                      key: _tableKey,
                      fit: StackFit.expand,
                      children: [
                        if (phase == TablePhase.finished)
                          _buildResult()
                        else ...[
                          _buildHeader(),
                          // Ablage, auf der die Zeitleiste liegt
                          Positioned(
                            top: timelineTop,
                            left: 0,
                            right: 0,
                            height: timelineHeight,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: const Color(0x4D160A22),
                                border: Border.symmetric(
                                  horizontal: BorderSide(color: timelineBorder),
                                ),
                              ),
                              child: _buildTimeline(),
                            ),
                          ),
                          if (phase != TablePhase.challenging) ...[
                            _buildSidePile(_pilePosition, _buildPile()),
                            _buildSidePile(discardPosition, _buildDiscard()),
                          ],
                          if (phase == TablePhase.choosing) ..._buildHome(),
                          if (phase == TablePhase.revealed ||
                              phase == TablePhase.leaving)
                            ..._buildVerdict(),
                          ...buildExtras(),
                          _buildButton(),
                          _buildActiveCard(),
                        ],
                      ],
                    ),
                  ),
                ),
                IgnorePointer(
                  child: CustomPaint(painter: ConfettiPainter(_confetti)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Positioned(
      top: safeArea.top + 8,
      left: 16,
      right: 8,
      height: 56,
      child: Row(
        children: [
          Expanded(child: buildStatus()),
          IconButton(
            tooltip: context.l10n.quitGame,
            onPressed: _close,
            icon: const Icon(Icons.close, color: Colors.white, size: 30),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    final cards = game.timeline;
    final gap = openGap;
    final duration = Duration(milliseconds: calm ? 0 : 320);
    const top = (timelineHeight - 112) / 2;
    double slot(int index) =>
        _pad + (index + (gap != null && index >= gap ? 1 : 0)) * _pitch;

    return ScrollConfiguration(
      // Die Leiste lässt sich auch mit der Maus schieben
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: wrapTimeline(
          SizedBox(
            width: max(tableSize.width, 2 * _pad + _slots * _pitch),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (final (index, song) in cards.indexed)
                  AnimatedPositioned(
                    key: ValueKey(song.url),
                    duration: duration,
                    curve: Curves.easeOutBack,
                    left: slot(index) + (_pitch - soloCardSize.width) / 2,
                    top: top,
                    child: Transform.rotate(
                      angle: cardTilt(song.url),
                      child: SoloCardFront(song: song),
                    ),
                  ),
                for (var index = 0; index <= cards.length; index++)
                  if (buildGapMark(index) case final mark?)
                    AnimatedPositioned(
                      key: ValueKey(index),
                      // Knöpfe springen mit der Lücke, Chips gleiten mit
                      duration: phase == TablePhase.choosing
                          ? Duration.zero
                          : duration,
                      curve: Curves.easeOutBack,
                      left:
                          (index == cards.length
                              ? _pad + _slots * _pitch
                              : slot(index)) -
                          24,
                      top: 0,
                      width: 48,
                      height: timelineHeight,
                      child: mark,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Hinweis, Restzeit und Play-Knopf rund um die neue Karte.
  List<Widget> _buildHome() {
    final error = playback.error;
    final controller = playback.controller;
    return [
      Positioned(
        top: timelineTop + timelineHeight + 14,
        left: 20,
        right: 20,
        child: error == null ? buildHint() : TableHint(error),
      ),
      if (controller != null && showsTime)
        Positioned(
          left: 0,
          right: 0,
          top: _homeBottom + 4,
          child: Center(
            child: StreamBuilder(
              stream: controller.videoStateStream,
              builder: (context, snapshot) => RemainingTimeBar(
                remaining:
                    (playback.pauseAt ?? playback.limit) -
                    (snapshot.data?.position ?? Duration.zero),
                total: playback.limit,
                isPlaying: playback.isPlaying,
              ),
            ),
          ),
        ),
      // Unten in der Mitte; liegt die Karte oben, rückt der Knopf an ihren
      // Platz und unten erscheint «Aufdecken»
      if (error == null)
        AnimatedPositioned(
          duration: Duration(milliseconds: calm ? 0 : 320),
          curve: Curves.easeOutCubic,
          left: 0,
          right: 0,
          top: isPlaced
              ? _homePosition.dy - 36
              : tableSize.height - safeArea.bottom - 20 - 72,
          child: Center(child: _buildPlayButton()),
        ),
    ];
  }

  Widget _buildSidePile(Offset position, Widget child) => Positioned(
    left: position.dx - 52,
    top: position.dy - 52,
    width: 104,
    child: child,
  );

  Widget _buildSmallCard(double angle, Widget card) => Transform.rotate(
    angle: angle,
    child: Transform.scale(
      scale: _pileScale,
      child: OverflowBox(maxWidth: 112, maxHeight: 112, child: card),
    ),
  );

  /// Falsche und übersprungene Karten, offen übereinander.
  Widget _buildDiscard() {
    final cards = game.discarded;
    return Semantics(
      label: context.l10n.discardCount(cards.length),
      excludeSemantics: true,
      child: Column(
        key: const Key('discard'),
        children: [
          SizedBox(
            height: 104,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: soloCardSize.width * _pileScale,
                  height: soloCardSize.height * _pileScale,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: Colors.white24, width: 1.5),
                  ),
                ),
                for (final song in cards.skip(max(0, cards.length - 3)))
                  _buildSmallCard(
                    cardTilt(song.url),
                    SoloCardFront(song: song),
                  ),
              ],
            ),
          ),
          Text(
            context.l10n.discardPile,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }

  /// Der Stapel ist zugleich der Knopf zum Überspringen.
  Widget _buildPile() {
    final canSkip = game.canSkip && phase == TablePhase.choosing;
    return Semantics(
      button: canSkip,
      label: canSkip ? skipLabel : context.l10n.cardPile,
      excludeSemantics: true,
      onTap: canSkip ? _skip : null,
      child: ClickArea(
        key: const Key('pile'),
        onTap: canSkip ? _skip : null,
        child: Column(
          children: [
            SizedBox(
              height: 104,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  for (final angle in const [-0.12, 0.08, -0.02])
                    _buildSmallCard(angle, const SoloCardBack()),
                ],
              ),
            ),
            AnimatedOpacity(
              opacity: canSkip ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Text(
                skipText,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayButton() {
    return IconButton(
      tooltip: playback.isPlaying ? context.l10n.pause : context.l10n.play,
      onPressed: playback.toggle,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(72),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
      ),
      icon: PlaybackIcon(playback: playback, size: 44),
    );
  }

  /// Urteil über der grossen Karte. Liegt eine falsche Karte an ihrer
  /// richtigen Stelle, steht in der frei gewordenen Mitte die Erklärung.
  List<Widget> _buildVerdict() {
    return [
      Positioned(
        top: timelineTop + timelineHeight + 12,
        left: 24,
        right: 24,
        child: Semantics(
          liveRegion: true,
          child: Appear(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                verdict,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.2),
                style: TextStyle(
                  color: verdictColor,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
      if (!isRight && _spot == _Spot.table)
        Positioned(
          top: _homeTop,
          bottom: tableSize.height - _homeBottom,
          left: _pilePosition.dx + 52,
          right: _pilePosition.dx + 52,
          child: Center(
            child: Appear(
              child: Text(
                context.l10n.belongs(describeGap(game.correctGap)),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
    ];
  }

  String describeGap(int gap) {
    final cards = game.timeline;
    if (gap == 0) return context.l10n.gapBefore(cards.first.year);
    if (gap == cards.length) return context.l10n.gapAfter(cards.last.year);
    return context.l10n.gapBetween(cards[gap - 1].year, cards[gap].year);
  }

  Widget _buildButton() {
    final (label, action) = switch (phase) {
      TablePhase.revealed => (
        game.isOver ? context.l10n.toResult : context.l10n.next,
        _continue,
      ),
      TablePhase.challenging => (context.l10n.reveal, reveal),
      _ when isPlaced && playback.error == null => placedAction,
      TablePhase.choosing when playback.error != null => (
        context.l10n.tryAgain,
        () {
          haptic(HapticFeedback.lightImpact);
          _retry();
        },
      ),
      _ => (null, null),
    };
    return Positioned(
      left: 0,
      right: 0,
      bottom: safeArea.bottom + 20,
      child: Center(
        child: AnimatedSwitcher(
          duration: Duration(milliseconds: calm ? 100 : 220),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: calm
                ? child
                : ScaleTransition(
                    scale: Tween(begin: 0.85, end: 1.0).animate(animation),
                    child: child,
                  ),
          ),
          child: label == null
              ? const SizedBox(height: 64)
              : ElevatedButton(
                  key: ValueKey(label),
                  onPressed: action,
                  child: Text(label),
                ),
        ),
      ),
    );
  }

  Widget _buildActiveCard() {
    final song = game.current;
    final tilt = cardTilt(song.url);
    return AnimatedBuilder(
      animation: Listenable.merge([
        _move,
        _lift,
        _flip,
        _shake,
        _reels,
        _scroll,
        playback.progress,
      ]),
      builder: (context, _) {
        final position = _position;
        final flip = Curves.easeInOutCubic.transform(_flip.value);
        final shake = sin(_shake.value * pi * 6) * (1 - _shake.value) * 9;
        return Positioned(
          left: position.dx - soloCardSize.width / 2 + shake,
          top: position.dy - soloCardSize.height / 2,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateZ(tilt * (1 - _lift.value) + _sway)
              ..scaleByDouble(
                _scale * (1 + 0.14 * _lift.value),
                _scale * (1 + 0.14 * _lift.value),
                1,
                1,
              )
              ..rotateY(calm ? 0 : flip * pi),
            child: _buildFaces(song, flip),
          ),
        );
      },
    );
  }

  Widget _buildFaces(SoloSong song, double flip) {
    final isJudged =
        phase == TablePhase.revealed || phase == TablePhase.leaving;
    final front = SoloCardFront(
      song: song,
      lift: _lift.value,
      glow: !isJudged || _spot == _Spot.discard || _spot == _Spot.exit
          ? null
          : isRight
          ? const Color(0xCC7CF0C0)
          : const Color(0xB3FF7FA0),
    );
    if (calm && flip > 0) {
      return Stack(
        children: [
          if (flip < 1) _buildBack(),
          Opacity(opacity: flip, child: front),
        ],
      );
    }
    if (flip <= 0.5) return _buildBack();
    // Ohne Gegendrehung wäre die Vorderseite spiegelverkehrt
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.rotationY(pi),
      child: front,
    );
  }

  Widget _buildBack() {
    return Semantics(
      button: true,
      label: playback.isPlaying
          ? context.l10n.hiddenCardPause
          : context.l10n.hiddenCardPlay,
      child: RawGestureDetector(
        key: const Key('active-card'),
        behavior: HitTestBehavior.opaque,
        gestures: {
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                TapGestureRecognizer.new,
                (recognizer) => recognizer.onTap = playback.toggle,
              ),
          LongPressGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                () => LongPressGestureRecognizer(
                  duration: const Duration(milliseconds: 250),
                ),
                (recognizer) => recognizer
                  ..onLongPressStart = _onDragStart
                  ..onLongPressMoveUpdate = _onDragUpdate
                  ..onLongPressEnd = ((_) => _onDragEnd())
                  ..onLongPressCancel = _onDragEnd,
              ),
        },
        child: MouseRegion(
          cursor: isDragging
              ? SystemMouseCursors.grabbing
              : SystemMouseCursors.grab,
          child: SoloCardBack(
            lift: _lift.value,
            turn: _reels.value,
            progress: playback.progress.value,
          ),
        ),
      ),
    );
  }

  Widget _buildResult() {
    return SafeArea(
      child: Appear(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: Column(
                    children: [
                      ...buildSummary(),
                      const SizedBox(height: 14),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 10,
                          children: [
                            for (final (index, song) in resultTimeline.indexed)
                              _buildResultCard(index, song),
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
      ),
    );
  }

  /// Karten erscheinen eine nach der anderen, von alt nach neu.
  Widget _buildResultCard(int index, SoloSong song) {
    final milliseconds = calm ? 1 : 300 + index * 80;
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: milliseconds),
      curve: Interval(
        calm ? 0 : index * 80 / milliseconds,
        1,
        curve: Curves.easeOutBack,
      ),
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Transform.rotate(
        angle: cardTilt(song.url),
        child: SizedBox.square(
          dimension: 78,
          child: FittedBox(child: SoloCardFront(song: song)),
        ),
      ),
    );
  }
}

/// Zeile unter der Zeitleiste.
class TableHint extends StatelessWidget {
  const TableHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    maxLines: 3,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(color: Colors.white, fontSize: 15),
  );
}

/// Plus in einer Lücke der Zeitleiste.
class GapButton extends StatelessWidget {
  const GapButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = const Color(0xFF2B1B3D),
    this.iconColor = Colors.white,
    this.size = 24,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: ClickArea(
      onTap: onTap,
      child: Center(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(Icons.add, color: iconColor, size: size * 0.75),
        ),
      ),
    ),
  );
}
