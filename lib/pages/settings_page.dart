import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hitster_youtube/pages/appear.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

const _rowPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 4);
const _titleStyle = TextStyle(
  color: Colors.white,
  fontSize: 16,
  fontWeight: FontWeight.w600,
);
const _subtitleStyle = TextStyle(color: Colors.white70, fontSize: 14);

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _settings = AppSettings.instance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          l10n.settings,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: appBackground,
        child: SafeArea(
          bottom: false,
          child: Appear(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                sideInset(context, 640, min: 16),
                0,
                sideInset(context, 640, min: 16),
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                _section(l10n.sectionPlayback, [
                  _switch(
                    Icons.play_circle_outline_rounded,
                    l10n.autoPlay,
                    l10n.autoPlayText,
                    _settings.autoPlay,
                    (value) => _settings.autoPlay = value,
                  ),
                  _SettingsDropdown(
                    icon: Icons.timer_outlined,
                    title: l10n.playSeconds,
                    subtitle: l10n.playSecondsText,
                    options: {
                      for (final seconds in const [15, 30, 60])
                        seconds: l10n.seconds(seconds),
                      0: l10n.fullSong,
                    },
                    selected: _settings.playSeconds,
                    onSelected: (value) =>
                        setState(() => _settings.playSeconds = value),
                  ),
                  // Ohne Zeitlimit gibt es keine Restzeit
                  if (_settings.playSeconds > 0)
                    _switch(
                      Icons.hourglass_bottom_rounded,
                      l10n.remainingTime,
                      l10n.remainingTimeText,
                      _settings.showRemainingTime,
                      (value) => _settings.showRemainingTime = value,
                    ),
                  // Unter iOS wählt man die Ausgabe im Kontrollzentrum
                  if (defaultTargetPlatform == TargetPlatform.android)
                    ListTile(
                      contentPadding: _rowPadding,
                      leading: const Icon(
                        Icons.speaker_group_outlined,
                        color: Colors.white,
                      ),
                      title: Text(l10n.audioOutput, style: _titleStyle),
                      subtitle: Text(
                        l10n.audioOutputText,
                        style: _subtitleStyle,
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white70,
                      ),
                      onTap: () {
                        haptic(HapticFeedback.lightImpact);
                        const MethodChannel(
                          'hitster_youtube/audio_output',
                        ).invokeMethod<void>('show');
                      },
                    ),
                ]),
                _section(l10n.sectionScanning, [
                  _switch(
                    Icons.visibility_outlined,
                    l10n.offerSolution,
                    l10n.offerSolutionText,
                    _settings.showSolutionButton,
                    (value) => _settings.showSolutionButton = value,
                  ),
                  _switch(
                    Icons.vibration_rounded,
                    l10n.vibrateOnScan,
                    l10n.vibrateOnScanText,
                    _settings.vibrateOnScan,
                    (value) => _settings.vibrateOnScan = value,
                  ),
                ]),
                _section(l10n.sectionGeneral, [
                  _SettingsDropdown(
                    icon: Icons.language_rounded,
                    title: l10n.language,
                    subtitle: l10n.languageText,
                    // Sprachnamen bleiben immer in der eigenen Sprache
                    options: {
                      '': l10n.languageAuto,
                      'de': 'Deutsch',
                      'en': 'English',
                    },
                    selected: _settings.language,
                    onSelected: (value) =>
                        setState(() => _settings.language = value),
                  ),
                  _switch(
                    Icons.touch_app_outlined,
                    l10n.haptics,
                    l10n.hapticsText,
                    _settings.haptics,
                    (value) => _settings.haptics = value,
                  ),
                  _switch(
                    Icons.light_mode_outlined,
                    l10n.keepScreenOn,
                    l10n.keepScreenOnText,
                    _settings.keepScreenOn,
                    (value) {
                      _settings.keepScreenOn = value;
                      WakelockPlus.toggle(enable: value);
                    },
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Überschrift mit einer Karte, deren Zeilen feine Linien trennen.
  Widget _section(String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
          child: Semantics(
            container: true,
            header: true,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Material(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      // Beginnt erst beim Text, nicht unter dem Symbol
                      indent: 60,
                      color: Colors.white12,
                    ),
                  row,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _switch(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> save,
  ) {
    return SwitchListTile(
      contentPadding: _rowPadding,
      secondary: Icon(icon, color: Colors.white),
      title: Text(title, style: _titleStyle),
      subtitle: Text(subtitle, style: _subtitleStyle),
      value: value,
      onChanged: (value) {
        setState(() => save(value));
        haptic(HapticFeedback.selectionClick);
      },
    );
  }
}

/// Zeile, die den gewählten Wert zeigt und beim Tippen ein Menü aufklappt.
class _SettingsDropdown<T> extends StatefulWidget {
  const _SettingsDropdown({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  State<_SettingsDropdown<T>> createState() => _SettingsDropdownState<T>();
}

class _SettingsDropdownState<T> extends State<_SettingsDropdown<T>> {
  final _menu = GlobalKey<PopupMenuButtonState<T>>();

  @override
  Widget build(BuildContext context) {
    final label = widget.options[widget.selected] ?? '';
    return MergeSemantics(
      child: Semantics(
        value: label,
        child: ListTile(
          contentPadding: _rowPadding,
          leading: Icon(widget.icon, color: Colors.white),
          title: Text(widget.title, style: _titleStyle),
          subtitle: Text(widget.subtitle, style: _subtitleStyle),
          // Die ganze Zeile öffnet das Menü, nicht nur der Wert rechts
          onTap: () => _menu.currentState?.showButtonMenu(),
          trailing: ExcludeSemantics(child: _buildMenu(label)),
        ),
      ),
    );
  }

  Widget _buildMenu(String label) {
    return PopupMenuButton<T>(
      key: _menu,
      tooltip: '',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      color: const Color(0xFF3A1F4F),
      elevation: 12,
      constraints: const BoxConstraints(minWidth: 190),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.white24),
      ),
      borderRadius: BorderRadius.circular(12),
      onOpened: () => haptic(HapticFeedback.lightImpact),
      onSelected: (value) {
        haptic(HapticFeedback.selectionClick);
        widget.onSelected(value);
      },
      itemBuilder: (context) => [
        for (final MapEntry(key: value, value: text) in widget.options.entries)
          PopupMenuItem(
            value: value,
            child: Semantics(
              selected: value == widget.selected,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: value == widget.selected
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (value == widget.selected)
                    const Icon(Icons.check_rounded, color: Colors.white),
                ],
              ),
            ),
          ),
      ],
      child: Container(
        constraints: const BoxConstraints(maxWidth: 148, minHeight: 40),
        padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.arrow_drop_down_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
