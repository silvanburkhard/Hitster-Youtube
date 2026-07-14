import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hitster_youtube/services/database_helper.dart';
import 'package:hitster_youtube/main.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlayerPage extends StatefulWidget {
  const AudioPlayerPage({super.key});

  @override
  State<AudioPlayerPage> createState() => _AudioPlayerPageState();
}

class _AudioPlayerPageState extends State<AudioPlayerPage> {
  final YoutubeExplode _yt = YoutubeExplode();
  StreamSubscription? _playingSub;

  bool _isLoading = false;
  bool _isPlaying = false;
  bool _isInvalidCode = false;
  String? _scannedLink;
  String? _resolvedYouTubeUrl;
  String? _audioError;

  static const _clients = [
    YoutubeApiClient.androidVr,
    YoutubeApiClient.safari,
    YoutubeApiClient.tv,
  ];

  static const _networkTimeout = Duration(seconds: 12);
  static final Map<String, String> _audioUrlCache = {};

  @override
  void initState() {
    super.initState();

    _playingSub = audioHandler.player.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scannedLink == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String) {
        _scannedLink = args;
        _loadAudioFromScannedLink();
      } else {
        _isInvalidCode = true;
      }
    }
  }

  @override
  void dispose() {
    _yt.close();
    _playingSub?.cancel();
    // Musik stoppen, sobald die Page verlassen wird - schliesst auch die
    // Notification. Der audioHandler selbst bleibt am Leben (App-Singleton),
    // nur die aktuelle Wiedergabe wird beendet.
    audioHandler.stop();
    super.dispose();
  }

  Future<String?> _getYouTubeUrlFromDatabase(String scannedLink) async {
    final song = await DatabaseHelper.instance.getSongByHitsterUrl(scannedLink);
    if (song == null) return null;
    return song['URL'] as String?;
  }

  String? _extractVideoId(String url) {
    final patterns = [
      RegExp(r'(?:v=|\/)([0-9A-Za-z_-]{11})(?:[?&#]|$)'),
      RegExp(r'^([0-9A-Za-z_-]{11})$'),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(url.trim());
      if (match != null) return match.group(1);
    }
    return null;
  }

  Future<String?> _getAudioStreamUrl(String youtubeUrl) async {
    final cached = _audioUrlCache[youtubeUrl];
    if (cached != null) return cached;

    final videoId = _extractVideoId(youtubeUrl);
    if (videoId == null) {
      debugPrint('Konnte keine Video-ID aus "$youtubeUrl" extrahieren');
      return null;
    }

    for (final client in _clients) {
      try {
        final manifest = await _yt.videos.streamsClient
            .getManifest(videoId, ytClients: [client])
            .timeout(_networkTimeout);

        if (manifest.audioOnly.isEmpty) continue;

        final best = manifest.audioOnly.withHighestBitrate();
        final url = best.url.toString();
        _audioUrlCache[youtubeUrl] = url;
        return url;
      } catch (e) {
        debugPrint("Client $client fehlgeschlagen: $e");
        continue;
      }
    }
    return null;
  }

  Future<void> _loadAudioFromScannedLink() async {
    if (_scannedLink == null) return;
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _isInvalidCode = false;
      _audioError = null;
    });

    try {
      final youtubeUrl = await _getYouTubeUrlFromDatabase(_scannedLink!);

      if (youtubeUrl == null) {
        if (!mounted) return;
        setState(() {
          _isInvalidCode = true;
        });
        return;
      }

      _resolvedYouTubeUrl = youtubeUrl;

      final audioUrl = await _getAudioStreamUrl(youtubeUrl);

      if (audioUrl == null) {
        throw Exception(
          "Keine Audioquelle gefunden (alle Clients fehlgeschlagen)",
        );
      }

      if (!mounted) return;
      await audioHandler.loadAudioSource(
        Uri.parse(audioUrl),
        title: 'Hitster Youtube',
        artUri: Uri.parse(
          'https://play-lh.googleusercontent.com/3X0Pjum2TQaWbezw18MIIC9vTNmJpgxF-p2-Nmi1_UObHoqW3AK-sdeo8KFuEMqWTQ3wmvLh5DSkUwD6Or-nHg=w480-h960',
        ),
      );

      if (!mounted) return;
      audioHandler.play();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _audioError = 'Fehler beim Laden des Audios: $e';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fehler beim Laden des Audios: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handlePlayPause() async {
    if (_isInvalidCode || _resolvedYouTubeUrl == null) return;

    if (_isPlaying) {
      await audioHandler.pause();
    } else {
      if (audioHandler.player.audioSource != null) {
        audioHandler.play();
      } else {
        _loadAudioFromScannedLink();
      }
    }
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
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2E1A47), Color(0xFF7A2A7A), Color(0xFF3F3B8B)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: _isInvalidCode
                    ? _buildErrorContent()
                    : (_audioError != null
                          ? _buildAudioErrorContent()
                          : _buildPlayerContent()),
              ),
            ],
          ),
        ),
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

  Widget _buildAudioErrorContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "AUDIO KONNTE NICHT\nGELADEN WERDEN",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _audioError ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E63),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            onPressed: _loadAudioFromScannedLink,
            child: const Text(
              'ERNEUT VERSUCHEN',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildNextCardButton(),
        ],
      ),
    );
  }

  Widget _buildPlayerContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSpeakerButton(),
        const SizedBox(height: 80),
        _buildNextCardButton(),
      ],
    );
  }

  Widget _buildSpeakerButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _handlePlayPause,
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withAlpha(102), width: 6),
        ),
        child: Center(
          child: Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 8),
            ),
            child: Center(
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
      ),
    );
  }

  Widget _buildNextCardButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(35),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE91E63),
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 40),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(35),
          ),
        ),
        onPressed: () {
          Navigator.pop(context);
        },
        child: const Text(
          'NÄCHSTE KARTE',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildDebugContainer() {
    return Container(
      width: double.infinity,
      color: Colors.black54,
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "DEBUG INFO",
            style: TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
          ),
          Text(
            "Scanned: ${_scannedLink ?? 'None'}",
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          Text(
            "Url: ${_resolvedYouTubeUrl ?? 'None'}",
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
