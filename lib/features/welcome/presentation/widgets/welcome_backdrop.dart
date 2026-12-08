import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Animated sky, clouds, hills, bubbles and confetti for the welcome screen.
class WelcomeBackdrop extends StatelessWidget {
  const WelcomeBackdrop({super.key, required this.ambient});

  /// Repeating 0..1 animation shared by every ambient motion.
  final Animation<double> ambient;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: ambient,
        builder: (context, _) => CustomPaint(
          painter: _BackdropPainter(ambient.value),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.t);

  /// 0..1 looping timeline.
  final double t;

  static final List<_CloudSpec> _clouds = <_CloudSpec>[
    _CloudSpec(
      x: 0.10,
      y: 0.15,
      scale: 1.0,
      opacity: 0.95,
      speed: 0.8,
      phase: 0.0,
    ),
    _CloudSpec(
      x: 0.86,
      y: 0.09,
      scale: 0.78,
      opacity: 0.9,
      speed: -0.6,
      phase: 1.4,
    ),
    _CloudSpec(
      x: 0.73,
      y: 0.30,
      scale: 0.52,
      opacity: 0.7,
      speed: 0.9,
      phase: 2.6,
    ),
    _CloudSpec(
      x: 0.22,
      y: 0.34,
      scale: 0.46,
      opacity: 0.65,
      speed: -0.7,
      phase: 3.4,
    ),
    _CloudSpec(
      x: 0.50,
      y: 0.05,
      scale: 0.42,
      opacity: 0.55,
      speed: 0.5,
      phase: 5.1,
    ),
  ];

  static final List<_BubbleSpec> _bubbles = () {
    final random = math.Random(7);
    return List<_BubbleSpec>.generate(14, (index) {
      return _BubbleSpec(
        x: random.nextDouble(),
        radius: 5 + random.nextDouble() * 16,
        speed: 0.5 + random.nextDouble() * 0.8,
        phase: random.nextDouble(),
        drift: 6 + random.nextDouble() * 18,
      );
    });
  }();

  static final List<_ConfettiSpec> _confetti = () {
    final random = math.Random(21);
    const colors = <Color>[
      Color(0xFFFF6F5E),
      Color(0xFFFFC02E),
      Color(0xFF35C08F),
      Color(0xFF35B5F0),
      Color(0xFF8C6BFF),
      Color(0xFFF45DA6),
    ];
    return List<_ConfettiSpec>.generate(22, (index) {
      return _ConfettiSpec(
        x: random.nextDouble(),
        y: 0.02 + random.nextDouble() * 0.62,
        size: 4 + random.nextDouble() * 7,
        color: colors[index % colors.length],
        phase: random.nextDouble() * math.pi * 2,
        speed: 0.6 + random.nextDouble() * 0.9,
        isCircle: index % 3 == 0,
      );
    });
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _paintSky(canvas, w, h);
    _paintSunRays(canvas, w, h);
    _paintSunGlow(canvas, w, h);
    for (final cloud in _clouds) {
      _paintCloud(canvas, w, h, cloud);
    }
    _paintConfetti(canvas, w, h);
    _paintHills(canvas, w, h);
    _paintTrail(canvas, w, h);
    _paintTrees(canvas, w, h);
    _paintBubbles(canvas, w, h);
    _paintVignette(canvas, w, h);
  }

