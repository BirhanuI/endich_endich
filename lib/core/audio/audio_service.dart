import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Central place for voice prompts and sound effects.
///
/// Audio is disabled by default so the MVP builds and runs before any media
/// files exist. Add the files, enable the assets section in `pubspec.yaml`,
/// then flip `assetsReady` in [audioServiceProvider] to `true`.
class AudioService {
  AudioService({this.assetsReady = false});

  final bool assetsReady;

  static const correctSfx = 'audio/sfx/correct.mp3';
  static const wrongSfx = 'audio/sfx/try_again.mp3';
  static const celebrateSfx = 'audio/sfx/celebrate.mp3';
  static const lockedSfx = 'audio/sfx/locked.mp3';
  static const tapSfx = 'audio/sfx/tap.mp3';

  AudioPlayer? _player;

  // Created lazily so tests and sound-less runs never touch the plugin.
  AudioPlayer get _engine => _player ??= AudioPlayer();

  /// Paths are relative to `assets/` because audioplayers adds that prefix
  /// itself: 'audio/sfx/correct.mp3' => assets/audio/sfx/correct.mp3.
  Future<void> playSfx(String assetPath) async {
    if (!assetsReady) {
      debugPrint('[audio placeholder] sfx -> $assetPath');
      return;
    }
    try {
      await _engine.stop();
      await _engine.play(AssetSource(assetPath));
    } catch (error) {
      debugPrint('[audio] could not play $assetPath: $error');
    }
  }

  /// Voice-prompt hook.
  ///
  /// For now the prompt is simulated with a debug log plus the on-screen text.
  /// Later, either pass a pre-recorded clip (see
  /// `LearningDeck.voiceClipFor`, e.g. 'audio/voice/alphabet/letter_a.mp3')
  /// or call an offline TTS engine here such as flutter_tts.
  Future<void> speak(String text, {String? voiceClip}) async {
    if (voiceClip != null) {
      await playSfx(voiceClip);
      return;
    }
    debugPrint('[audio placeholder] voice -> "$text"');
  }

  void dispose() {
    final player = _player;
    _player = null;
    if (player != null) {
      unawaited(player.dispose());
    }
  }
}

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(service.dispose);
  return service;
});
