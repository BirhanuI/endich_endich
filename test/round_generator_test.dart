import 'dart:math';

import 'package:endich_endich/content/alphabet_deck.dart';
import 'package:endich_endich/content/number_deck.dart';
import 'package:endich_endich/game/round_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('alphabet rounds include the target and unique options', () {
    final generator = RoundGenerator(Random(7));

    for (var i = 0; i < 100; i++) {
      final round = generator.next(AlphabetDeck.deck, optionCount: 4);
      expect(round.options, hasLength(4));
      expect(round.options.toSet().length, 4);
      expect(round.options.contains(round.target), isTrue);
      expect(round.prompt, 'Find the letter ${round.target.label}');
    }
  });

  test('the same generator serves numeric decks', () {
    final generator = RoundGenerator(Random(11));

    for (var i = 0; i < 100; i++) {
      final round = generator.next(NumberDeck.deck, optionCount: 4);
      expect(round.options, hasLength(4));
      expect(round.options.contains(round.target), isTrue);
      expect(round.prompt, 'Find the number ${round.target.label}');
    }
  });

  test('avoidTarget never repeats the previous target', () {
    final generator = RoundGenerator(Random(3));
    var previous = AlphabetDeck.deck.items.first;

    for (var i = 0; i < 50; i++) {
      final round = generator.next(
        AlphabetDeck.deck,
        avoidTarget: previous,
      );
      expect(round.target, isNot(previous));
      previous = round.target;
    }
  });
}
