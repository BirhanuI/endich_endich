import 'learning_item.dart';

/// A themed pool of [LearningItem]s plus the wording used to quiz them.
/// Alphabet and numbers differ only by their deck.
class LearningDeck {
  const LearningDeck({
    required this.id,
    required this.title,
    required this.kind,
    required this.items,
  });

  final String id;
  final String title;
  final LearningKind kind;
  final List<LearningItem> items;

  String promptFor(LearningItem item) => switch (kind) {
        LearningKind.letter => 'Find the letter ${item.label}',
        LearningKind.number => 'Find the number ${item.label}',
        LearningKind.word => 'Find the word ${item.label}',
      };

  /// Expected location of a recorded voice line for [item], ready for
  /// `AudioService.speak(..., voiceClip: deck.voiceClipFor(item))`.
  String voiceClipFor(LearningItem item) => 'audio/voice/$id/${item.id}.mp3';

  bool get isPlayable => items.length >= 2;

  @override
  bool operator ==(Object other) => other is LearningDeck && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
