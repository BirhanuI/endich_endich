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
      label: 'Alphabet',
      icon: Icons.sort_by_alpha_rounded,
      colors: const [Color(0xFFFFC94D), Color(0xFFF08A24)],
      deck: AlphabetDeck.deck,
    ),
    // Same engine, different deck: flip isLocked to launch "Pop the Number".
    GameEntry(
      id: 'numbers',
      label: 'Numbers',
      icon: Icons.onetwothree_rounded,
      colors: const [Color(0xFFC077F1), Color(0xFF8650DE)],
      deck: NumberDeck.deck,
      isLocked: true,
    ),
    const GameEntry(
      id: 'words',
      label: 'Words',
      icon: Icons.chat_bubble_rounded,
      colors: [Color(0xFF59C9FA), Color(0xFF278FD8)],
      isLocked: true,
    ),
    const GameEntry(
      id: 'math',
      label: 'Math',
      icon: Icons.calculate_rounded,
      colors: [Color(0xFF7EDB68), Color(0xFF34AE59)],
      isLocked: true,
    ),
  ];
}
