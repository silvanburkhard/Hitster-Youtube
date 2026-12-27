import 'package:hitster_youtube/pages/appear.dart';
import 'package:hitster_youtube/pages/solo_editions_page.dart';
import 'package:hitster_youtube/pages/solo_pack_tile.dart';
import 'package:hitster_youtube/pages/solo_table.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/database_helper.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Startseite eines Spielmodus: Songpaket wählen und loslegen.
class GameStartView extends StatefulWidget {
  const GameStartView({
    super.key,
    required this.logo,
    required this.title,
    required this.text,
    required this.buttonLabel,
    required this.play,
    this.options,
    this.note,
  });

  final Widget logo;
  final String title;
  final String text;
  final String buttonLabel;

  /// Startet das Spiel und endet erst, wenn es vorbei ist.
  final Future<void> Function(List<SoloSong> songs, SoloPack pack) play;

  /// Einstellungen des Modus unter der Paketauswahl
  final Widget? options;

  /// Zusatz neben der Songzahl
  final String Function(SoloPack pack)? note;

  @override
  State<GameStartView> createState() => _GameStartViewState();
}

class _GameStartViewState extends State<GameStartView> {
  SoloPack _pack = SoloPack.all;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    DatabaseHelper.instance.loadSoloCounts();
  }

  Future<void> _start() async {
    haptic(HapticFeedback.mediumImpact);
    setState(() => _isLoading = true);
    try {
      final songs = await DatabaseHelper.instance.getSoloSongs(_pack);
      if (!mounted) return;
      await widget.play(songs, _pack);
    } catch (e) {
      debugPrint('Fehler beim Laden der Songs: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.songsLoadFailed)));
    }
    // Nach der Partie den neuen Rekord anzeigen
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _chooseEdition() async {
    haptic(HapticFeedback.lightImpact);
    final pack = await Navigator.push(
      context,
      MaterialPageRoute<SoloPack>(
        builder: (_) => SoloEditionsPage(
          selected: _pack,
          songCounts: DatabaseHelper.instance.soloCounts,
        ),
      ),
    );
    if (pack != null && mounted) setState(() => _pack = pack);
  }

  /// Führt zu allen Versionen und zeigt die dort gewählte an.
  Widget _buildEditionsButton() {
    final isChosen = _pack.country != null;
    return OutlinedButton.icon(
      onPressed: _chooseEdition,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        backgroundColor: isChosen ? Colors.white : null,
        foregroundColor: isChosen ? const Color(0xFF2E1A47) : Colors.white,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
      icon: Icon(isChosen ? Icons.check : Icons.grid_view_rounded),
      label: Text(
        isChosen
            ? _pack.fullName(context.l10n)
            : context.l10n.allEditions(SoloPack.editions.length),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 700;
    // Auf dem Handy bleiben die Einstellungen so ohne Scrollen sichtbar
    final isCompact = widget.options != null;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const SoloTable(),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Appear(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: sideInset(context, 760),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                widget.logo,
                                const SizedBox(width: 12),
                                Flexible(
                                  child: FittedBox(
                                    child: Text(
                                      widget.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 42,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              widget.text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 24),
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              crossAxisCount: isWide || isCompact ? 3 : 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 14,
                              // In niedrigen Fenstern flacher, damit alles Platz hat
                              childAspectRatio: switch (isWide) {
                                true => size.height < 760 ? 1.9 : 1.5,
                                false => isCompact ? 1.1 : 1.5,
                              },
                              children: [
                                for (final pack in SoloPack.featured)
                                  SoloPackTile(
                                    pack: pack,
                                    isSelected: pack == _pack,
                                    onTap: () => setState(() => _pack = pack),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildEditionsButton(),
                            if (widget.options case final options?) ...[
                              const SizedBox(height: 14),
                              options,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ValueListenableBuilder(
                  valueListenable: DatabaseHelper.instance.soloCounts,
                  builder: (context, counts, _) => Text(
                    [
                      if (counts[_pack.id] case final count?)
                        context.l10n.songCount(count),
                      ?widget.note?.call(_pack),
                    ].join('  ·  '),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _start,
                    child: Text(widget.buttonLabel),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
