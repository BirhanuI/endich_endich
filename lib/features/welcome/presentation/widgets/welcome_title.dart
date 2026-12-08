import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'bubbly_text.dart';

/// The bouncing rainbow "WELCOME!" headline.
class WelcomeTitle extends StatelessWidget {
  const WelcomeTitle({
    super.key,
    required this.entrance,
    required this.ambient,
    required this.fontSize,
  });

  /// One-shot entrance timeline (0..1).
  final Animation<double> entrance;

  /// Repeating ambient timeline (0..1).
  final Animation<double> ambient;

  final double fontSize;

  static const _letters = <_TitleLetter>[
    _TitleLetter('W', Color(0xFFFF5A4E), 0.00),
    _TitleLetter('E', Color(0xFFFF9F1C), -0.03),
    _TitleLetter('L', Color(0xFFFFC02E), 0.01),
    _TitleLetter('C', Color(0xFF3FCB6E), -0.02),
    _TitleLetter('O', Color(0xFF35B5F0), 0.01),
    _TitleLetter('M', Color(0xFF8C6BFF), -0.02),
    _TitleLetter('E', Color(0xFFF45DA6), 0.00),
    _TitleLetter('!', Color(0xFFFF5A4E), 0.02),
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: 'Welcome!',
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (var i = 0; i < _letters.length; i++)
                _Letter(
                  spec: _letters[i],
                  index: i,
                  entrance: entrance,
                  ambient: ambient,
                  fontSize: fontSize,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter({
    required this.spec,
    required this.index,
    required this.entrance,
    required this.ambient,
    required this.fontSize,
  });

  final _TitleLetter spec;
  final int index;
  final Animation<double> entrance;
  final Animation<double> ambient;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final start = 0.16 + index * 0.055;
    final pop = CurvedAnimation(
      parent: entrance,
      curve: Interval(start, start + 0.38, curve: Curves.elasticOut),
    );
    final fade = CurvedAnimation(
      parent: entrance,
      curve: Interval(start, start + 0.10, curve: Curves.easeOut),
    );
    final phase = index * 1.1;

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[entrance, ambient]),
      builder: (context, _) {
        final bob =
            math.sin(ambient.value * math.pi * 2 + phase) * fontSize * 0.03;
        final sway = math.sin(ambient.value * math.pi * 2 + phase) * 0.035;
        return Opacity(
          opacity: fade.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, spec.baseOffset * fontSize + bob),
            child: Transform.rotate(
              angle: sway,
              child: Transform.scale(
                scale: pop.value.clamp(0.0, 1.15),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: fontSize * 0.015),
                  child: BubblyText(
                    spec.char,
                    color: spec.color,
                    fontSize: fontSize,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TitleLetter {
  const _TitleLetter(this.char, this.color, this.baseOffset);

  final String char;
  final Color color;

  /// Resting vertical offset as a fraction of the font size.
  final double baseOffset;
}
