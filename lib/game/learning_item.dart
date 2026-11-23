import 'dart:ui' show Color;

enum LearningKind { letter, number, word }

/// A single teachable symbol. The same item type drives every deck, so one
/// game engine can serve alphabet, numbers and later words/arithmetic.
class LearningItem {
  const LearningItem({
    required this.id,
    required this.label,
    required this.voiceLabel,
    required this.kind,
    required this.accentColor,
  });

  final String id;
  final String label;

  /// How the item is read aloud, e.g. "A" or "three".
  final String voiceLabel;
  final LearningKind kind;
  final Color accentColor;

  @override
  bool operator ==(Object other) => other is LearningItem && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'LearningItem($id)';
}
