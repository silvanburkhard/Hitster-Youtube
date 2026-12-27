import 'package:hitster_youtube/pages/game_start_view.dart';
import 'package:hitster_youtube/pages/team_count.dart';
import 'package:hitster_youtube/pages/team_game_page.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Songpaket und Anzahl Teams wählen, dann an einem Handy spielen.
class TeamStartPage extends StatefulWidget {
  const TeamStartPage({super.key});

  @override
  State<TeamStartPage> createState() => _TeamStartPageState();
}

class _TeamStartPageState extends State<TeamStartPage> {
  final _settings = AppSettings.instance;

  Future<void> _play(List<SoloSong> songs, SoloPack _) async {
    // Beim Beraten rührt lange niemand das Handy an. Browser dürfen das
    // Anlassen des Displays verweigern.
    WakelockPlus.enable().ignore();
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TeamGamePage(songs: songs, teams: _settings.teams),
      ),
    );
    WakelockPlus.toggle(enable: _settings.keepScreenOn).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GameStartView(
      logo: const Icon(Icons.groups_rounded, color: Colors.white, size: 52),
      title: l10n.teamPlay,
      text: l10n.teamGoal,
      buttonLabel: l10n.dealCards,
      play: _play,
      options: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: TeamCount(),
        ),
      ),
    );
  }
}
