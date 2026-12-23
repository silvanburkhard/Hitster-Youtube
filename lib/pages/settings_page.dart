import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _settings = AppSettings.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Einstellungen',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: appBackground,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              _card([
                _switch(
                  'Automatisch abspielen',
                  'Der Song startet gleich nach dem Scannen.',
                  _settings.autoPlay,
                  (value) => _settings.autoPlay = value,
                ),
                _playSeconds(),
                // Unter iOS wählt man die Ausgabe im Kontrollzentrum
                if (defaultTargetPlatform == TargetPlatform.android)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 4,
                    ),
                    title: const Text(
                      'Audioausgabe',
                      style: TextStyle(color: Colors.white),
                    ),
                    subtitle: const Text(
                      'Lautsprecher, Kopfhörer oder Bluetooth-Gerät wählen.',
                      style: TextStyle(color: Colors.white70),
                    ),
                    trailing: const Icon(
                      Icons.speaker_group_outlined,
                      color: Colors.white,
                    ),
                    onTap: () => const MethodChannel(
                      'hitster_youtube/audio_output',
                    ).invokeMethod<void>('show'),
                  ),
              ]),
              const SizedBox(height: 16),
              _card([
                _switch(
                  '«Lösung zeigen» anbieten',
                  'Zeigt Jahr, Titel, Interpret und Cover auf Knopfdruck.',
                  _settings.showSolutionButton,
                  (value) => _settings.showSolutionButton = value,
                ),
                _switch(
                  'Display immer anlassen',
                  'Auch beim Scannen und zwischen den Songs.',
                  _settings.keepScreenOn,
                  (value) {
                    _settings.keepScreenOn = value;
                    WakelockPlus.toggle(enable: value);
                  },
                ),
                _switch(
                  'Beim Scannen vibrieren',
                  'Kurze Vibration, sobald ein Code erkannt wird.',
                  _settings.vibrateOnScan,
                  (value) => _settings.vibrateOnScan = value,
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Material(
      color: Colors.white.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(children: children),
      ),
    );
  }

  Widget _switch(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> save,
  ) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white70)),
      value: value,
      onChanged: (value) => setState(() => save(value)),
    );
  }

  Widget _playSeconds() {
    return Semantics(
      container: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Spielzeit pro Song',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const Text(
              'Danach pausiert der Song. Mit Play läuft er weiter.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),
            SegmentedButton<int>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                foregroundColor: Colors.white,
                selectedForegroundColor: Colors.white,
                selectedBackgroundColor: accentColor,
                side: const BorderSide(color: Colors.white38),
              ),
              segments: const [
                ButtonSegment(value: 15, label: Text('15 s')),
                ButtonSegment(value: 30, label: Text('30 s')),
                ButtonSegment(value: 60, label: Text('60 s')),
                ButtonSegment(value: 0, label: Text('Ganz')),
              ],
              selected: {_settings.playSeconds},
              onSelectionChanged: (selection) =>
                  setState(() => _settings.playSeconds = selection.single),
            ),
          ],
        ),
      ),
    );
  }
}
