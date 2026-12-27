import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/pages/solo_cover.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Titelbild, Name, Landeskürzel und Songzahl eines Songpakets.
class SoloPackTile extends StatelessWidget {
  const SoloPackTile({
    super.key,
    required this.pack,
    required this.isSelected,
    required this.onTap,
    this.songCount,
  });

  final SoloPack pack;
  final bool isSelected;
  final VoidCallback onTap;

  /// Steht bei einzelnen Versionen unter dem Namen, sobald gezählt ist.
  final int? songCount;

  void _select() {
    haptic(HapticFeedback.selectionClick);
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: pack.fullName(context.l10n),
      value: songCount == null ? null : context.l10n.songCount(songCount!),
      excludeSemantics: true,
      onTap: _select,
      child: ClickArea(
        onTap: _select,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.white24,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Column(
                  children: [
                    Expanded(
                      child: ClipRect(
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: SoloCoverPainter(pack),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      color: const Color(0xFF2B1B3D),
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 6,
                      ),
                      child: Column(
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              pack.label(context.l10n),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (pack.country != null)
                            Text(
                              songCount == null
                                  ? ''
                                  : context.l10n.songCount(songCount!),
                              textScaler: TextScaler.noScaling,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (pack.code(context.l10n) case final code?)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xE62B1B3D),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        child: Text(
                          code,
                          textScaler: TextScaler.noScaling,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: AnimatedScale(
                    scale: isSelected ? 1 : 0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: const CircleAvatar(
                      radius: 13,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.check, color: accentColor, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
