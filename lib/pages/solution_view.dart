import 'package:hitster_youtube/services/app_locale.dart';
import 'package:material_ui/material_ui.dart';

/// Jahr, Titel und Interpret einer Karte, passend in jeden Platz verkleinert.
class SolutionView extends StatelessWidget {
  const SolutionView({super.key, required this.song});

  /// Zeile aus der Datenbank
  final Map<String, dynamic> song;

  @override
  Widget build(BuildContext context) {
    // Bei einzelnen Karten fehlt das Jahr (leer oder 0)
    final year = song['Year'] as int? ?? 0;
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: constraints.maxWidth,
          child: Column(
            children: [
              Text(
                year == 0 ? '?' : '$year',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 72,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${song['Title'] ?? ''}',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${song['Artist'] ?? ''}',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.yearHint,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
