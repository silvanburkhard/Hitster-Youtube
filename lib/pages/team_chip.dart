import 'package:hitster_youtube/services/team_game.dart';
import 'package:material_ui/material_ui.dart';

/// Farbe jedes Teams, hell genug für dunkle Schrift.
const teamColors = [
  Color(0xFFFFC53D),
  Color(0xFF3DD6C6),
  Color(0xFFFF9068),
  Color(0xFF8FB8FF),
  Color(0xFF9BE873),
  Color(0xFFE0A3FF),
];

/// Schrift und Symbole auf [teamColors].
const teamInk = Color(0xFF2E1A47);

/// Spielchip mit der Nummer eines Teams.
class TeamChip extends StatelessWidget {
  const TeamChip({super.key, required this.team, required this.size});

  final int team;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.1),
    decoration: BoxDecoration(
      color: teamColors[team],
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: size * 0.09),
      boxShadow: const [
        BoxShadow(color: Colors.black45, blurRadius: 3, offset: Offset(1, 2)),
      ],
    ),
    child: FittedBox(
      child: Text(
        '${team + 1}',
        style: const TextStyle(
          color: teamInk,
          height: 1,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
  );
}

/// Punkt für jeden Chip, den ein Team haben kann; leer, was ihm fehlt.
class ChipCount extends StatelessWidget {
  const ChipCount({
    super.key,
    required this.chips,
    required this.color,
    this.size = 7,
  });

  final int chips;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < TeamGame.maxChips; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          width: size,
          height: size,
          margin: EdgeInsets.symmetric(horizontal: size * 0.15),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < chips ? color : Colors.transparent,
            border: Border.all(color: i < chips ? color : Colors.white38),
          ),
        ),
    ],
  );
}
