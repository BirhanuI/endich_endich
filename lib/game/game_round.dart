import 'learning_item.dart';

class GameRound {
  const GameRound({
    required this.target,
    required this.options,
    required this.prompt,
  });

  final LearningItem target;
  final List<LearningItem> options;
  final String prompt;

  bool isCorrect(LearningItem item) => item.id == target.id;
}
