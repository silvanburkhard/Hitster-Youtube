import 'package:hitster_youtube/pages/appear.dart';
import 'package:hitster_youtube/services/song_playback.dart';
import 'package:material_ui/material_ui.dart';

/// Zeigt Laden, Play oder Pause und blendet weich dazwischen über.
class PlaybackIcon extends StatelessWidget {
  const PlaybackIcon({
    super.key,
    required this.playback,
    required this.size,
    this.play = Icons.play_arrow_rounded,
    this.pause = Icons.pause_rounded,
  });

  final SongPlayback playback;
  final double size;
  final IconData play;
  final IconData pause;

  @override
  Widget build(BuildContext context) {
    final calm = isCalm(context);
    final icon = playback.isPlaying ? pause : play;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: calm
            ? child
            : ScaleTransition(
                scale: Tween(begin: 0.8, end: 1.0).animate(animation),
                child: child,
              ),
      ),
      child: playback.isLoading
          ? SizedBox.square(
              dimension: size < 60 ? 28 : 36,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: size < 60 ? 3 : 4,
              ),
            )
          : Icon(icon, key: ValueKey(icon), size: size, color: Colors.white),
    );
  }
}