  void _paintSky(Canvas canvas, double w, double h) {
    final rect = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF37A5F2),
            Color(0xFF5FBBF5),
            Color(0xFF9FB4FF),
            Color(0xFFCDBEFF),
            Color(0xFFE2D6FF),
          ],
          stops: <double>[0.0, 0.38, 0.62, 0.82, 1.0],
        ).createShader(rect),
    );
  }

  void _paintSunRays(Canvas canvas, double w, double h) {
    final center = Offset(w * 0.5, h * 0.3);
    final radius = math.max(w * 0.32, h * 0.36);
    final paint = Paint()
      ..color = const Color(0xFFFFF9D7).withValues(alpha: 0.055);
    final rotation = t * math.pi * 2 / 24;
    for (var i = 0; i < 16; i++) {
      final angle = rotation + i * math.pi * 2 / 16;
      const halfWidth = 0.055;
      final ray = Path()
        ..moveTo(
          center.dx + math.cos(angle - halfWidth) * radius * 0.16,
          center.dy + math.sin(angle - halfWidth) * radius * 0.16,
        )
        ..lineTo(
          center.dx + math.cos(angle - halfWidth) * radius,
          center.dy + math.sin(angle - halfWidth) * radius,
        )
        ..lineTo(
          center.dx + math.cos(angle + halfWidth) * radius,
          center.dy + math.sin(angle + halfWidth) * radius,
        )
        ..lineTo(
          center.dx + math.cos(angle + halfWidth) * radius * 0.16,
          center.dy + math.sin(angle + halfWidth) * radius * 0.16,
        )
        ..close();
      canvas.drawPath(ray, paint);
    }
  }

  void _paintSunGlow(Canvas canvas, double w, double h) {
    final center = Offset(w * 0.5, h * 0.30);
    final radius = math.max(w * 0.30, h * 0.34);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF6C9).withValues(alpha: 0.55),
            const Color(0xFFFFF6C9).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _paintCloud(Canvas canvas, double w, double h, _CloudSpec spec) {
    final unit = math.max(w * 0.055, 34.0) * spec.scale;
    final drift =
        math.sin(t * math.pi * 2 * spec.speed + spec.phase) * w * 0.02;
    final x = w * spec.x + drift;
    final y = h * spec.y;

    final fill = Paint()
      ..color = Colors.white.withValues(alpha: spec.opacity)
      ..isAntiAlias = true;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, y + unit * 0.16),
        width: unit * 2.6,
        height: unit * 0.9,
      ),
      fill,
    );
    canvas.drawCircle(Offset(x - unit * 0.70, y), unit * 0.55, fill);
    canvas.drawCircle(Offset(x, y - unit * 0.30), unit * 0.78, fill);
    canvas.drawCircle(
      Offset(x + unit * 0.76, y + unit * 0.02),
      unit * 0.58,
      fill,
    );
  }

  void _paintConfetti(Canvas canvas, double w, double h) {
    for (final piece in _confetti) {
      final wobble = math.sin(t * math.pi * 2 * piece.speed + piece.phase);
      final x = piece.x * w + wobble * 8;
      final y =
          piece.y * h +
          math.cos(t * math.pi * 2 * piece.speed + piece.phase) * 10;
      final paint = Paint()..color = piece.color.withValues(alpha: 0.85);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(wobble * 0.9 + piece.phase);
      if (piece.isCircle) {
        canvas.drawCircle(Offset.zero, piece.size * 0.5, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: piece.size,
              height: piece.size * 1.6,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  void _paintHills(Canvas canvas, double w, double h) {
    final far = Path()
      ..moveTo(0, h * 0.74)
      ..cubicTo(w * 0.18, h * 0.63, w * 0.36, h * 0.68, w * 0.55, h * 0.70)
      ..cubicTo(w * 0.74, h * 0.72, w * 0.88, h * 0.62, w, h * 0.68)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      far,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const <Color>[Color(0xFFA6E477), Color(0xFF7FCB4C)],
        ).createShader(Rect.fromLTWH(0, h * 0.6, w, h * 0.4)),
    );

    final mid = Path()
      ..moveTo(0, h * 0.85)
      ..cubicTo(w * 0.22, h * 0.74, w * 0.42, h * 0.80, w * 0.62, h * 0.82)
      ..cubicTo(w * 0.80, h * 0.84, w * 0.92, h * 0.76, w, h * 0.80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      mid,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const <Color>[Color(0xFF74C645), Color(0xFF57B236)],
        ).createShader(Rect.fromLTWH(0, h * 0.72, w, h * 0.28)),
    );

    final near = Path()
      ..moveTo(0, h * 0.94)
      ..cubicTo(w * 0.26, h * 0.87, w * 0.55, h * 0.92, w * 0.78, h * 0.90)
      ..cubicTo(w * 0.90, h * 0.89, w, h * 0.92, w, h * 0.92)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      near,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const <Color>[Color(0xFF5CB936), Color(0xFF3F9426)],
        ).createShader(Rect.fromLTWH(0, h * 0.86, w, h * 0.14)),
    );
  }

  void _paintTrail(Canvas canvas, double w, double h) {
    final trail = Path()
      ..moveTo(w * 0.34, h * 1.03)
      ..cubicTo(w * 0.35, h * 0.88, w * 0.56, h * 0.89, w * 0.54, h * 0.80)
      ..cubicTo(w * 0.52, h * 0.72, w * 0.65, h * 0.73, w * 0.67, h * 0.68);
    canvas.drawPath(
      trail,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.min(w, h) * 0.082
        ..color = const Color(0xFFD6B86E).withValues(alpha: 0.28),
    );
    canvas.drawPath(
      trail,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.min(w, h) * 0.064
        ..color = const Color(0xFFFFE3A2).withValues(alpha: 0.78),
    );
  }

  void _paintVignette(Canvas canvas, double w, double h) {
    final rect = Rect.fromLTWH(0, 0, w, h);
    final radius = math.max(w, h) * 0.78;
    canvas.drawRect(
      rect,
      Paint()
        ..shader =
            const RadialGradient(
              center: Alignment(0, -0.15),
              radius: 0.9,
              colors: <Color>[Color(0x00000000), Color(0x16243764)],
              stops: <double>[0.55, 1.0],
            ).createShader(
              Rect.fromCircle(
                center: Offset(w * 0.5, h * 0.38),
                radius: radius,
              ),
            ),
    );
  }

  void _paintTrees(Canvas canvas, double w, double h) {
    const spots = <Offset>[
      Offset(0.07, 0.795),
      Offset(0.19, 0.825),
      Offset(0.90, 0.795),
      Offset(0.965, 0.86),
    ];
    for (final spot in spots) {
      _paintTree(canvas, w * spot.dx, h * spot.dy, math.max(w * 0.022, 14));
    }
  }

  void _paintTree(Canvas canvas, double x, double y, double unit) {
    final trunk = Paint()..color = const Color(0xFF8A5A32);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, y + unit * 1.1),
          width: unit * 0.34,
          height: unit * 1.6,
        ),
        Radius.circular(unit * 0.16),
      ),
      trunk,
    );

    final leaves = Paint()..color = const Color(0xFF4FAF34);
    canvas.drawCircle(Offset(x, y), unit * 0.95, leaves);
    canvas.drawCircle(
      Offset(x - unit * 0.62, y + unit * 0.42),
      unit * 0.62,
      leaves,
    );
    canvas.drawCircle(
      Offset(x + unit * 0.62, y + unit * 0.42),
      unit * 0.62,
      leaves,
    );
    canvas.drawCircle(
      Offset(x - unit * 0.22, y - unit * 0.18),
      unit * 0.34,
      Paint()..color = const Color(0xFF6BCB4A),
    );
  }

  void _paintBubbles(Canvas canvas, double w, double h) {
    for (final bubble in _bubbles) {
      final life = (t * bubble.speed + bubble.phase) % 1.0;
      final y = h * (1.04 - life * 1.14);
      final x =
          w * bubble.x +
          math.sin(life * math.pi * 6 + bubble.phase * 10) * bubble.drift;
      final fade = math.sin(life * math.pi).clamp(0.0, 1.0);

      canvas.drawCircle(
        Offset(x, y),
        bubble.radius,
        Paint()..color = Colors.white.withValues(alpha: 0.22 * fade),
      );
      canvas.drawCircle(
        Offset(x, y),
        bubble.radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = Colors.white.withValues(alpha: 0.65 * fade),
      );
      canvas.drawCircle(
        Offset(x - bubble.radius * 0.35, y - bubble.radius * 0.35),
        bubble.radius * 0.22,
        Paint()..color = Colors.white.withValues(alpha: 0.8 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) => oldDelegate.t != t;
}

class _CloudSpec {
  const _CloudSpec({
    required this.x,
    required this.y,
    required this.scale,
    required this.opacity,
    required this.speed,
    required this.phase,
  });

  final double x;
  final double y;
  final double scale;
  final double opacity;
  final double speed;
  final double phase;
}

class _BubbleSpec {
  const _BubbleSpec({
    required this.x,
    required this.radius,
    required this.speed,
    required this.phase,
    required this.drift,
  });

  final double x;
  final double radius;
  final double speed;
  final double phase;
  final double drift;
}

class _ConfettiSpec {
  const _ConfettiSpec({
    required this.x,
    required this.y,
    required this.size,
    required this.color,
    required this.phase,
    required this.speed,
    required this.isCircle,
  });

  final double x;
  final double y;
  final double size;
  final Color color;
  final double phase;
  final double speed;
  final bool isCircle;
}
