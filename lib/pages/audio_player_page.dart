import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/services/database_helper.dart';
import 'package:hitster_youtube/pages/appear.dart';
import 'package:hitster_youtube/pages/playback_icon.dart';
import 'package:hitster_youtube/pages/remaining_time_bar.dart';
import 'package:hitster_youtube/pages/solution_view.dart';
import 'package:hitster_youtube/pages/wikipedia_button.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/connection_status.dart';
import 'package:hitster_youtube/services/song_playback.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player/youtube_player.dart';

class AudioPlayerPage extends StatefulWidget {
  const AudioPlayerPage({super.key});

  @override
  State<AudioPlayerPage> createState() => _AudioPlayerPageState();
}

class _AudioPlayerPageState extends State<AudioPlayerPage> {
  final _settings = AppSettings.instance;
  late final _playback = SongPlayback(
    autoPlay: _settings.autoPlay,
    playSeconds: _settings.playSeconds,
  );
  bool _isRevealed = false;
  bool _hasError = false;
  bool _isInvalidCode = false;
  String? _scannedLink;
  String? _youtubeUrl;
  Map<String, dynamic>? _song;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scannedLink != null) return;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      _scannedLink = args;
      _loadSong();
    } else {
      _isInvalidCode = true;
    }
  }

  @override
  void initState() {
    super.initState();
    _playback.addListener(_onPlayback);
    isOffline.addListener(_retryWhenOnline);
  }

  @override
  void dispose() {
    isOffline.removeListener(_retryWhenOnline);
    _playback.dispose();
    super.dispose();
  }

  // didChangeDependencies lädt schon vor dem ersten Bild
  void _onPlayback() {
    final hasError = _playback.error != null;
    if (hasError && !_hasError) haptic(HapticFeedback.errorNotification);
    _hasError = hasError;
    if (mounted) setState(() {});
  }

  Future<void> _loadSong() async {
    _playback.close();
    try {
      final song = await DatabaseHelper.instance.getSongByHitsterUrl(
        _scannedLink!,
      );
      if (!mounted) return;

      final url = song?['URL'] as String?;
      if (url == null) {
        haptic(HapticFeedback.errorNotification);
        setState(() => _isInvalidCode = true);
        return;
      }
      _song = song;
      _youtubeUrl = url;
      _playback.open(url);
    } catch (e) {
      debugPrint('Fehler beim Laden der Karte: $e');
      if (!mounted) return;
      _playback.showError(context.l10n.cardLoadFailed);
    }
  }

  void _retryWhenOnline() {
    if (!isOffline.value && _playback.error != null) _loadSong();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 35),
            onPressed: () {
              haptic(HapticFeedback.lightImpact);
              Navigator.pop(context);
            },
          ),
          const SizedBox(width: 15),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: appBackground,
        child: _isInvalidCode
            ? Appear(child: _buildErrorContent())
            : (_playback.error != null
                  ? Appear(child: _buildPlaybackErrorContent())
                  : _buildPlayerContent()),
      ),
    );
  }

  Widget _buildErrorContent() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: sideInset(context, 480, min: 40),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            context.l10n.unknownCodeTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            context.l10n.unknownCodeText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 40),
          _buildNextCardButton(),
        ],
      ),
    );
  }

  Widget _buildPlaybackErrorContent() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: sideInset(context, 480, min: 40),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            context.l10n.playbackFailed,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _playback.error ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 30),
          OutlinedButton(
            onPressed: () {
              haptic(HapticFeedback.lightImpact);
              _loadSong();
            },
            child: Text(context.l10n.tryAgain),
          ),
          if (_youtubeUrl case final url?)
            TextButton(
              onPressed: () => launchUrl(
                Uri.parse(url),
                mode: LaunchMode.externalApplication,
              ),
              child: Text(
                context.l10n.openInYoutube,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          const SizedBox(height: 20),
          _buildNextCardButton(),
        ],
      ),
    );
  }

  Widget _buildPlayerContent() {
    return LayoutBuilder(
      builder: (context, constraints) =>
          _buildPlayerLayout(context, constraints.biggest),
    );
  }

  Widget _buildPlayerLayout(BuildContext context, Size size) {
    final controller = _playback.controller;
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight;
    // Breite Fenster zeigen Video und Lösung nebeneinander
    final isWide = size.width >= 700 && size.width > size.height;
    final isRow = size.width >= 560 && size.height < 700;
    final bottomInset = size.height < 700 ? 20.0 : 64.0;
    final controlsHeight =
        bottomInset + 64 + (_settings.showSolutionButton && !isRow ? 64 : 0);

    final Rect video;
    final Rect solution;
    if (isWide) {
      const gap = 40.0;
      final area = max(0.0, size.height - top - controlsHeight - 16);
      final width = min(min(size.width * 0.55, 1100.0), area * 16 / 9);
      final solutionWidth = min(380.0, size.width - width - gap - 48);
      final left = (size.width - width - gap - solutionWidth) / 2;
      final height = width * 9 / 16;
      video = Rect.fromLTWH(left, top + (area - height) / 2, width, height);
      solution = Rect.fromLTWH(video.right + gap, top, solutionWidth, area);
    } else {
      final height = min(size.width * 9 / 16, size.height * 0.42);
      video = Rect.fromCenter(
        center: size.center(Offset.zero),
        width: height * 16 / 9,
        height: height,
      );
      // Füllt den Platz zwischen Kopfzeile und Video
      solution = Rect.fromLTWH(
        24,
        top,
        size.width - 48,
        max(0, video.top - top - 16),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        if (controller != null)
          Positioned.fromRect(
            rect: video,
            child: ExcludeSemantics(
              excluding: !_isRevealed,
              child: YoutubePlayer(controller: controller),
            ),
          ),
        // Verdeckt Cover und Titel, damit das Video die Lösung nicht verrät.
        // Deckt von Anfang an ganz; nur beim Auflösen wird es durchsichtig.
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          layoutBuilder: (current, previous) => Stack(
            fit: StackFit.expand,
            children: [
              for (final child in [...previous, ?current])
                IgnorePointer(
                  key: child.key,
                  ignoring: child != current,
                  child: child,
                ),
            ],
          ),
          child: _isRevealed
              ? null
              : _buildCover(controller, size.height / 2 - controlsHeight),
        ),
        if (_isRevealed)
          if (_song case final song?)
            Positioned.fromRect(
              rect: solution,
              child: Center(
                child: Appear(child: SolutionView(song: song)),
              ),
            ),
        if (_isRevealed)
          if (_song case final song?)
            // Direkt unter dem Video, über den Knöpfen
            Positioned(
              top: min(video.bottom + 8, size.height - controlsHeight - 48),
              left: isWide ? video.left : 24,
              width: isWide ? video.width : size.width - 48,
              child: Center(
                child: Appear(child: WikipediaButton(song: song)),
              ),
            ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Flex(
              direction: isRow ? Axis.horizontal : Axis.vertical,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_settings.showSolutionButton) ...[
                  TextButton(
                    onPressed: () => setState(() {
                      haptic(HapticFeedback.mediumImpact);
                      _isRevealed = !_isRevealed;
                      // Nach der Auflösung darf der Song ganz laufen
                      _playback.pauseAt = null;
                    }),
                    child: Text(
                      _isRevealed
                          ? context.l10n.hideSolution
                          : context.l10n.showSolution,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  const SizedBox.square(dimension: 16),
                ],
                _buildNextCardButton(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// [space] ist der Platz von der Mitte bis zu den Knöpfen unten.
  Widget _buildCover(YoutubePlayerController? controller, double space) {
    final showsTime =
        controller != null &&
        _playback.pauseAt != null &&
        _settings.showRemainingTime;
    // In niedrigen Fenstern schrumpfen Knopf und Restzeit
    final scale = (space / (_settings.showRemainingTime ? 172 : 108)).clamp(
      0.4,
      1.0,
    );
    return DecoratedBox(
      decoration: appBackground,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Im Browser fängt das Video sonst alle Klicks auf die Abdeckung ab
          if (kIsWeb) HtmlElementView.fromTagName(tagName: 'div'),
          Transform.scale(
            scale: scale,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Appear(child: _buildPlayButton()),
                if (showsTime)
                  // Unter dem Knopf, ohne ihn aus der Mitte zu schieben
                  Transform.translate(
                    offset: const Offset(0, 148),
                    child: _buildRemainingTime(controller),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemainingTime(YoutubePlayerController controller) {
    final total = Duration(seconds: _settings.playSeconds);
    return StreamBuilder(
      stream: controller.videoStateStream,
      builder: (context, snapshot) => RemainingTimeBar(
        remaining:
            (_playback.pauseAt ?? total) - (snapshot.data?.position ?? .zero),
        total: total,
        isPlaying: _playback.isPlaying,
      ),
    );
  }

  Widget _buildPlayButton() {
    return Semantics(
      button: true,
      label: _playback.isPlaying ? context.l10n.pause : context.l10n.play,
      child: ClickArea(
        onTap: _playback.toggle,
        child: Container(
          width: 200,
          height: 200,
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withAlpha(102), width: 6),
          ),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 8),
            ),
            child: PlaybackIcon(
              playback: _playback,
              size: 100,
              play: Icons.play_arrow,
              pause: Icons.pause,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNextCardButton() {
    return ElevatedButton(
      onPressed: () {
        haptic(HapticFeedback.lightImpact);
        Navigator.pop(context);
      },
      child: Text(context.l10n.nextCard),
    );
  }
}
