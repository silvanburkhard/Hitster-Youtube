import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/pages/appear.dart';
import 'package:hitster_youtube/pages/solo_card.dart';
import 'package:hitster_youtube/pages/solo_editions_page.dart';
import 'package:hitster_youtube/pages/song_list_page.dart';
import 'package:hitster_youtube/services/database_helper.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:url_launcher/url_launcher.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  void _openSongLists(BuildContext context) {
    haptic(HapticFeedback.lightImpact);
    DatabaseHelper.instance.loadSongCounts();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => SoloEditionsPage(
          songCounts: DatabaseHelper.instance.songCounts,
          onOpen: (edition) => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => SongListPage(pack: edition),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        // 15px Abstand zum Rand
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 15),
          child: IconButton(
            tooltip: context.l10n.help,
            icon: const Icon(Icons.help_outline, color: Colors.white, size: 35),
            onPressed: () {
              haptic(HapticFeedback.lightImpact);
              launchUrl(Uri.parse(context.l10n.faqUrl));
            },
          ),
        ),
        actions: [
          IconButton(
            tooltip: context.l10n.settings,
            icon: const Icon(
              Icons.settings_outlined,
              color: Colors.white,
              size: 35,
            ),
            onPressed: () {
              haptic(HapticFeedback.lightImpact);
              Navigator.pushNamed(context, '/settings_page');
            },
          ),
          const SizedBox(width: 15),
        ],
      ),

      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: appBackground,
        child: Stack(
          alignment: Alignment.center,
          children: [
            //
            // BACKGROUND GLOW EFFECTS
            //
            Positioned(
              top: 120,
              right: -60,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: 60,
              left: -50,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            //
            // MAIN CONTENT
            //
            // Scrollt nur, wenn das Fenster niedriger ist als der Inhalt
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: max(constraints.maxHeight, 730),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),

                      Appear(
                        delay: 0,
                        child: Text(
                          context.l10n.homeIntro,
                          style: const TextStyle(
                            height: 1.2,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // HITSTER LOGO STYLE (Dynamische Größe)
                      Appear(
                        delay: 60,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'HITSTER',
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 92,
                                fontWeight: FontWeight.w900,
                                color: accentColor,
                                letterSpacing: -1.5,
                                shadows: [
                                  Shadow(
                                    blurRadius: 18,
                                    color: accentColor.withValues(alpha: 0.5),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      Appear(
                        delay: 120,
                        child: Text(
                          context.l10n.homeSubtitle,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Color(0xFFDBE2EB),
                          ),
                        ),
                      ),

                      // Schrumpft auf kleinen Displays
                      const Flexible(child: SizedBox(height: 80)),

                      Appear(
                        delay: 180,
                        child: ElevatedButton(
                          onPressed: () {
                            haptic(HapticFeedback.lightImpact);
                            Navigator.pushNamed(
                              context,
                              '/qr_code_scanner_page',
                            );
                          },
                          child: Text(context.l10n.startGame),
                        ),
                      ),

                      const SizedBox(height: 12),

                      _ModeButton(
                        delay: 240,
                        route: '/solo_start_page',
                        icon: const CustomPaint(
                          size: Size.square(34),
                          painter: SoloLogoPainter(),
                        ),
                        label: context.l10n.singlePlayer,
                      ),

                      const SizedBox(height: 12),

                      _ModeButton(
                        delay: 300,
                        route: '/team_start_page',
                        icon: const Icon(Icons.groups_rounded, size: 34),
                        label: context.l10n.teamPlay,
                      ),

                      const SizedBox(height: 12),

                      _ModeButton(
                        delay: 360,
                        route: '/stack_start_page',
                        icon: const Icon(Icons.qr_code_2_rounded, size: 34),
                        label: context.l10n.cardStack,
                      ),

                      const SizedBox(height: 12),

                      Appear(
                        delay: 420,
                        child: OutlinedButton(
                          onPressed: () {
                            haptic(HapticFeedback.lightImpact);
                            launchUrl(Uri.parse(context.l10n.rulesUrl));
                          },
                          child: Text(context.l10n.readRules),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Bewusst kleiner als die Knöpfe zum Spielen
                      Appear(
                        delay: 480,
                        child: TextButton.icon(
                          onPressed: () => _openSongLists(context),
                          icon: const Icon(Icons.queue_music),
                          label: Text(context.l10n.browseSongs),
                        ),
                      ),

                      const Flexible(child: SizedBox(height: 60)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Weisser Knopf zu einem Spiel ohne gedruckte Karten.
class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.delay,
    required this.route,
    required this.icon,
    required this.label,
  });

  final int delay;
  final String route;
  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) => Appear(
    delay: delay,
    child: ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2E1A47),
      ),
      onPressed: () {
        haptic(HapticFeedback.lightImpact);
        Navigator.pushNamed(context, route);
      },
      icon: icon,
      label: Text(label),
    ),
  );
}
