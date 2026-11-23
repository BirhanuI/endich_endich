import 'package:flutter/foundation.dart';

import '../../game/game_round.dart';
import '../../game/learning_item.dart';

enum PopPhase { playing, correct, wrong, finished }

const Object _unset = Object();

@immutable
class PopMatchState {
  const PopMatchState({
    required this.round,
    required this.roundNumber,
    required this.totalRounds,
    required this.starsEarned,
    required this.phase,
    this.tappedOptionId,
  });

  final GameRound round;
  final int roundNumber;
  final int totalRounds;
  final int starsEarned;
  final PopPhase phase;

  /// Set while a card is animating its correct/wrong reaction.
  final String? tappedOptionId;

  bool get isPlaying => phase == PopPhase.playing;
  bool get isFinished => phase == PopPhase.finished;

  int get completedRounds => isFinished ? totalRounds : roundNumber - 1;

  bool isTapped(LearningItem item) => tappedOptionId == item.id;

  PopMatchState copyWith({
    GameRound? round,
    int? roundNumber,
    int? totalRounds,
    int? starsEarned,
    PopPhase? phase,
    Object? tappedOptionId = _unset,
  }) {
    return PopMatchState(
      round: round ?? this.round,
      roundNumber: roundNumber ?? this.roundNumber,
      totalRounds: totalRounds ?? this.totalRounds,
      starsEarned: starsEarned ?? this.starsEarned,
      phase: phase ?? this.phase,
      tappedOptionId: identical(tappedOptionId, _unset)
          ? this.tappedOptionId
          : tappedOptionId as String?,
    );
  }
}
