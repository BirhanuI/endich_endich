import 'package:material_ui/material_ui.dart';

import '../../content/alphabet_deck.dart';
import '../../content/number_deck.dart';
import '../../core/theme/app_colors.dart';
import '../../game/learning_deck.dart';

class GameEntry {
  const GameEntry({
    required this.id,
    required this.label,
    required this.icon,
    required this.colors,
    this.deck,
    this.isLocked = false,
  });

  final String id;
  final String label;
  final IconData icon;
  final List<Color> colors;
  final LearningDeck? deck;
  final bool isLocked;

  Color get foreground => AppColors.onColor(colors.first);
}

/// Home tile catalog. Add a future game by adding an entry with its own deck:
/// the pop-match engine needs no changes.
abstract final class GameCatalog {
  static final List<GameEntry> entries = <GameEntry>[
    GameEntry(
      id: 'alphabet',
      label: 'ABC',
      icon: Icons.sort_by_alpha_rounded,
      colors: const [AppColors.sky, AppColors.skyDeep],
      deck: AlphabetDeck.deck,
    ),
    // Same engine, different deck: flip isLocked to launch "Pop the Number".
    GameEntry(
      id: 'numbers',
      label: '123',
      icon: Icons.onetwothree_rounded,
      colors: const [AppColors.sunny, Color(0xFFFF9F1C)],
      deck: NumberDeck.deck,
      isLocked: true,
    ),
    const GameEntry(
      id: 'words',
      label: 'Words',
      icon: Icons.chat_bubble_rounded,
      colors: [AppColors.mint, Color(0xFF1B9E74)],
      isLocked: true,
    ),
    const GameEntry(
      id: 'math',
      label: 'Math',
      icon: Icons.calculate_rounded,
      colors: [AppColors.grape, Color(0xFF6A46E8)],
      isLocked: true,
    ),
  ];
}
