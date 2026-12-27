import 'package:hitster_youtube/pages/card_stack_page.dart';
import 'package:hitster_youtube/pages/game_start_view.dart';
import 'package:hitster_youtube/pages/team_count.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/connection_status.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Songpaket und Zeitleisten wählen, dann das Handy in die Tischmitte legen.
class StackStartPage extends StatefulWidget {
  const StackStartPage({super.key});

  @override
  State<StackStartPage> createState() => _StackStartPageState();
}

class _StackStartPageState extends State<StackStartPage> {
  final _settings = AppSettings.instance;

  Future<void> _play(List<SoloSong> songs, SoloPack _) async {
    // Das Handy liegt lange unberührt da und braucht selbst kein Internet.
    // Browser dürfen das Anlassen des Displays verweigern.
    WakelockPlus.enable().ignore();
    needsConnection.value = false;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CardStackPage(
          songs: songs,
          teams: _settings.stackTimelines ? _settings.teams : 0,
        ),
      ),
    );
    needsConnection.value = true;
    WakelockPlus.toggle(enable: _settings.keepScreenOn).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GameStartView(
      logo: const Icon(Icons.qr_code_2_rounded, color: Colors.white, size: 52),
      title: l10n.cardStack,
      text: l10n.stackIntro,
      buttonLabel: l10n.shuffleCards,
      play: _play,
      options: _buildTimelineOptions(),
    );
  }

  Widget _buildTimelineOptions() {
    final l10n = context.l10n;
    return Material(
      color: Colors.white.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 4,
            ),
            title: Text(l10n.timelines, style: optionTitleStyle),
            subtitle: Text(
              l10n.timelinesText,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            value: _settings.stackTimelines,
            onChanged: (value) {
              haptic(HapticFeedback.selectionClick);
              setState(() => _settings.stackTimelines = value);
            },
          ),
          if (_settings.stackTimelines)
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: TeamCount(),
            ),
        ],
      ),
    );
  }
}
