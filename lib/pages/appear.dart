import 'package:material_ui/material_ui.dart';

/// «Bewegung reduzieren» ist am Gerät eingeschaltet.
bool isCalm(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;

/// Blendet [child] beim ersten Anzeigen ein und hebt es dabei leicht an.
///
/// Bewusst um einzelne Inhalte statt als Seitenübergang: Eine halb
/// durchsichtige Player-Seite würde das Video und damit die Lösung zeigen.
class Appear extends StatelessWidget {
  const Appear({super.key, this.delay = 0, required this.child});

  /// Verzögerung in Millisekunden, um Inhalte zu staffeln.
  final int delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final total = delay + 320;
    final rise = isCalm(context) ? 0.0 : 12.0;
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, rise * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Lässt [child] langsam ein wenig grösser und wieder kleiner werden.
class Breathing extends StatefulWidget {
  const Breathing({super.key, required this.child});

  final Widget child;

  @override
  State<Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<Breathing>
    with SingleTickerProviderStateMixin {
  late final _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final _scale = Tween(
    begin: 1.0,
    end: 1.035,
  ).animate(CurvedAnimation(parent: _breath, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isCalm(context)) {
      _breath.value = 0;
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}
