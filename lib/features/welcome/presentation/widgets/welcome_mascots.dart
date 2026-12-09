import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../mascot/lion_mascot.dart';

/// A smiling star guide that pops in, blinks and reacts when tapped.
class StarMascot extends StatelessWidget {
  const StarMascot({
    super.key,
    required this.size,
    required this.entrance,
    required this.ambient,
    required this.entranceStart,
    required this.onTap,
    required this.reduceMotion,
    this.phase = 0,
  });

  final double size;
  final Animation<double> entrance;
  final Animation<double> ambient;
  final double entranceStart;
  final VoidCallback? onTap;
  final bool reduceMotion;
  final double phase;

  @override
  Widget build(BuildContext context) {
    return _MascotInteraction(
      size: size,
      entrance: entrance,
      ambient: ambient,
      entranceStart: entranceStart,
      onTap: onTap,
      reduceMotion: reduceMotion,
      phase: phase,
      label: 'Play with the smiling star',
      builder: (context, reaction, blink) => CustomPaint(
        size: Size.square(size),
        painter: _StarPainter(reaction: reaction, blink: blink),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({required this.reaction, required this.blink});

  final double reaction;
  final double blink;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.save();
    canvas.scale(s / 1000);

    final center = const Offset(500, 500);
    final star = _roundedStar(center, 385, 178);

    // Soft grounding shadow and a warm, dimensional rim.
    canvas.save();
    canvas.translate(0, 40);
    canvas.drawPath(
      star,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.restore();
    canvas.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 30
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFDB8400),
    );
    canvas.drawPath(
      star,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.55),
          radius: 1.05,
          colors: <Color>[
            Color(0xFFFFF8C9),
            Color(0xFFFFE16B),
            Color(0xFFFFBC35),
            Color(0xFFF0A000),
          ],
          stops: <double>[0.0, 0.42, 0.76, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: 400)),
    );

    // Glossy highlight clipped to the star body.
    canvas.save();
    canvas.clipPath(star);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(350, 325), width: 340, height: 170),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );
    canvas.drawCircle(
      const Offset(690, 300),
      16,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      const Offset(745, 355),
      9,
      Paint()..color = Colors.white.withValues(alpha: 0.72),
    );
    canvas.restore();

    // Cheeks and expressive face.
    final blush = Paint()
      ..color = const Color(0xFFFF7078).withValues(alpha: 0.55);
    canvas.drawCircle(const Offset(292, 600), 58, blush);
    canvas.drawCircle(const Offset(708, 600), 58, blush);

    final eyeOpen = (1 - blink * 0.92).clamp(0.08, 1.0);
    final eyeWhite = Paint()..color = Colors.white;
    final navy = Paint()..color = AppColors.navy;
    for (final eyeX in const <double>[388, 612]) {
      canvas.save();
      canvas.translate(eyeX, 490);
      canvas.scale(1, eyeOpen);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 122, height: 148),
        eyeWhite,
      );
      canvas.drawCircle(const Offset(0, 16), 48, navy);
      canvas.drawCircle(
        const Offset(-15, 0),
        17,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        const Offset(13, 29),
        7,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
      canvas.restore();
    }

    final mouth = Path()
      ..moveTo(402, 592)
      ..quadraticBezierTo(500, 638, 598, 592)
      ..quadraticBezierTo(500, 738, 402, 592)
      ..close();
    canvas.drawPath(mouth, Paint()..color = const Color(0xFFB23B3B));
    canvas.save();
    canvas.clipPath(mouth);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(500, 708), width: 148, height: 92),
      Paint()..color = const Color(0xFFFF9098),
    );
    canvas.restore();

    _paintSparkles(canvas, reaction, const <Offset>[
      Offset(155, 275),
      Offset(850, 250),
      Offset(870, 610),
    ], const Color(0xFFFFF3A0));

    canvas.restore();
  }

  Path _roundedStar(Offset center, double outer, double inner) {
    final points = <Offset>[];
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -math.pi / 2 + i * math.pi / 5;
      points.add(
        center + Offset(math.cos(angle) * radius, math.sin(angle) * radius),
      );
    }

    const smooth = 0.24;
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final previous = points[(i - 1 + points.length) % points.length];
      final current = points[i];
      final next = points[(i + 1) % points.length];
      final entry = Offset.lerp(previous, current, smooth)!;
      final exit = Offset.lerp(current, next, smooth)!;
      if (i == 0) {
        path.moveTo(entry.dx, entry.dy);
      } else {
        path.lineTo(entry.dx, entry.dy);
      }
      path.quadraticBezierTo(current.dx, current.dy, exit.dx, exit.dy);
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) =>
      oldDelegate.reaction != reaction || oldDelegate.blink != blink;
}

