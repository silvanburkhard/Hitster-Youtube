import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:material_ui/material_ui.dart';

const optionTitleStyle = TextStyle(
  color: Colors.white,
  fontSize: 16,
  fontWeight: FontWeight.w600,
);

/// Wahl der Anzahl Teams; die App merkt sie sich.
class TeamCount extends StatefulWidget {
  const TeamCount({super.key});

  @override
  State<TeamCount> createState() => _TeamCountState();
}

class _TeamCountState extends State<TeamCount> {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(context.l10n.teams, style: optionTitleStyle),
        const SizedBox(width: 16),
        Expanded(
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              minimumSize: const Size(0, 48),
              padding: EdgeInsets.zero,
              foregroundColor: Colors.white,
              selectedForegroundColor: const Color(0xFF2E1A47),
              selectedBackgroundColor: Colors.white,
              side: const BorderSide(color: Colors.white30),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            segments: [
              for (var teams = 2; teams <= 6; teams++)
                ButtonSegment(value: teams, label: Text('$teams')),
            ],
            selected: {AppSettings.instance.teams},
            onSelectionChanged: (selection) {
              haptic(HapticFeedback.selectionClick);
              setState(() => AppSettings.instance.teams = selection.single);
            },
          ),
        ),
      ],
    );
  }
}
