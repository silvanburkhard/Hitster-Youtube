import 'package:material_ui/material_ui.dart';
import 'package:hitster_youtube/services/database_helper.dart';
import 'package:hitster_youtube/pages/solution_view.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/connection_status.dart';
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
  // Ab dieser Stelle im Song wird pausiert; null = nie
  Duration? _pauseAt;

  YoutubePlayerController? _controller;
  late bool _wantsToPlay = _settings.autoPlay;
  bool _isPlaying = false;
  bool _isLoading = true;
  bool _isRevealed = false;
  bool _isInvalidCode = false;
  String? _scannedLink;
  String? _youtubeUrl;
  Map<String, dynamic>? _song;
  String? _error;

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
    isOffline.addListener(_retryWhenOnline);
  }

  @override
  void dispose() {
    isOffline.removeListener(_retryWhenOnline);
    _controller?.close();
    super.dispose();
  }

  Future<void> _loadSong() async {
    _controller?.close();
    setState(() {
      _controller = null;
      _error = null;
      _isPlaying = false;
      _isLoading = true;
    });

    try {
      final song = await DatabaseHelper.instance.getSongByHitsterUrl(
        _scannedLink!,
      );
      if (!mounted) return;

      final url = song?['URL'] as String?;
      if (url == null) {
        setState(() => _isInvalidCode = true);
        return;
      }
      _song = song;
      _youtubeUrl = url;

      final videoId = Uri.parse(url).queryParameters['v'];
      if (videoId == null) {
        _showError('Der YouTube-Link dieser Karte ist ungültig.');
        return;
      }

      final controller = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: _settings.autoPlay,
        params: const YoutubePlayerParams(
          enableCaption: false,
          interfaceLanguage: 'de',
          strictRelatedVideos: true,
        ),
        onLoadError: (error) async {
          debugPrint('YouTube-Player lädt nicht: $error');
          await checkConnection();
          _showError(
            isOffline.value
                ? 'Du bist nicht mit dem Internet verbunden. Der Song lädt von selbst, sobald die Verbindung wieder da ist.'
                : 'Der YouTube-Player konnte nicht geladen werden.',
          );
        },
      );
      controller.stream.listen((value) {
        if (!mounted) return;
        setState(() {
          _isPlaying = value.playerState == PlayerState.playing;
          _isLoading =
              !value.isAutoplayBlocked &&
              (_wantsToPlay || !value.isReady) &&
              const {
                PlayerState.unknown,
                PlayerState.unStarted,
                PlayerState.buffering,
              }.contains(value.playerState);
        });
        if (!value.hasError || _error != null) return;
        debugPrint('YouTube-Fehler bei $videoId: ${value.error}');
        _showError(switch (value.error) {
          YoutubeError.notEmbeddable =>
            'Dieses Video darf nur in YouTube selbst abgespielt werden.',
          YoutubeError.videoNotFound =>
            'Dieses Video gibt es auf YouTube nicht mehr.',
          _ => 'YouTube meldet einen Fehler (${value.error.code}).',
        });
      });
      final limit = Duration(seconds: _settings.playSeconds);
      _pauseAt = limit == Duration.zero ? null : limit;
      controller.videoStateStream.listen((state) {
        final pauseAt = _pauseAt;
        if (pauseAt == null || state.position < pauseAt) return;
        controller.pauseVideo();
        _pauseAt = state.position + limit;
      });
      setState(() => _controller = controller);
    } catch (e) {
      debugPrint('Fehler beim Laden der Karte: $e');
      _showError('Die Karte konnte nicht geladen werden.');
    }
  }

  void _retryWhenOnline() {
    if (!isOffline.value && _error != null) _loadSong();
  }

  void _showError(String message) {
    if (mounted) setState(() => _error = message);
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
            ? _buildErrorContent()
            : (_error != null
                  ? _buildPlaybackErrorContent()
                  : _buildPlayerContent()),
      ),
    );
  }

  Widget _buildErrorContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "UPS, UNBEKANNTER\nQR-CODE!",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Du hast einen QR-Code gescannt, der nicht von einer Hitster-Karte stammt. Versuche es erneut!",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 40),
          _buildNextCardButton(),
        ],
      ),
    );
  }

  Widget _buildPlaybackErrorContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "SONG KONNTE NICHT\nABGESPIELT WERDEN",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _error ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 30),
          OutlinedButton(
            onPressed: _loadSong,
            child: const Text('ERNEUT VERSUCHEN'),
          ),
          if (_youtubeUrl case final url?)
            TextButton(
              onPressed: () => launchUrl(
                Uri.parse(url),
                mode: LaunchMode.externalApplication,
              ),
              child: const Text(
                'In YouTube öffnen',
                style: TextStyle(color: Colors.white),
              ),
            ),
          const SizedBox(height: 20),
          _buildNextCardButton(),
        ],
      ),
    );
  }

  Widget _buildPlayerContent() {
    final controller = _controller;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (controller != null)
          ExcludeSemantics(
            excluding: !_isRevealed,
            child: Center(child: YoutubePlayer(controller: controller)),
          ),
        // Verdeckt Cover und Titel, damit das Video die Lösung nicht verrät.
        if (!_isRevealed)
          DecoratedBox(
            decoration: appBackground,
            child: Center(child: _buildPlayButton()),
          )
        else if (_song case final song?)
          // Füllt den Platz zwischen Kopfzeile und Video
          Align(
            alignment: Alignment.topCenter,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final top = MediaQuery.paddingOf(context).top + kToolbarHeight;
                final videoHeight = constraints.maxWidth * 9 / 16;
                final space =
                    (constraints.maxHeight - videoHeight) / 2 - top - 16;
                return Padding(
                  padding: EdgeInsets.fromLTRB(24, top, 24, 0),
                  child: SizedBox(
                    height: space < 0 ? 0 : space,
                    child: Center(child: SolutionView(song: song)),
                  ),
                );
              },
            ),
          ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 64),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_settings.showSolutionButton) ...[
                  TextButton(
                    onPressed: () => setState(() {
                      _isRevealed = !_isRevealed;
                      // Nach der Auflösung darf der Song ganz laufen
                      _pauseAt = null;
                    }),
                    child: Text(
                      _isRevealed ? 'Lösung verbergen' : 'Lösung zeigen',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                _buildNextCardButton(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayButton() {
    return Semantics(
      button: true,
      label: _isPlaying ? 'Pause' : 'Abspielen',
      child: GestureDetector(
        onTap: () {
          if (_isPlaying) {
            _controller?.pauseVideo();
          } else {
            _wantsToPlay = true;
            _controller?.playVideo();
          }
        },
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
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 100,
                    color: Colors.white,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildNextCardButton() {
    return ElevatedButton(
      onPressed: () => Navigator.pop(context),
      child: const Text('NÄCHSTE KARTE'),
    );
  }
}
