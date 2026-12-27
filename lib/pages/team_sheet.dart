import 'package:hitster_youtube/pages/solo_card.dart';
import 'package:hitster_youtube/pages/team_chip.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/services/team_game.dart';
import 'package:material_ui/material_ui.dart';

/// Zeigt Zeitleiste und Chips eines Teams und verkauft ihm eine Karte.
Future<void> showTeamSheet(
  BuildContext context, {
  required TeamGame game,
  required int team,
  required bool Function() canBuy,
  required SoloSong? Function() onBuy,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: const Color(0xFF3A1F4F),
  barrierColor: const Color(0xB3160A22),
  constraints: const BoxConstraints(maxWidth: 560),
  builder: (_) =>
      _TeamSheet(game: game, team: team, canBuy: canBuy, onBuy: onBuy),
);

class _TeamSheet extends StatefulWidget {
  const _TeamSheet({
    required this.game,
    required this.team,
    required this.canBuy,
    required this.onBuy,
  });

  final TeamGame game;
  final int team;
  final bool Function() canBuy;
  final SoloSong? Function() onBuy;

  @override
  State<_TeamSheet> createState() => _TeamSheetState();
}

class _TeamSheetState extends State<_TeamSheet> {
  /// Zuletzt gekaufte Karte
  SoloSong? _bought;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chips = widget.game.chipsOf(widget.team);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          children: [
            Row(
              children: [
                TeamChip(team: widget.team, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.team(widget.team + 1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Semantics(
                  label: l10n.chips(chips),
                  child: ChipCount(
                    chips: chips,
                    color: teamColors[widget.team],
                    size: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 10,
              children: [
                for (final song in widget.game.timelineOf(widget.team))
                  Transform.rotate(
                    angle: cardTilt(song.url),
                    child: SizedBox.square(
                      dimension: 78,
                      child: FittedBox(
                        child: SoloCardFront(
                          song: song,
                          glow: song == _bought
                              ? const Color(0xCC7CF0C0)
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            for (final (amount, text) in [
              ('+1', l10n.ruleName),
              ('−1', l10n.ruleSkip),
              ('−1', l10n.ruleDoubt),
              ('−${TeamGame.cardPrice}', l10n.ruleBuy),
            ])
              _buildRule(amount, text),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: widget.canBuy()
                  ? () => setState(() => _bought = widget.onBuy())
                  : null,
              child: Text(l10n.buyCard(TeamGame.cardPrice)),
            ),
          ],
        ),
      ),
    );
  }

  /// Was ein Chip bringt oder kostet.
  Widget _buildRule(String amount, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 36,
          child: Text(
            amount,
            style: TextStyle(
              color: teamColors[widget.team],
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ],
    ),
  );
}
