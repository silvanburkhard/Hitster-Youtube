import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class HitsterAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer player = AudioPlayer();

  HitsterAudioHandler() {
    player.playbackEventStream.listen(_broadcastState);

    player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        stop();
      }
    });
  }

  Future<void> loadAudioSource(
    Uri uri, {
    required String title,
    Uri? artUri,
  }) async {
    mediaItem.add(
      MediaItem(
        id: uri.toString(),
        title: title,
        artUri: artUri,
        playable: true,
        isLive: true,
      ),
    );
    await player.setAudioSource(AudioSource.uri(uri));
  }

  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> stop() async {
    await player.stop();
    await super.stop();
  }

  // Wird aufgerufen, wenn der User die App aus der Übersicht der letzten
  // Apps (Recents) wegwischt. Ohne diesen Override würde die Wiedergabe
  // im Hintergrund weiterlaufen - hier stoppen wir sie stattdessen bewusst.
  @override
  Future<void> onTaskRemoved() async {
    await stop();
  }

  void _broadcastState(PlaybackEvent event) {
    final playing = player.playing;
    playbackState.add(
      playbackState.value.copyWith(
        systemActions: const {MediaAction.seek},
        androidCompactActionIndices: const [0, 1],
        processingState: const {
          ProcessingState.idle: AudioProcessingState.idle,
          ProcessingState.loading: AudioProcessingState.loading,
          ProcessingState.buffering: AudioProcessingState.buffering,
          ProcessingState.ready: AudioProcessingState.ready,
          ProcessingState.completed: AudioProcessingState.completed,
        }[player.processingState]!,
        playing: playing,
        updatePosition: player.position,
        bufferedPosition: player.bufferedPosition,
        speed: player.speed,
      ),
    );
  }
}
