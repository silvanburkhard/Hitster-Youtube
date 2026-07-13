import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        // Symmetrie links: 15px Abstand zum Rand
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 15),
          child: IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white, size: 35),
            onPressed: () =>
                launchUrl(Uri.parse('https://hitstergame.com/de-de/faq/')),
          ),
        ),
        // Symmetrie rechts: 15px Abstand zum Rand
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white, size: 35),
            onPressed: () {},
          ),
          const SizedBox(width: 15),
        ],
      ),

      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6CD6FB), Color(0xFF6F51D2)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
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
                  color: Colors.white.withValues(alpha: 0.12),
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
                  color: Colors.white.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            //
            // MAIN CONTENT
            //
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 60),

                const Text(
                  "JETZT GEHT'S LOS",
                  style: TextStyle(
                    height: 1.2,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 16),

                // HITSTER LOGO STYLE (Dynamische Größe)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'HITSTER',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 92,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFFF2B6D),
                        letterSpacing: -1.5,
                        shadows: [
                          Shadow(
                            blurRadius: 18,
                            color: Colors.pink.shade200.withValues(alpha: 0.8),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Das Musik-Kartenspiel",
                  style: TextStyle(fontSize: 18, color: Color(0xFFDBE2EB)),
                ),

                const SizedBox(height: 110),

                // READ RULES BUTTON
                SizedBox(
                  width: 260,
                  height: 55,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white, width: 3),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      launchUrl(
                        Uri.parse('https://hitstergame.com/de-de/spielregeln/'),
                      );
                    },
                    child: const Text(
                      "LIES DIE SPIELREGELN",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  "ODER",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 30),

                // START GAME BUTTON
                SizedBox(
                  width: 260,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: const StadiumBorder(),
                      elevation: 5,
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, '/qr_code_scanner_page');
                    },
                    child: const Text(
                      "STARTE EIN SPIEL",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 60),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