/// A baby dinosaur wearing a cap, blinking and waving hello when tapped.
class DinoMascot extends StatelessWidget {
  const DinoMascot({
    super.key,
    required this.size,
    required this.entrance,
    required this.ambient,
    required this.entranceStart,
    required this.onTap,
    required this.reduceMotion,
    this.phase = 0,
  });

  final double size;
  final Animation<double> entrance;
  final Animation<double> ambient;
  final double entranceStart;
  final VoidCallback? onTap;
  final bool reduceMotion;
  final double phase;

  @override
  Widget build(BuildContext context) {
    return _MascotInteraction(
      size: size,
      entrance: entrance,
      ambient: ambient,
      entranceStart: entranceStart,
      onTap: onTap,
      reduceMotion: reduceMotion,
      phase: phase,
      label: 'Say hello to the baby dinosaur',
      builder: (context, reaction, blink) => CustomPaint(
        size: Size.square(size),
        painter: _DinoPainter(
          wave: math.sin(ambient.value * math.pi * 2 + phase),
          reaction: reaction,
          blink: blink,
        ),
      ),
    );
  }
}

class _DinoPainter extends CustomPainter {
  const _DinoPainter({
    required this.wave,
    required this.reaction,
    required this.blink,
  });

  final double wave;
  final double reaction;
  final double blink;

  static const _outline = Color(0xFF1C6E93);
  static const _bodyColors = <Color>[
    Color(0xFF83E0F7),
    Color(0xFF46B5E2),
    Color(0xFF2894C6),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.save();
    canvas.scale(s / 1000);

    final bodyShader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: _bodyColors,
    ).createShader(const Rect.fromLTWH(200, 90, 620, 900));
    final bodyFill = Paint()..shader = bodyShader;

    // Tail and feet sit behind the body silhouette.
    final tail = Path()
      ..moveTo(320, 850)
      ..cubicTo(225, 890, 165, 860, 150, 795);
    _strokeColor(canvas, tail, 100, _outline);
    _strokeShader(canvas, tail, 76, bodyShader);

    for (final footX in const <double>[360, 620]) {
      final foot = Rect.fromCenter(
        center: Offset(footX, 940),
        width: 214,
        height: 122,
      );
      canvas.drawOval(
        foot,
        Paint()
          ..color = _outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 30,
      );
      canvas.drawOval(foot, Paint()..color = const Color(0xFF51B9DD));
    }

