import '../core/theme/app_colors.dart';
import '../game/learning_deck.dart';
import '../game/learning_item.dart';

const _numberWords = <String>[
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
];

/// Numbers content. Plug it into the same engine to get "Pop the Number".
abstract final class NumberDeck {
  static final LearningDeck deck = LearningDeck(
    id: 'numbers',
    title: '123',
    kind: LearningKind.number,
    items: List<LearningItem>.unmodifiable(
      List<LearningItem>.generate(_numberWords.length, (index) {
        return LearningItem(
          id: 'number_$index',
          label: '$index',
          voiceLabel: _numberWords[index],
          kind: LearningKind.number,
          accentColor: AppColors
              .palette[(index + 2) % AppColors.palette.length],
        );
      }),
    ),
  );
}
