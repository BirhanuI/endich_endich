import '../core/theme/app_colors.dart';
import '../game/learning_deck.dart';
import '../game/learning_item.dart';

/// Alphabet content. Any deck can be fed to the same pop-match engine.
abstract final class AlphabetDeck {
  static final LearningDeck deck = LearningDeck(
    id: 'alphabet',
    title: 'ABC',
    kind: LearningKind.letter,
    items: List<LearningItem>.unmodifiable(
      List<LearningItem>.generate(26, (index) {
        final letter = String.fromCharCode(65 + index);
        return LearningItem(
          id: 'letter_$letter',
          label: letter,
          voiceLabel: letter,
          kind: LearningKind.letter,
          accentColor: AppColors.palette[index % AppColors.palette.length],
        );
      }),
    ),
  );
}
