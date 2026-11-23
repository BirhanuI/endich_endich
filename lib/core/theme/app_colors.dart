import 'dart:ui';

/// Shared, high-contrast palette tuned for young children.
abstract final class AppColors {
  static const cream = Color(0xFFFFF8EC);
  static const navy = Color(0xFF2A3550);
  static const white = Color(0xFFFFFFFF);

  static const sky = Color(0xFF35B5F0);
  static const skyDeep = Color(0xFF1E8FCC);
  static const coral = Color(0xFFFF6F5E);
  static const mint = Color(0xFF35C08F);
  static const grape = Color(0xFF8C6BFF);
  static const bubblegum = Color(0xFFF45DA6);
  static const sunny = Color(0xFFFFC02E);
  static const star = Color(0xFFFFB300);

  /// Card colours reused by every learning deck so the games share one look.
  static const palette = <Color>[sky, coral, mint, grape, bubblegum, sunny];

  /// Picks a readable foreground colour for a card background.
  static Color onColor(Color background) =>
      background.computeLuminance() > 0.5 ? navy : white;

  static Color deepen(Color color) => Color.lerp(color, navy, 0.26)!;
}
