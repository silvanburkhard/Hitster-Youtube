import 'package:hitster_youtube/pages/game_start_view.dart';
import 'package:hitster_youtube/pages/solo_card.dart';
import 'package:hitster_youtube/pages/solo_game_page.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:material_ui/material_ui.dart';

/// Songpaket wählen und eine Solo-Partie starten.
class SoloStartPage extends StatelessWidget {
  const SoloStartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GameStartView(
      logo: const SpinningSoloLogo(size: 52),
      title: l10n.singlePlayer,
      text: l10n.soloGoal,
      buttonLabel: l10n.dealCards,
      note: (pack) => switch (AppSettings.instance.soloBest(pack)) {
        0 => l10n.noRecord,
        final best => l10n.record(best),
      },
      play: (songs, pack) => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => SoloGamePage(songs: songs, pack: pack),
        ),
      ),
    );
  }
}
