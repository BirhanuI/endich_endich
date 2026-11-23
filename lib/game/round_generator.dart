import 'dart:math';

import 'game_round.dart';
import 'learning_deck.dart';
import 'learning_item.dart';

/// Builds match-the-target rounds from any [LearningDeck].
class RoundGenerator {
  RoundGenerator([Random? random]) : _random = random ?? Random();

  final Random _random;

  GameRound next(
    LearningDeck deck, {
    int optionCount = 4,
    LearningItem? avoidTarget,
  }) {
    assert(deck.isPlayable, 'A deck needs at least two items.');
    final count = min(max(optionCount, 2), deck.items.length);

    final candidates = deck.items
        .where((item) => avoidTarget == null || item.id != avoidTarget.id)
        .toList();
    final target = candidates[_random.nextInt(candidates.length)];
    final distractors = deck.items
        .where((item) => item.id != target.id)
        .toList()
      ..shuffle(_random);

    final options = <LearningItem>[
      target,
      ...distractors.take(count - 1),
    ]..shuffle(_random);

    return GameRound(
      target: target,
      options: List.unmodifiable(options),
      prompt: deck.promptFor(target),
    );
  }
}
