import 'dart:math';

import 'package:hitster_youtube/pages/appear.dart';
import 'package:hitster_youtube/pages/solo_card.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

/// Oberste Karte des Stapels: verdeckt zeigt sie ihren QR-Code, aufgedeckt
/// Jahr, Titel und Interpret.
class StackCard extends StatelessWidget {
  const StackCard({super.key, required this.song, required this.isRevealed});

  static const flipDuration = Duration(milliseconds: 520);

  final SoloSong song;
  final bool isRevealed;

  @override
  Widget build(BuildContext context) {
    final front = FittedBox(child: SoloCardFront(song: song));
    final back = _StackCardBack(cardUrl: song.cardUrl);
    return AspectRatio(
      aspectRatio: 1,
      child: TweenAnimationBuilder(
        // Eine neue Karte liegt sofort verdeckt da, ohne zurückzudrehen
        key: ValueKey(song.cardUrl),
        tween: Tween<double>(end: isRevealed ? 1 : 0),
        duration: flipDuration,
        curve: Curves.easeInOutCubic,
        builder: (context, flip, _) {
          if (isCalm(context)) return flip < 0.5 ? back : front;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0008)
              ..rotateY(flip * pi),
            child: flip <= 0.5
                ? back
                // Ohne Gegendrehung wäre die Vorderseite spiegelverkehrt
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(pi),
                    child: front,
                  ),
          );
        },
      ),
    );
  }
}

/// Leere Rückseite in der Form einer Karte, auch für die Karten darunter.
class StackCardShape extends StatelessWidget {
  const StackCardShape({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black,
        // Hebt die schwarze Karte vom dunklen Tisch ab
        border: Border.all(color: Colors.white38, width: 1.5),
        // Gleich rund wie die vergrösserte Vorderseite
        borderRadius: BorderRadius.circular(
          constraints.maxWidth * 10 / soloCardSize.width,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 12,
            offset: Offset(2, 6),
          ),
        ],
      ),
      child: child,
    ),
  );
}

class _StackCardBack extends StatelessWidget {
  const _StackCardBack({required this.cardUrl});

  final String cardUrl;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: context.l10n.stackCode,
    child: StackCardShape(
      child: CustomPaint(size: Size.infinite, painter: QrPainter(cardUrl)),
    ),
  );
}

/// QR-Code in Weiss, mit dem dunklen Rand, den Scanner rundherum brauchen.
class QrPainter extends CustomPainter {
  QrPainter(this.data)
    : _code = QrImage(
        QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M),
      );

  /// Vorgeschriebener Rand in Modulen.
  static const _quietZone = 4;

  final String data;
  final QrImage _code;

  @override
  void paint(Canvas canvas, Size size) {
    final count = _code.moduleCount;
    final module = size.shortestSide / (count + 2 * _quietZone);
    // Kantenglättung liesse feine dunkle Linien zwischen den Modulen
    final paint = Paint()
      ..color = Colors.white
      ..isAntiAlias = false;
    for (var row = 0; row < count; row++) {
      for (var column = 0; column < count; column++) {
        if (!_code.isDark(row, column)) continue;
        canvas.drawRect(
          Rect.fromLTRB(
            (column + _quietZone) * module,
            (row + _quietZone) * module,
            (column + _quietZone + 1) * module,
            (row + _quietZone + 1) * module,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(QrPainter old) => old.data != data;
}
