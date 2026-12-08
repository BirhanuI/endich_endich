import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'bubbly_text.dart';

/// Letters, numbers and math symbols bobbing around the mascots.
class WelcomeGlyphs extends StatelessWidget {
  const WelcomeGlyphs({
    super.key,
    required this.entrance,
    required this.ambient,
    required this.fontSize,
    required this.reduceMotion,
  });

  final Animation<double> entrance;
  final Animation<double> ambient;
  final double fontSize;
  final bool reduceMotion;

  static const _specs = <_GlyphSpec>[
    _GlyphSpec('A', Alignment(-0.74, 0.06), Color(0xFFFF5A4E), 1.0, 0.0, -0.12),
    _GlyphSpec(
      'B',
      Alignment(-0.86, -0.20),
      Color(0xFF35B5F0),
      0.92,
      1.3,
      0.10,
    ),
    _GlyphSpec(
      'C',
      Alignment(-0.58, 0.32),
      Color(0xFF3FCB6E),
      1.05,
      2.4,
      -0.08,
    ),
    _GlyphSpec('1', Alignment(0.68, -0.22), Color(0xFFFFC02E), 1.0, 0.7, 0.12),
    _GlyphSpec('2', Alignment(0.86, 0.06), Color(0xFF8C6BFF), 0.92, 1.9, -0.10),
    _GlyphSpec('3', Alignment(0.56, 0.34), Color(0xFFF45DA6), 1.05, 3.1, 0.08),
    _GlyphSpec('+', Alignment(0.04, -0.34), Color(0xFF3FCB6E), 1.0, 2.0, 0.16),
    _GlyphSpec('=', Alignment(0.42, -0.28), Color(0xFFFF5A4E), 0.9, 4.0, -0.12),
    _GlyphSpec('★', Alignment(0.66, -0.38), Color(0xFFFFC02E), 1.0, 5.2, 0.20),
    _GlyphSpec(
      '♥',
      Alignment(-0.52, -0.30),
      Color(0xFFF45DA6),
      0.9,
      3.6,
      -0.16,
    ),
    _GlyphSpec('★', Alignment(-0.30, 0.42), Color(0xFFFFC02E), 0.72, 4.6, 0.24),
    _GlyphSpec('+', Alignment(0.88, -0.32), Color(0xFF35B5F0), 0.8, 5.8, -0.20),
  ];

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          children: <Widget>[
            for (var i = 0; i < _specs.length; i++)
              Align(
                alignment: _specs[i].alignment,
                child: _Glyph(
                  spec: _specs[i],
                  index: i,
                  entrance: entrance,
                  ambient: ambient,
                  fontSize: fontSize,
                  reduceMotion: reduceMotion,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph({
    required this.spec,
    required this.index,
    required this.entrance,
    required this.ambient,
    required this.fontSize,
    required this.reduceMotion,
  });

  final _GlyphSpec spec;
  final int index;
  final Animation<double> entrance;
  final Animation<double> ambient;
  final double fontSize;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final start = 0.30 + index * 0.03;
    final pop = CurvedAnimation(
      parent: entrance,
      curve: Interval(start, start + 0.30, curve: Curves.elasticOut),
    );
    final fade = CurvedAnimation(
      parent: entrance,
      curve: Interval(start, start + 0.10, curve: Curves.easeOut),
    );

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[entrance, ambient]),
      builder: (context, _) {
        final wave = reduceMotion
            ? 0.0
            : math.sin(ambient.value * math.pi * 2 + spec.phase);
        return Opacity(
          opacity: fade.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(wave * fontSize * 0.12, wave * fontSize * 0.22),
            child: Transform.rotate(
              angle: spec.tilt + wave * 0.10,
              child: Transform.scale(
                scale: pop.value.clamp(0.0, 1.15),
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Container(
                      width: fontSize * spec.scale * 1.5,
                      height: fontSize * spec.scale * 1.5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    BubblyText(
                      spec.char,
                      color: spec.color,
                      fontSize: fontSize * spec.scale,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GlyphSpec {
  const _GlyphSpec(
    this.char,
    this.alignment,
    this.color,
    this.scale,
    this.phase,
    this.tilt,
  );

  final String char;
  final Alignment alignment;
  final Color color;
  final double scale;
  final double phase;
  final double tilt;
}
