import 'package:flutter/foundation.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/services/connection_status.dart';
import 'package:youtube_player/youtube_player.dart';

/// Spielt einen Song über den YouTube-Player und pausiert nach der
/// eingestellten Spielzeit. Das Video selbst zeigt die jeweilige Seite an.
class SongPlayback extends ChangeNotifier {
  SongPlayback({
    required this.autoPlay,
    required int playSeconds,
    this.isAlwaysCovered = false,
    this.onEnded,
  }) : limit = Duration(seconds: playSeconds);

  final bool autoPlay;

  /// Das Video ist nie zu sehen. Im Browser würde es sonst alle Klicks auf
  /// das abfangen, was darüber liegt.
  final bool isAlwaysCovered;

  /// Der Song ist bis zum Schluss gelaufen.
  final VoidCallback? onEnded;

  /// Spielzeit bis zur Pause; null Sekunden = ganzer Song.
  final Duration limit;

  YoutubePlayerController? controller;
  bool isPlaying = false;
  bool isLoading = true;
  String? error;

  /// true, wenn YouTube genau dieses Video nicht abspielt.
  bool isVideoBroken = false;

  /// Ab dieser Stelle im Song wird pausiert; null = nie
  Duration? pauseAt;

  /// Anteil des Songs, der schon gelaufen ist (0 bis 1); null vor dem Start.
  final progress = ValueNotifier<double?>(null);

  late bool _wantsToPlay = autoPlay;
  bool _isDisposed = false;
  bool _hasEnded = false;

  void open(String url) {
    close();
    _wantsToPlay = autoPlay;
    final videoId = Uri.parse(url).queryParameters['v'];
    if (videoId == null) {
      isVideoBroken = true;
      showError(currentL10n.invalidLink);
      return;
    }

    late final YoutubePlayerController opened;
    bool isCurrent() => !_isDisposed && identical(controller, opened);
    opened = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: autoPlay,
      params: YoutubePlayerParams(
        enableCaption: false,
        interfaceLanguage: currentL10n.localeName,
        strictRelatedVideos: true,
        pointerEvents: kIsWeb && isAlwaysCovered
            ? PointerEvents.none
            : PointerEvents.initial,
      ),
      onLoadError: (error) async {
        debugPrint('YouTube-Player lädt nicht: $error');
        await checkConnection();
        if (!isCurrent()) return;
        showError(
          isOffline.value
              ? currentL10n.offlineSong
              : currentL10n.playerLoadFailed,
        );
      },
    );
    opened.stream.listen((value) {
      if (!isCurrent()) return;
      isPlaying = value.playerState == PlayerState.playing;
      isLoading =
          !value.isAutoplayBlocked &&
          (_wantsToPlay || !value.isReady) &&
          const {
            PlayerState.unknown,
            PlayerState.unStarted,
            PlayerState.buffering,
          }.contains(value.playerState);
      if (value.hasError && error == null) {
        debugPrint('YouTube-Fehler bei $videoId: ${value.error}');
        isVideoBroken = true;
        error = switch (value.error) {
          YoutubeError.notEmbeddable => currentL10n.notEmbeddable,
          YoutubeError.videoNotFound => currentL10n.videoNotFound,
          _ => currentL10n.youtubeError(value.error.code),
        };
      }
      notifyListeners();
      // Der Player meldet denselben Zustand auch mehrmals
      final hasEnded = value.playerState == PlayerState.ended;
      if (hasEnded && !_hasEnded) onEnded?.call();
      _hasEnded = hasEnded;
    });
    pauseAt = limit == Duration.zero ? null : limit;
    opened.videoStateStream.listen((state) {
      if (!isCurrent()) return;
      final seconds = state.position.inMilliseconds / 1000;
      if (seconds > 0 && opened.duration > 0) {
        progress.value = (seconds / opened.duration).clamp(0.0, 1.0);
      }
      final stop = pauseAt;
      if (stop == null || state.position < stop) return;
      opened.pauseVideo();
      // Die Spielzeit ist um
      haptic(HapticFeedback.mediumImpact);
      pauseAt = state.position + limit;
    });
    controller = opened;
    notifyListeners();
  }

  void toggle() {
    haptic(HapticFeedback.lightImpact);
    if (isPlaying) {
      controller?.pauseVideo();
    } else {
      _wantsToPlay = true;
      controller?.playVideo();
    }
  }

  void showError(String message) {
    if (_isDisposed) return;
    error = message;
    notifyListeners();
  }

  /// Beendet den Song und setzt alles für den nächsten zurück.
  void close() {
    controller?.close();
    controller = null;
    error = null;
    isVideoBroken = false;
    _hasEnded = false;
    isPlaying = false;
    isLoading = true;
    pauseAt = null;
    progress.value = null;
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    close();
    progress.dispose();
    super.dispose();
  }
}
