import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Chunky, cartoon-style text: a soft drop shadow, a white outline and a
/// glossy top-to-bottom gradient fill.
class BubblyText extends StatelessWidget {
  const BubblyText(
    this.text, {
    super.key,
    required this.color,
    required this.fontSize,
    this.letterSpacing = 0,
  });

  final String text;
  final Color color;
  final double fontSize;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(color);
    final shadowColor = hsl
        .withLightness((hsl.lightness * 0.5).clamp(0.12, 0.5))
        .withSaturation((hsl.saturation * 1.1).clamp(0.0, 1.0))
        .toColor();
    final base = TextStyle(
      fontSize: fontSize,
      height: 1,
      fontWeight: FontWeight.w900,
      letterSpacing: letterSpacing,
    );
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = fontSize * 0.23
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = shadowColor;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = fontSize * 0.2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;
    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color.lerp(Colors.white, color, 0.35)!,
          color,
          AppColors.deepen(color),
        ],
        stops: const <double>[0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, fontSize, fontSize * 1.3));

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: <Widget>[
        Transform.translate(
          offset: Offset(0, fontSize * 0.1),
          child: Text(
            text,
            style: base.copyWith(
              foreground: Paint()..color = shadowColor.withValues(alpha: 0.6),
            ),
          ),
        ),
        Transform.translate(
          offset: Offset(0, fontSize * 0.06),
          child: Text(text, style: base.copyWith(foreground: rim)),
        ),
        Text(text, style: base.copyWith(foreground: outline)),
        Text(text, style: base.copyWith(foreground: fill)),
      ],
    );
  }
}
