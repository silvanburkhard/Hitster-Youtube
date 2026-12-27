import 'dart:math';

import 'package:hitster_youtube/pages/appear.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';

const soloCardSize = Size.square(112);

/// Eine Umdrehung bei 33⅓ Umdrehungen pro Minute.
const soloRecordTurn = Duration(milliseconds: 1800);
const _ink = Color(0xFF2B1B3D);
const _paper = Color(0xFFFBF3E4);
const _black = Color(0xFF0C0A10);

/// Kleiner fester Drehwinkel pro Song: Manche Karten liegen gerade, die
/// meisten etwas schief.
double cardTilt(String url) {
  final random = Random(
    url.codeUnits.fold<int>(7, (h, c) => (h * 31 + c) & 0xFFFFFF),
  );
  if (random.nextInt(4) == 0) return 0;
  final degrees = 1.5 + random.nextDouble() * 4;
  return (random.nextBool() ? degrees : -degrees) * pi / 180;
}

/// Jedes Jahrzehnt hat eine eigene kräftige Farbe.
Color decadeColor(int year) => switch (year ~/ 10) {
  < 195 => const Color(0xFFD9B38C),
  195 => const Color(0xFFFF8A5C),
  196 => const Color(0xFFFFC53D),
  197 => const Color(0xFFB5D94C),
  198 => const Color(0xFFFF7FB0),
  199 => const Color(0xFF3DD6B5),
  200 => const Color(0xFF5CC3FF),
  201 => const Color(0xFFB79CFF),
  _ => const Color(0xFFFF9BE0),
};

BoxDecoration _cardShape(
  double lift, {
  Color border = Colors.white30,
  double borderWidth = 1,
  Color? glow,
}) => BoxDecoration(
  color: _black,
  borderRadius: BorderRadius.circular(10),
  // Hebt die schwarze Karte vom dunklen Tisch ab
  border: Border.all(color: border, width: borderWidth),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.5 - 0.15 * lift),
      blurRadius: 5 + 20 * lift,
      offset: Offset(1 + 5 * lift, 3 + 17 * lift),
    ),
    if (glow != null) BoxShadow(color: glow, blurRadius: 22, spreadRadius: 5),
  ],
);

/// Aufgedeckte Karte: das Jahr gross in der Mitte, darüber der Titel,
/// darunter der Interpret. Der dünne Rand trägt die Farbe des
/// Jahrzehnts.
class SoloCardFront extends StatelessWidget {
  const SoloCardFront({
    super.key,
    required this.song,
    this.lift = 0,
    this.glow,
  });

