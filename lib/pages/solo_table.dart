import 'dart:math';

import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Tischfläche von oben: Licht in der Mitte, zum Rand dunkler, dazu die
/// feinen Rillen einer Schallplatte.
class SoloTable extends StatelessWidget {
  const SoloTable({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
    child: CustomPaint(size: Size.infinite, painter: _TablePainter()),
  );
}

class _TablePainter extends CustomPainter {
  const _TablePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(
      area,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.35),
          radius: 1.3,
          colors: [Color(0xFF74307F), Color(0xFF4A2463), Color(0xFF20112F)],
          stops: [0, 0.5, 1],
        ).createShader(area),
    );
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.035);
    final center = Offset(size.width * 0.5, size.height * 0.74);
    for (var radius = 70.0; radius < size.longestSide; radius += 14) {
      canvas.drawCircle(center, radius, groove);
    }
  }

  @override
  bool shouldRepaint(_TablePainter old) => false;
}

/// Konfetti, das mit [progress] von 0 bis 1 über den Tisch fällt.
class ConfettiPainter extends CustomPainter {
  ConfettiPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t == 0 || t == 1) return;
    final random = Random(3);
    const colors = [
      accentColor,
      Color(0xFFFFC53D),
      Color(0xFF3DD6C6),
      Colors.white,
    ];
    for (var i = 0; i < 110; i++) {
      final x = random.nextDouble() * size.width;
      final speed = 0.8 + random.nextDouble() * 0.9;
      final phase = random.nextDouble() * 2 * pi;
      final y =
          -40 - random.nextDouble() * 260 + t * speed * (size.height + 300);
      canvas
        ..save()
        ..translate(x + sin(t * 9 + phase) * 22, y)
        ..rotate(phase + t * 11)
        ..scale(1, cos(t * 16 + phase));
      canvas.drawRect(
        const Rect.fromLTWH(-4, -6, 8, 12),
        Paint()
          ..color = colors[i % colors.length].withValues(
            alpha: ((1 - t) * 4).clamp(0.0, 1.0),
          ),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter old) => old.progress != progress;
}