    final body = Path()
      ..moveTo(300, 930)
      ..cubicTo(220, 880, 205, 700, 235, 560)
      ..cubicTo(245, 470, 240, 330, 275, 250)
      ..cubicTo(300, 150, 380, 105, 500, 105)
      ..cubicTo(620, 105, 700, 150, 725, 250)
      ..cubicTo(760, 330, 755, 470, 765, 560)
      ..cubicTo(795, 700, 780, 880, 700, 930)
      ..quadraticBezierTo(600, 975, 500, 970)
      ..quadraticBezierTo(400, 975, 300, 930)
      ..close();
    canvas.drawPath(body, Paint()..color = _outline);
    canvas.drawPath(body, bodyFill);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(500, 735), width: 338, height: 408),
      Paint()..color = const Color(0xFFDCFAEC).withValues(alpha: 0.96),
    );

    canvas.save();
    canvas.clipPath(body);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(375, 265), width: 246, height: 124),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.restore();

    // Stubby arms. A tap makes the greeting wave stronger.
    drawArm(
      canvas,
      Path()
        ..moveTo(272, 600)
        ..cubicTo(208, 642, 180, 684, 192, 732),
    );
    canvas.save();
    canvas.translate(744, 572);
    canvas.rotate(
      -0.25 + wave * 0.12 + math.sin(reaction * math.pi * 4) * 0.16,
    );
    drawArm(
      canvas,
      Path()
        ..moveTo(0, 0)
        ..cubicTo(95, -20, 165, -62, 205, -100),
    );
    canvas.restore();

    // Backward cap with a jaunty brim.
    final capDome = Path()
      ..moveTo(310, 254)
      ..cubicTo(318, 118, 662, 118, 670, 254)
      ..quadraticBezierTo(490, 282, 310, 254)
      ..close();
    canvas.drawPath(capDome, Paint()..color = const Color(0xFFC9650F));
    canvas.drawPath(
      capDome,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFCA57), Color(0xFFF2831D)],
        ).createShader(const Rect.fromLTWH(300, 110, 380, 170)),
    );

    canvas.save();
    canvas.translate(700, 264);
    canvas.rotate(0.3);
    final brim = Rect.fromCenter(center: Offset.zero, width: 168, height: 50);
    canvas.drawOval(
      brim,
      Paint()
        ..color = const Color(0xFFC9650F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20,
    );
    canvas.drawOval(brim, Paint()..color = const Color(0xFFF2831D));
    canvas.restore();

    canvas.drawCircle(
      const Offset(492, 136),
      26,
      Paint()..color = const Color(0xFFC9650F),
    );
    canvas.drawCircle(
      const Offset(492, 136),
      18,
      Paint()..color = const Color(0xFFFFD85B),
    );

    final blush = Paint()
      ..color = const Color(0xFFFFA2B5).withValues(alpha: 0.6);
    canvas.drawCircle(const Offset(314, 420), 46, blush);
    canvas.drawCircle(const Offset(686, 420), 46, blush);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(500, 448), width: 266, height: 142),
      Paint()..color = const Color(0xFFEAFCF4),
    );
    final nostril = Paint()..color = _outline.withValues(alpha: 0.9);
    canvas.drawCircle(const Offset(461, 416), 12, nostril);
    canvas.drawCircle(const Offset(539, 416), 12, nostril);

    final smile = Path()
      ..moveTo(450, 461)
      ..quadraticBezierTo(500, 518, 550, 461)
      ..quadraticBezierTo(500, 491, 450, 461)
      ..close();
    canvas.drawPath(smile, Paint()..color = const Color(0xFFB23B3B));
    canvas.save();
    canvas.clipPath(smile);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(500, 505), width: 80, height: 42),
      Paint()..color = const Color(0xFFFF929B),
    );
    canvas.restore();

    final eyeOpen = (1 - blink * 0.92).clamp(0.08, 1.0);
    final eyeWhite = Paint()..color = Colors.white;
    final navy = Paint()..color = AppColors.navy;
    for (final eyeX in const <double>[412, 588]) {
      canvas.save();
      canvas.translate(eyeX, 330);
      canvas.scale(1, eyeOpen);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 124, height: 146),
        eyeWhite,
      );
      canvas.drawCircle(const Offset(0, 16), 48, navy);
      canvas.drawCircle(
        const Offset(-15, 0),
        17,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        const Offset(13, 29),
        7,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
      canvas.restore();
    }

    _paintSparkles(canvas, reaction, const <Offset>[
      Offset(850, 355),
      Offset(935, 445),
      Offset(845, 510),
    ], const Color(0xFFFFF3A0));

    canvas.restore();
  }

  void _strokeColor(Canvas canvas, Path path, double width, Color color) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width
        ..color = color,
    );
  }

  void _strokeShader(Canvas canvas, Path path, double width, Shader shader) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width
        ..shader = shader,
    );
  }

  void drawArm(Canvas canvas, Path path) {
    _strokeColor(canvas, path, 104, _outline);
    _strokeShader(
      canvas,
      path,
      82,
      const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _bodyColors,
      ).createShader(const Rect.fromLTWH(180, 360, 760, 260)),
    );
  }

  @override
  bool shouldRepaint(_DinoPainter oldDelegate) =>
      oldDelegate.wave != wave ||
      oldDelegate.reaction != reaction ||
      oldDelegate.blink != blink;
}

/// The Rive-animated lion guide, with the same pop-in and tap-to-greet
/// behaviour as the other welcome mascots.
///
/// The lion animates itself (breathing, blinking, tail); [controller] lets the
/// screen make it wave. Until `lion.riv` loads, it takes up its space but draws
/// nothing, so the layout never jumps.
class LionGuide extends StatelessWidget {
  const LionGuide({
    super.key,
    required this.size,
    required this.entrance,
    required this.ambient,
    required this.entranceStart,
    required this.onTap,
    required this.reduceMotion,
    required this.controller,
    this.phase = 0,
  });

  /// Height of the lion's box; its width follows the artboard's 5:6 shape.
  final double size;
  final Animation<double> entrance;
  final Animation<double> ambient;
  final double entranceStart;
  final VoidCallback? onTap;
  final bool reduceMotion;
  final double phase;
  final LionMascotController controller;