  final SoloSong song;
  final double lift;
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${song.year}, ${song.title}, ${song.artist}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: _cardShape(
          lift,
          border: decadeColor(song.year),
          borderWidth: 1.5,
          glow: glow,
        ),
        child: SizedBox.fromSize(
          size: soloCardSize,
          // Die Karte hat eine feste Grösse, also auch ihre Schrift
          child: MediaQuery.withNoTextScaling(
            child: Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                children: [
                  Expanded(child: _line(song.title, FontWeight.w800)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${song.year}',
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        height: 1,
                        letterSpacing: -1,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Expanded(child: _line(song.artist, FontWeight.w500)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(String text, FontWeight weight) => Center(
    child: Text(
      text,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Colors.white,
        fontSize: 11,
        height: 1.1,
        letterSpacing: 0,
        fontWeight: weight,
      ),
    ),
  );
}

/// Rückseite, nur mit dem Logo. Dessen Platte dreht sich mit [turn].
class SoloCardBack extends StatelessWidget {
  const SoloCardBack({super.key, this.lift = 0, this.turn = 0, this.progress});

  final double lift;
  final double turn;

  /// Songfortschritt für den Tonarm; null = Arm liegt neben der Platte.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: soloCardSize.width,
      height: soloCardSize.height,
      alignment: Alignment.center,
      decoration: _cardShape(lift),
      // Der Arm senkt sich weich auf die Platte und gleicht die Sprünge
      // zwischen zwei Positionsmeldungen des Players aus
      child: TweenAnimationBuilder(
        tween: Tween<double>(end: SoloLogoPainter.armAngle(progress)),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        builder: (context, arm, _) => CustomPaint(
          size: const Size.square(84),
          painter: SoloLogoPainter(turn: turn, arm: arm),
        ),
      ),
    );
  }
}

/// Logo von «Einzelspiel»: ein Plattenspieler von oben. [turn] dreht die Platte,
/// [arm] schwenkt den Tonarm.
class SoloLogoPainter extends CustomPainter {
  const SoloLogoPainter({this.turn = 0, this.arm = 0});

  final double turn;

  /// Winkel gegenüber der gezeichneten Grundstellung, siehe [armAngle].
  final double arm;

  static const _center = Offset(42, 50);
  static const _pivot = Offset(87, 22);
  static const _needle = Offset(63, 72.5);
  static const _outerGroove = 32.0;
  static const _innerGroove = 17.0;
  static const _rest = 43.0;

  // Die Verläufe hängen nur von den festen Massen ab und entstehen einmal,
  // weil die Platte in jedem Bild neu gezeichnet wird
  static final _plinth = RRect.fromRectAndRadius(
    const Rect.fromLTWH(0, 6, 100, 88),
    const Radius.circular(10),
  );
  static final _wood = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFB87345), Color(0xFF94532F), Color(0xFF6B3622)],
    ).createShader(_plinth.outerRect);
  static final _grain = _stroke(0.9, const Color(0x38401A0E));
  static final _plinthEdge = _stroke(1.2, Colors.white24);
  static final _shadow = Paint()..color = const Color(0x59000000);
  static final _platter = _metal(_center, 38);
  static final _bearing = _metal(_pivot, 4.5);
  static final _knob = _metal(const Offset(87, 81), 5.5);
  static final _knobMark = _stroke(1.2, const Color(0xFF1D1B1F));
  static final _groove = _stroke(0.7, Colors.white12);
  static final _shine = Paint()
    ..shader = const SweepGradient(
      colors: [
        Color(0x00FFFFFF),
        Color(0x47FFFFFF),
        Color(0x00FFFFFF),
        Color(0x00FFFFFF),
        Color(0x47FFFFFF),
        Color(0x00FFFFFF),
        Color(0x00FFFFFF),
      ],
      stops: [0.06, 0.13, 0.2, 0.56, 0.63, 0.7, 1],
    ).createShader(Rect.fromCircle(center: _center, radius: 35));
  static final _armShadow = _stroke(4, const Color(0x59000000));
  static final _armMetal = _stroke(3.8, const Color(0xFFB4B7BE));
  static final _armLight = _stroke(1.4, const Color(0xFFF4F5F7));
  static final _headEdge = _stroke(8, const Color(0xFFB4B7BE), StrokeCap.butt);
  static final _head = _stroke(6.4, const Color(0xFF1D1B1F), StrokeCap.butt);

  static Paint _stroke(
    double width,
    Color color, [
    StrokeCap cap = StrokeCap.round,
  ]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = cap
    ..strokeJoin = StrokeJoin.round
    ..color = color;

  /// Gebürstetes Metall, das rundum hell und dunkel spiegelt.
  static Paint _metal(Offset center, double radius) =>
      Paint()
        ..shader = const SweepGradient(
          colors: [
            Color(0xFF9A9DA5),
            Color(0xFFF1F2F4),
            Color(0xFF8B8E96),
            Color(0xFFE6E7EA),
            Color(0xFF9A9DA5),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

  /// Armwinkel, bei dem die Nadel zum Songfortschritt [progress] in der
  /// passenden Rille liegt: am Anfang ganz aussen, am Ende beim Etikett.
  static double armAngle(double? progress) {
    final radius = progress == null
        ? _rest
        : _outerGroove + (_innerGroove - _outerGroove) * progress;
    // Kosinussatz im Dreieck aus Lager, Plattenmitte und Nadel
    final toCenter = _center - _pivot;
    final toNeedle = _needle - _pivot;
    final a = toCenter.distance;
    final b = toNeedle.distance;
    final angle = acos((a * a + b * b - radius * radius) / (2 * a * b));
    return toCenter.direction - toNeedle.direction - angle;
  }

  /// Abstand der Nadel von der Plattenmitte bei diesem Armwinkel.
  static double needleRadius(double arm) {
    final toNeedle = _needle - _pivot;
    final needle =
        _pivot +
        Offset.fromDirection(toNeedle.direction + arm, toNeedle.distance);
    return (needle - _center).distance;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Gezeichnet auf 100 × 100 Einheiten
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    final paint = Paint();

    // Zarge aus Nussholz mit feiner Maserung und heller Oberkante
    canvas
      ..save()
      ..clipRRect(_plinth)
      ..drawRRect(_plinth, _wood);
    for (final (index, y) in const [
      15.0,
      26.0,
      41.0,
      57.0,
      74.0,
      86.0,
    ].indexed) {
      final bend = index.isEven ? 5.0 : -4.0;
      canvas.drawPath(
        Path()
          ..moveTo(0, y)
          ..cubicTo(30, y + bend, 65, y - bend, 100, y + bend / 2),
        _grain,
      );
    }
    canvas
      ..restore()
      ..drawRRect(_plinth.deflate(0.6), _plinthEdge);

    // Plattenteller aus Aluminium, darauf das schwarze Vinyl
    canvas
      ..drawCircle(_center + const Offset(0.8, 1.6), 38.5, _shadow)
      ..drawCircle(_center, 38, _platter)
      ..drawCircle(_center, 35, paint..color = const Color(0xFF121113));
    for (final radius in const [31.0, 27.0, 23.0, 19.0]) {
      canvas.drawCircle(_center, radius, _groove);
    }
    // Das Licht bleibt stehen, während sich die Platte dreht
    canvas.drawCircle(_center, 34.5, _shine);

    // Etikett mit halber Farbfläche, damit man die Drehung sieht
    canvas
      ..save()
      ..translate(_center.dx, _center.dy)
      ..rotate(turn * 2 * pi)
      ..drawCircle(Offset.zero, 14, paint..color = _paper)
      ..drawArc(
        Rect.fromCircle(center: Offset.zero, radius: 14),
        0,
        pi,
        true,
        paint..color = accentColor,
      )
      ..drawCircle(const Offset(0, -8), 2, paint..color = _ink)
      ..restore()
      ..drawCircle(_center, 2.2, paint..color = const Color(0xFFD5D7DC));

    // Tonarm aus Metall mit schwarzem Tonkopf, daneben der Drehregler
    final armPath = Path()
      ..moveTo(_pivot.dx, _pivot.dy)
      ..lineTo(85, 56)
      ..lineTo(68, 69);
    canvas
      ..drawCircle(const Offset(87.5, 82), 6, _shadow)
      ..drawCircle(const Offset(87, 81), 5.5, _knob)
      ..drawLine(const Offset(87, 81), const Offset(87, 77), _knobMark)
      ..drawCircle(_pivot, 8, paint..color = const Color(0xFF1D1B1F))
      ..save()
      ..translate(_pivot.dx, _pivot.dy)
      ..rotate(arm)
      ..translate(-_pivot.dx, -_pivot.dy)
      ..drawPath(armPath.shift(const Offset(0.8, 1.4)), _armShadow)
      ..drawPath(armPath, _armMetal)
      ..drawPath(armPath, _armLight)
      ..drawLine(const Offset(69, 68), _needle, _headEdge)
      ..drawLine(const Offset(68.6, 68.3), const Offset(63.6, 72), _head)
      ..restore()
      ..drawCircle(_pivot, 4.5, _bearing)
      ..restore();
  }

  @override
  bool shouldRepaint(SoloLogoPainter old) => old.turn != turn || old.arm != arm;
}

/// Logo, dessen Platte sich dauernd dreht. Steht still, wenn am Gerät
/// «Bewegung reduzieren» eingeschaltet ist.
class SpinningSoloLogo extends StatefulWidget {
  const SpinningSoloLogo({super.key, required this.size});

  final double size;

  @override
  State<SpinningSoloLogo> createState() => _SpinningSoloLogoState();
}

class _SpinningSoloLogoState extends State<SpinningSoloLogo>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(vsync: this, duration: soloRecordTurn);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isCalm(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _turn,
      builder: (context, _) => CustomPaint(
        size: Size.square(widget.size),
        painter: SoloLogoPainter(
          turn: _turn.value,
          arm: SoloLogoPainter.armAngle(0.3),
        ),
      ),
    ),
  );
}
