import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_player_platform_interface/youtube_player_platform_interface.dart';

/// Player ohne YouTube: Der Test meldet Zustand und Position selbst.
class FakePlayer extends YoutubePlayerPlatform implements YoutubePlayerHost {
  final _events = StreamController<PlayerEvent>.broadcast();
  final calls = <PlayerMethod>[];

  void add(PlayerEvent event) => _events.add(event);

  void play(double seconds) {
    _events
      ..add(const StateChangeEvent(PlayerState.playing))
      ..add(
        TickEvent(
          currentTime: seconds,
          loadedFraction: 1,
          duration: 200,
          volume: 100,
          muted: false,
        ),
      );
  }

  @override
  Future<YoutubePlayerHost> createHost(YoutubeHostParams params) async => this;
  @override
  Stream<PlayerEvent> get events => _events.stream;
  @override
  Stream<NavigationRequest> get navigations => const Stream.empty();
  @override
  Stream<bool> get fullscreenChanges => const Stream.empty();
  @override
  bool get supportsElementControl => false;
  @override
  void call(PlayerMethod method, [List<Object?> args = const []]) =>
      calls.add(method);
  @override
  Future<Object?> query(
    PlayerMethod method, [
    List<Object?> args = const [],
  ]) async => null;
  @override
  Widget buildView({
    Set<Factory<OneSequenceGestureRecognizer>> gestureRecognizers = const {},
  }) => const SizedBox.expand();
  @override
  void setHiddenElements(Set<PlayerElement> elements) {}
  @override
  void resolveClick(int clickId, {required bool allow}) {}
  @override
  void setBackgroundColor(Color color) {}
  @override
  void exitFullscreen() {}
  @override
  void dispose() {}
}

/// Sammelt jede Vibration, die der Test auslöst.
List<Object?> recordHaptics(WidgetTester tester) {
  final haptics = <Object?>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    },
  );
  return haptics;
}