  @override
  Widget build(BuildContext context) {
    return _MascotInteraction(
      size: size,
      entrance: entrance,
      ambient: ambient,
      entranceStart: entranceStart,
      onTap: onTap,
      reduceMotion: reduceMotion,
      phase: phase,
      label: 'Say hello to the friendly lion',
      builder: (context, reaction, blink) => SizedBox(
        width: size * 5 / 6,
        height: size,
        child: ExcludeSemantics(child: LionMascot(controller: controller)),
      ),
    );
  }
}

/// Shared entrance, idle float, blink timing and tap-to-greet behavior.
class _MascotInteraction extends StatefulWidget {
  const _MascotInteraction({
    required this.size,
    required this.entrance,
    required this.ambient,
    required this.entranceStart,
    required this.onTap,
    required this.reduceMotion,
    required this.phase,
    required this.label,
    required this.builder,
  });

  final double size;
  final Animation<double> entrance;
  final Animation<double> ambient;
  final double entranceStart;
  final VoidCallback? onTap;
  final bool reduceMotion;
  final double phase;
  final String label;
  final Widget Function(BuildContext, double reaction, double blink) builder;

  @override
  State<_MascotInteraction> createState() => _MascotInteractionState();
}

class _MascotInteractionState extends State<_MascotInteraction>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reaction;

  @override
  void initState() {
    super.initState();
    _reaction = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
  }

  @override
  void dispose() {
    _reaction.dispose();
    super.dispose();
  }

  void _greet() {
    if (!widget.reduceMotion) _reaction.forward(from: 0);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final pop = CurvedAnimation(
      parent: widget.entrance,
      curve: Interval(
        widget.entranceStart,
        (widget.entranceStart + 0.4).clamp(0.0, 1.0),
        curve: Curves.elasticOut,
      ),
    );
    final fade = CurvedAnimation(
      parent: widget.entrance,
      curve: Interval(
        widget.entranceStart,
        (widget.entranceStart + 0.12).clamp(0.0, 1.0),
        curve: Curves.easeOut,
      ),
    );

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        widget.entrance,
        widget.ambient,
        _reaction,
      ]),
      builder: (context, _) {
        final wave = widget.reduceMotion
            ? 0.0
            : math.sin(widget.ambient.value * math.pi * 2 + widget.phase);
        final blink = widget.reduceMotion
            ? 0.0
            : math
                  .pow(
                    math.cos(
                      widget.ambient.value * math.pi * 2 + widget.phase + 0.8,
                    ),
                    34,
                  )
                  .toDouble();
        final reaction = widget.reduceMotion ? 0.0 : _reaction.value;
        final reactionScale =
            1 +
            math.sin(reaction * math.pi * 2) * math.exp(-reaction * 3) * 0.1;
        final entranceScale = pop.value.clamp(0.0, 1.2);
        final lift = math.sin(reaction * math.pi) * widget.size * 0.09;

        return Opacity(
          opacity: fade.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, wave * widget.size * 0.018 + lift),
            child: Transform.rotate(
              angle:
                  wave * 0.045 +
                  math.sin(reaction * math.pi * 2) * (1 - reaction) * 0.06,
              child: Transform.scale(
                scale: entranceScale * reactionScale,
                child: Semantics(
                  button: true,
                  label: widget.label,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _greet,
                      child: widget.builder(context, reaction, blink),
                    ),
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

void _paintSparkles(
  Canvas canvas,
  double reaction,
  List<Offset> centers,
  Color color,
) {
  if (reaction <= 0 || reaction >= 1) return;
  final alpha = math.sin(reaction * math.pi);
  final paint = Paint()..color = color.withValues(alpha: alpha * 0.95);
  for (var i = 0; i < centers.length; i++) {
    final radius = (30 + i * 4) * (0.6 + reaction * 0.7);
    canvas.save();
    canvas.translate(centers[i].dx, centers[i].dy);
    canvas.rotate(reaction * math.pi * 2 + i);
    final sparkle = Path();
    for (var point = 0; point < 8; point++) {
      final r = point.isEven ? radius : radius * 0.28;
      final angle = -math.pi / 2 + point * math.pi / 4;
      final offset = Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (point == 0) {
        sparkle.moveTo(offset.dx, offset.dy);
      } else {
        sparkle.lineTo(offset.dx, offset.dy);
      }
    }
    sparkle.close();
    canvas.drawPath(sparkle, paint);
    canvas.restore();
  }
}
