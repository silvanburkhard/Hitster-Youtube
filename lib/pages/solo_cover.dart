import 'dart:math';

import 'package:hitster_youtube/services/solo_game.dart';
import 'package:material_ui/material_ui.dart';

/// Selbst gezeichnetes Titelbild für ein Songpaket. Gemalt wird auf einer
/// 95 Einheiten hohen Fläche; seitlich füllt der Hintergrund den Rest.
class SoloCoverPainter extends CustomPainter {
  const SoloCoverPainter(this.pack);

  final SoloPack pack;

  static const _ink = Color(0xFF2B1B3D);
  static const _cream = Color(0xFFFBF3E4);
  static const _yellow = Color(0xFFFFC53D);
  static const _red = Color(0xFFE5383B);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width / 2, 0)
      ..scale(size.height / 95);
    // Der Ursprung liegt oben in der Mitte
    switch (pack.cover) {
      case SoloCover.records:
        _paintRecords(canvas);
      case SoloCover.rock:
        _paintRock(canvas);
      case SoloCover.heart:
        _paintSchlager(canvas);
      case SoloCover.boombox:
        _paintBoombox(canvas);
      case SoloCover.film:
        _paintFilm(canvas);
      case SoloCover.mountains:
        _paintMountains(canvas);
      case SoloCover.beach:
        _paintBeach(canvas);
      case SoloCover.tree:
        _paintTree(canvas);
      case SoloCover.disco:
        _paintDisco(canvas);
      case SoloCover.balloons:
        _paintBalloons(canvas);
      case SoloCover.bingo:
        _paintBingo(canvas);
      case SoloCover.versus:
        _paintVersus(canvas);
      case SoloCover.microphone:
        _paintMicrophone(canvas);
    }
    canvas.restore();
  }

  /// Hintergrund je Land, damit gleiche Motive unterscheidbar bleiben.
  Color get _tint {
    const colors = [
      Color(0xFF1FA397),
      Color(0xFFFF8A5C),
      Color(0xFF5B92F0),
      Color(0xFFFFC53D),
      Color(0xFFB79CFF),
      Color(0xFF7CC26A),
      Color(0xFFFF7FB0),
    ];
    final country = pack.country;
    if (country == null) return colors.first;
    return colors[country.codeUnits.fold(0, (sum, c) => sum + c) %
        colors.length];
  }

  Paint _fill(Color color) => Paint()..color = color;

  void _background(Canvas canvas, Color color) =>
      canvas.drawRect(const Rect.fromLTWH(-200, 0, 400, 300), _fill(color));

  void _box(Canvas canvas, Rect rect, double radius, Color color) =>
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        _fill(color),
      );

  void _polygon(Canvas canvas, List<Offset> points, Color color) =>
      canvas.drawPath(Path()..addPolygon(points, true), _fill(color));

  void _paintRecords(Canvas canvas) {
    _background(canvas, _tint);
    for (final (x, y, color) in const [
      (-42.0, 40.0, _yellow),
      (42.0, 40.0, Color(0xFFFF7A9C)),
      (0.0, 54.0, _cream),
    ]) {
      final center = Offset(x, y);
      canvas.drawCircle(center, 34, _fill(_ink));
      for (final radius in const [29.0, 24.0, 19.0]) {
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = Colors.white24,
        );
      }
      canvas
        ..drawCircle(center, 13, _fill(color))
        ..drawCircle(center, 2.5, _fill(_ink));
    }
  }

  void _paintRock(Canvas canvas) {
    _background(canvas, _red);
    for (var i = 0; i < 12; i++) {
      final angle = i * pi / 6;
      _polygon(canvas, [
        const Offset(0, 47),
        const Offset(0, 47) + Offset.fromDirection(angle, 200),
        const Offset(0, 47) + Offset.fromDirection(angle + pi / 12, 200),
      ], const Color(0xFFC81D2B));
    }
    // Plektrum mit Blitz
    canvas.drawPath(
      Path()
        ..moveTo(0, 90)
        ..cubicTo(-16, 82, -40, 42, -38, 24)
        ..cubicTo(-36, 6, 36, 6, 38, 24)
        ..cubicTo(40, 42, 16, 82, 0, 90),
      _fill(_ink),
    );
    _polygon(canvas, const [
      Offset(6, 16),
      Offset(-16, 48),
      Offset(-2, 48),
      Offset(-8, 76),
      Offset(16, 40),
      Offset(2, 40),
    ], _yellow);
  }

  void _paintSchlager(Canvas canvas) {
    _background(canvas, const Color(0xFFFF8A5C));
    canvas
      ..drawCircle(const Offset(0, 62), 58, _fill(const Color(0xFFFFA96B)))
      ..drawCircle(const Offset(0, 62), 44, _fill(_yellow));
    canvas.drawRect(
      const Rect.fromLTWH(-200, 84, 400, 200),
      _fill(const Color(0xFF1C7C8C)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 82)
        ..cubicTo(-48, 50, -34, 18, -14, 20)
        ..cubicTo(-5, 21, 0, 28, 0, 33)
        ..cubicTo(0, 28, 5, 21, 14, 20)
        ..cubicTo(34, 18, 48, 50, 0, 82),
      _fill(const Color(0xFFD81B60)),
    );
  }

  void _paintBoombox(Canvas canvas) {
    _background(canvas, pack.country == null ? _yellow : _tint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-38, 11, 76, 30),
        const Radius.circular(8),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = _ink,
    );
    _box(canvas, const Rect.fromLTWH(-60, 27, 120, 60), 7, _ink);
    for (final x in const [-37.0, 37.0]) {
      canvas
        ..drawCircle(Offset(x, 60), 20, _fill(_cream))
        ..drawCircle(Offset(x, 60), 15, _fill(const Color(0xFF6A2FB5)))
        ..drawCircle(Offset(x, 60), 6, _fill(_cream));
    }
    _box(canvas, const Rect.fromLTWH(-13, 48, 26, 18), 3, _cream);
    for (var i = 0; i < 4; i++) {
      _box(canvas, Rect.fromLTWH(-13 + i * 7.0, 72, 5, 6), 1, _red);
      _box(canvas, Rect.fromLTWH(-13 + i * 7.0, 33, 5, 5), 1, _yellow);
    }
  }

  void _paintFilm(Canvas canvas) {
    _background(canvas, const Color(0xFF2F6FDE));
    _polygon(canvas, const [
      Offset(-30, 0),
      Offset(30, 0),
      Offset(130, 130),
      Offset(-130, 130),
    ], const Color(0xFF5B92F0));
    void stripes() {
      _box(canvas, const Rect.fromLTWH(-46, 28, 92, 14), 2, _cream);
      for (var x = -40.0; x < 40; x += 24) {
        _polygon(canvas, [
          Offset(x, 28),
          Offset(x + 12, 28),
          Offset(x + 6, 42),
          Offset(x - 6, 42),
        ], _ink);
      }
    }

    _box(canvas, const Rect.fromLTWH(-46, 40, 92, 50), 4, _ink);
    stripes();
    // Obere Klappe, links aufgehängt
    canvas
      ..save()
      ..translate(-46, 28)
      ..rotate(-0.24)
      ..translate(46, -42);
    stripes();
    canvas.restore();
    _polygon(canvas, const [
      Offset(-9, 52),
      Offset(-9, 80),
      Offset(15, 66),
    ], _yellow);
  }

  void _paintMountains(Canvas canvas) {
    _background(canvas, const Color(0xFFBFE3F2));
    canvas.drawCircle(const Offset(46, 24), 13, _fill(_yellow));
    _polygon(canvas, const [
      Offset(-10, 95),
      Offset(44, 38),
      Offset(110, 95),
    ], const Color(0xFF6C86A8));
    _polygon(canvas, const [
      Offset(-95, 95),
      Offset(-22, 14),
      Offset(48, 95),
    ], const Color(0xFF43597C));
    _polygon(canvas, const [
      Offset(-22, 14),
      Offset(-46, 41),
      Offset(-34, 37),
      Offset(-24, 46),
      Offset(-14, 36),
      Offset(1, 41),
    ], Colors.white);
    canvas.drawOval(
      const Rect.fromLTWH(-130, 76, 260, 90),
      _fill(const Color(0xFF4C9A4A)),
    );
    // Alphorn
    canvas.drawPath(
      Path()
        ..moveTo(-34, 68)
        ..quadraticBezierTo(24, 92, 42, 80),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 5
        ..color = const Color(0xFF8A4B22),
    );
    canvas.drawCircle(const Offset(44, 78), 7, _fill(const Color(0xFF5E3014)));
  }

  void _paintBeach(Canvas canvas) {
    _background(canvas, const Color(0xFF7FD3F7));
    canvas
      ..drawCircle(const Offset(-48, 24), 14, _fill(_yellow))
      ..drawRect(
        const Rect.fromLTWH(-200, 58, 400, 200),
        _fill(const Color(0xFF1C9BB0)),
      )
      ..drawOval(
        const Rect.fromLTWH(-120, 70, 240, 90),
        _fill(const Color(0xFFFFE0A3)),
      )
      // Sonnenschirm, leicht geneigt
      ..save()
      ..translate(14, 48)
      ..rotate(0.18);
    _box(canvas, const Rect.fromLTWH(-1.5, -4, 3, 40), 1, _ink);
    const dome = Rect.fromLTWH(-38, -34, 76, 68);
    for (var i = 0; i < 6; i++) {
      canvas.drawArc(
        dome,
        pi + i * pi / 6,
        pi / 6,
        true,
        _fill(i.isEven ? _red : _cream),
      );
    }
    canvas.restore();
  }

  void _paintTree(Canvas canvas) {
    _background(canvas, const Color(0xFF254A8F));
    final random = Random(5);
    for (var i = 0; i < 40; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * 220 - 110, random.nextDouble() * 85),
        1 + random.nextDouble() * 1.3,
        _fill(Colors.white70),
      );
    }
    canvas.drawOval(
      const Rect.fromLTWH(-140, 78, 280, 60),
      _fill(Colors.white),
    );
    _box(
      canvas,
      const Rect.fromLTWH(-5, 74, 10, 12),
      1,
      const Color(0xFF7A4A2A),
    );
    for (final (y, width) in const [(42.0, 34.0), (26.0, 27.0), (10.0, 19.0)]) {
      _polygon(canvas, [
        Offset(0, y),
        Offset(-width, y + 34),
        Offset(width, y + 34),
      ], const Color(0xFF2F9E5B));
    }
    for (final (x, y, color) in const [
      (-14.0, 70.0, _red),
      (12.0, 66.0, _yellow),
      (-6.0, 53.0, _yellow),
      (9.0, 46.0, _red),
      (0.0, 34.0, _cream),
    ]) {
      canvas.drawCircle(Offset(x, y), 3.2, _fill(color));
    }
    canvas.drawCircle(const Offset(0, 10), 5, _fill(_yellow));
  }

  void _paintDisco(Canvas canvas) {
    _background(canvas, const Color(0xFF8E2DA8));
    const center = Offset(0, 50);
    for (var i = 0; i < 8; i++) {
      final angle = i * pi / 4 + 0.2;
      _polygon(canvas, [
        center,
        center + Offset.fromDirection(angle, 200),
        center + Offset.fromDirection(angle + 0.28, 200),
      ], const Color(0xFFB44FCB));
    }
    _box(canvas, const Rect.fromLTWH(-1, 0, 2, 20), 0, _cream);
    canvas
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: 33)));
    const colors = [
      Color(0xFFDDE7F5),
      Color(0xFF9FB4D8),
      Color(0xFFFFC4E1),
      Color(0xFF7F93BD),
    ];
    for (var row = 0; row < 7; row++) {
      for (var column = 0; column < 7; column++) {
        _box(
          canvas,
          Rect.fromLTWH(-34 + column * 10.0, 16 + row * 10.0, 9, 9),
          1,
          colors[(row * 3 + column * 5 + row * column) % colors.length],
        );
      }
    }
    canvas.restore();
  }

  void _paintBalloons(Canvas canvas) {
    _background(canvas, const Color(0xFF35B6C9));
    for (final (x, y, color) in const [
      (-38.0, 38.0, _yellow),
      (38.0, 34.0, Color(0xFFFF7FB0)),
      (0.0, 30.0, _red),
    ]) {
      canvas
        ..drawLine(
          Offset(x, y + 20),
          const Offset(0, 98),
          Paint()
            ..color = _cream
            ..strokeWidth = 1.5,
        )
        ..drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 36, height: 44),
          _fill(color),
        )
        ..drawOval(
          Rect.fromCenter(center: Offset(x - 8, y - 9), width: 6, height: 11),
          _fill(Colors.white54),
        );
    }
  }

  void _paintBingo(Canvas canvas) {
    _background(canvas, _tint);
    // Karte mit Feldern, fünf davon in einer Reihe markiert
    _box(canvas, const Rect.fromLTWH(-41, 6, 82, 82), 6, _cream);
    for (var row = 0; row < 5; row++) {
      for (var column = 0; column < 5; column++) {
        final cell = Rect.fromLTWH(
          -36 + column * 15.0,
          11 + row * 15.0,
          12,
          12,
        );
        _box(canvas, cell, 2, const Color(0xFFD9CBB4));
        if (row == column) canvas.drawCircle(cell.center, 6, _fill(_red));
      }
    }
  }

  void _paintVersus(Canvas canvas) {
    _background(canvas, const Color(0xFFFF8A5C));
    _polygon(canvas, const [
      Offset(12, 0),
      Offset(300, 0),
      Offset(300, 95),
      Offset(-12, 95),
    ], const Color(0xFF3F6FE0));
    // Kassette gegen CD
    _box(canvas, const Rect.fromLTWH(-74, 28, 56, 38), 4, _ink);
    _box(canvas, const Rect.fromLTWH(-68, 34, 44, 18), 2, _cream);
    canvas
      ..drawCircle(const Offset(-57, 43), 5, _fill(_ink))
      ..drawCircle(const Offset(-35, 43), 5, _fill(_ink))
      ..drawCircle(const Offset(46, 47), 28, _fill(const Color(0xFFDDE7F5)))
      ..drawArc(
        Rect.fromCircle(center: const Offset(46, 47), radius: 28),
        -1.2,
        0.7,
        true,
        _fill(const Color(0xFFFFC4E1)),
      )
      ..drawCircle(const Offset(46, 47), 9, _fill(_ink))
      ..drawCircle(const Offset(46, 47), 4, _fill(_cream));
  }

  void _paintMicrophone(Canvas canvas) {
    _background(canvas, _tint);
    canvas
      ..save()
      ..translate(0, 48)
      ..rotate(0.6);
    _polygon(canvas, const [
      Offset(-9, -8),
      Offset(9, -8),
      Offset(5, 46),
      Offset(-5, 46),
    ], _ink);
    canvas.drawCircle(const Offset(0, -20), 18, _fill(const Color(0xFFDDE7F5)));
    for (var i = -2; i <= 2; i++) {
      canvas.drawLine(
        Offset(-14, -20 + i * 6),
        Offset(14, -20 + i * 6),
        Paint()
          ..color = const Color(0xFF7F93BD)
          ..strokeWidth = 1.5,
      );
    }
    _box(canvas, const Rect.fromLTWH(-13, -8, 26, 7), 3, _red);
    canvas.restore();
  }

  @override
  bool shouldRepaint(SoloCoverPainter old) => old.pack != pack;
}
