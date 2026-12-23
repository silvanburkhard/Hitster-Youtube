import 'package:hitster_youtube/services/connection_status.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Liegt über allen anderen Seiten, solange keine Verbindung besteht, und
/// schliesst sich von selbst, sobald sie wieder da ist.
class OfflinePage extends StatefulWidget {
  const OfflinePage({super.key});

  @override
  State<OfflinePage> createState() => _OfflinePageState();
}

class _OfflinePageState extends State<OfflinePage> {
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    isOffline.addListener(_closeWhenOnline);
  }

  @override
  void dispose() {
    isOffline.removeListener(_closeWhenOnline);
    super.dispose();
  }

  void _closeWhenOnline() {
    if (isOffline.value) return;
    Navigator.removeRoute(context, ModalRoute.of(context)!);
  }

  Future<void> _check() async {
    setState(() => _isChecking = true);
    // Kurz warten, damit sichtbar ist, dass wirklich geprüft wurde
    await Future.wait([
      checkConnection(),
      Future<void>.delayed(const Duration(milliseconds: 600)),
    ]);
    if (mounted) setState(() => _isChecking = false);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: appBackground,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 96,
                      color: accentColor,
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'KEINE\nINTERNETVERBINDUNG',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Die Songs kommen von YouTube. Prüfe dein WLAN oder die mobilen Daten. Sobald du wieder verbunden bist, geht es von selbst weiter.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 48),
                    ElevatedButton(
                      onPressed: _isChecking ? null : _check,
                      child: Text(
                        _isChecking ? 'WIRD GEPRÜFT …' : 'ERNEUT PRÜFEN',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
