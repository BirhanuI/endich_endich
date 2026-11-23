import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../game/learning_deck.dart';
import '../../game/learning_item.dart';
import '../../game/round_generator.dart';
import '../rewards/star_controller.dart';
import 'pop_match_state.dart';

/// One controller instance per deck. Alphabet and numbers share this engine.
final popMatchProvider = NotifierProvider.autoDispose
    .family<PopMatchController, PopMatchState, LearningDeck>(
  PopMatchController.new,
);

class PopMatchController extends Notifier<PopMatchState> {
  PopMatchController(this.deck);

  static const totalRounds = 6;
  static const optionCount = 4;

  final LearningDeck deck;
  final RoundGenerator _generator = RoundGenerator();
  Timer? _timer;

  @override
  PopMatchState build() {
    ref.onDispose(() => _timer?.cancel());
    final initial = _newSessionState();
    _sayPrompt(initial.round.prompt);
    return initial;
  }

  void tap(LearningItem item) {
    final current = state;
    if (!current.isPlaying) return;

    if (current.round.isCorrect(item)) {
      _timer?.cancel();
      state = current.copyWith(
        phase: PopPhase.correct,
        tappedOptionId: item.id,
        starsEarned: current.starsEarned + 1,
      );
      unawaited(
        ref.read(audioServiceProvider).playSfx(AudioService.correctSfx),
      );
      unawaited(ref.read(totalStarsProvider.notifier).award());
      unawaited(HapticFeedback.mediumImpact());
      _timer = Timer(const Duration(milliseconds: 1350), _advance);
    } else {
      _timer?.cancel();
      state = current.copyWith(
        phase: PopPhase.wrong,
        tappedOptionId: item.id,
      );
      unawaited(ref.read(audioServiceProvider).playSfx(AudioService.wrongSfx));
      unawaited(HapticFeedback.lightImpact());
      _timer = Timer(const Duration(milliseconds: 650), () {
        if (state.phase != PopPhase.wrong) return;
        state = state.copyWith(phase: PopPhase.playing, tappedOptionId: null);
      });
    }
  }

  void repeatPrompt() => _sayPrompt(state.round.prompt);

  void replay() {
    _timer?.cancel();
    final fresh = _newSessionState();
    state = fresh;
    _sayPrompt(fresh.round.prompt);
  }

  void _advance() {
    final current = state;
    if (current.phase != PopPhase.correct) return;

    if (current.roundNumber >= current.totalRounds) {
      state = current.copyWith(phase: PopPhase.finished, tappedOptionId: null);
      unawaited(
        ref.read(audioServiceProvider).playSfx(AudioService.celebrateSfx),
      );
      return;
    }

    final nextRound = _generator.next(
      deck,
      optionCount: optionCount,
      avoidTarget: current.round.target,
    );
    state = current.copyWith(
      round: nextRound,
      roundNumber: current.roundNumber + 1,
      phase: PopPhase.playing,
      tappedOptionId: null,
    );
    _sayPrompt(nextRound.prompt);
  }

  PopMatchState _newSessionState() {
    return PopMatchState(
      round: _generator.next(deck, optionCount: optionCount),
      roundNumber: 1,
      totalRounds: totalRounds,
      starsEarned: 0,
      phase: PopPhase.playing,
    );
  }

  /// Simulated voice prompt. Replace with recorded clips via
  /// `AudioService.speak(prompt, voiceClip: deck.voiceClipFor(target))`
  /// or an offline TTS engine.
  void _sayPrompt(String prompt) {
    unawaited(ref.read(audioServiceProvider).speak(prompt));
  }
}
