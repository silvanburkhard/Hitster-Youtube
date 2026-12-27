import 'package:hitster_youtube/pages/solo_card.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:material_ui/material_ui.dart';

/// Fragt nach, ob das laufende Spiel wirklich enden soll.
Future<bool> showQuitDialog(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      barrierColor: const Color(0xB3160A22),
      builder: (_) => const _QuitDialog(),
    ) ??
    false;

/// Rückfrage vor dem Beenden, gestaltet wie eine Karte auf dem Tisch.
class _QuitDialog extends StatelessWidget {
  const _QuitDialog();

  @override
  Widget build(BuildContext context) {
    const buttonSize = Size.fromHeight(58);
    return Dialog(
      backgroundColor: const Color(0xFF3A1F4F),
      insetPadding: const EdgeInsets.all(28),
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFFBF3E4), width: 5),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SpinningSoloLogo(size: 76),
            const SizedBox(height: 18),
            Text(
              context.l10n.quitTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.quitText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: buttonSize),
              onPressed: () {
                haptic(HapticFeedback.lightImpact);
                Navigator.pop(context, false);
              },
              child: Text(context.l10n.keepPlaying),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: buttonSize),
              onPressed: () {
                haptic(HapticFeedback.lightImpact);
                Navigator.pop(context, true);
              },
              child: Text(context.l10n.quit),
            ),
          ],
        ),
      ),
    );
  }
}
