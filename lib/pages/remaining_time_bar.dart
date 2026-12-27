import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Balken, der bis zur automatischen Pause abläuft. Der Player meldet die
/// Position nur ab und zu; dazwischen läuft der Balken von selbst weiter.
class RemainingTimeBar extends StatefulWidget {
  const RemainingTimeBar({
    super.key,
    required this.remaining,
    required this.total,
    required this.isPlaying,
  });

  final Duration remaining;
  final Duration total;
  final bool isPlaying;

  @override
  State<RemainingTimeBar> createState() => _RemainingTimeBarState();
}

class _RemainingTimeBarState extends State<RemainingTimeBar>
    with SingleTickerProviderStateMixin {
  /// Ab dieser Abweichung gleitet der Balken an die gemeldete Stelle, etwa
  /// wenn er sich nach der Pause wieder füllt.
  static const _maxDrift = Duration(milliseconds: 500);

  late final _bar = AnimationController(
    vsync: this,
    value: _fraction,
    // Zeigt echte Zeit an, darf also auch bei reduzierter Bewegung nicht
    // schneller laufen
    animationBehavior: AnimationBehavior.preserve,
  );

  double get _fraction =>
      (widget.remaining.inMicroseconds / widget.total.inMicroseconds).clamp(
        0.0,
        1.0,
      );

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(RemainingTimeBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.remaining != oldWidget.remaining ||
        widget.total != oldWidget.total ||
        widget.isPlaying != oldWidget.isPlaying) {
      _follow();
    }
  }

  void _follow() {
    final drift = widget.total * (_bar.value - _fraction).abs();
    if (widget.isPlaying && drift < _maxDrift) {
      // Kleine Abweichungen gleicht das Tempo aus, ohne sichtbaren Sprung
      _bar.animateTo(0, duration: widget.total * _fraction);
    } else {
      _bar.animateTo(
        _fraction,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _bar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seconds = (_fraction * widget.total.inMilliseconds / 1000).ceil();
    return SizedBox(
      width: 264,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _bar,
              builder: (context, _) => LinearProgressIndicator(
                value: _bar.value,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: accentColor,
                backgroundColor: Colors.white24,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.secondsLeft(seconds),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
