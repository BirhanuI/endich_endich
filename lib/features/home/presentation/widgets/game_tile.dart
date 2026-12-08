import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../welcome/presentation/widgets/bubbly_text.dart';
import '../../game_catalog.dart';

class GameTile extends StatefulWidget {
  const GameTile({super.key, required this.entry, required this.onTap});

  final GameEntry entry;
  final VoidCallback onTap;

  @override
  State<GameTile> createState() => _GameTileState();
}

class _GameTileState extends State<GameTile> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;

    return LayoutBuilder(
      builder: (context, constraints) {
        final shortest = math.min(constraints.maxWidth, constraints.maxHeight);
        final compact = constraints.maxHeight > constraints.maxWidth * 0.9;
        final radius = BorderRadius.circular((shortest * 0.13).clamp(20, 34));
        final titleSize = (shortest * 0.105).clamp(18.0, 30.0);
        final titleColor = switch (entry.id) {
          'alphabet' => const Color(0xFFFFE483),
          'numbers' => const Color(0xFFF4E7FF),
          _ => AppColors.white,
        };

        return AnimatedScale(
          scale: _pressed ? 0.95 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: Semantics(
            button: true,
            label: entry.isLocked
                ? '${entry.label} games, coming soon'
                : '${entry.label} games',
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: radius,
                onTapDown: (_) => _setPressed(true),
                onTapUp: (_) => _setPressed(false),
                onTapCancel: () => _setPressed(false),
                onTap: widget.onTap,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: entry.colors,
                    ),
                    borderRadius: radius,
                    border: Border.all(color: AppColors.white, width: 5),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: entry.colors.last.withValues(alpha: 0.48),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: AppColors.navy.withValues(alpha: 0.14),
                        blurRadius: 4,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: Stack(
                      children: <Widget>[
                        Positioned(
                          top: -shortest * 0.22,
                          right: -shortest * 0.13,
                          child: _CardBubble(size: shortest * 0.58),
                        ),
                        Positioned(
                          bottom: -shortest * 0.28,
                          left: -shortest * 0.18,
                          child: _CardBubble(size: shortest * 0.68),
                        ),
                        Padding(
                          padding: EdgeInsets.all(shortest * 0.055),
                          child: Column(
                            children: <Widget>[
                              Center(
                                child: ExcludeSemantics(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: BubblyText(
                                      entry.label.toUpperCase(),
                                      color: titleColor,
                                      fontSize: titleSize,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: shortest * 0.018),
                              Expanded(
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.contain,
                                    child: ExcludeSemantics(
                                      child: _GameArtwork(
                                        id: entry.id,
                                        compact: compact,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

class _CardBubble extends StatelessWidget {
  const _CardBubble({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _GameArtwork extends StatelessWidget {
  const _GameArtwork({required this.id, required this.compact});

  final String id;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final unit = compact ? 72.0 : 88.0;
    final artwork = switch (id) {
      'alphabet' => _AlphabetArtwork(unit: unit),
      'numbers' => _NumbersArtwork(unit: unit),
      'words' => _WordsArtwork(unit: unit),
      'math' => _MathArtwork(unit: unit),
      _ => const SizedBox.shrink(),
    };

    return SizedBox(
      width: compact ? 280 : 380,
      height: compact ? 225 : 155,
      child: Center(
        child: FittedBox(fit: BoxFit.scaleDown, child: artwork),
      ),
    );
  }
}

class _AlphabetArtwork extends StatelessWidget {
  const _AlphabetArtwork({required this.unit});

  final double unit;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _BubbleLetter('A', AppColors.coral, unit, -0.08),
        SizedBox(width: unit * 0.08),
        _BubbleLetter('B', AppColors.sky, unit, 0.04),
        SizedBox(width: unit * 0.08),
        _BubbleLetter('C', AppColors.mint, unit, -0.03),
        SizedBox(width: unit * 0.16),
        _Apple(size: unit * 1.12),
      ],
    );
  }
}

class _NumbersArtwork extends StatelessWidget {
  const _NumbersArtwork({required this.unit});

  final double unit;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _BubbleLetter('1', AppColors.coral, unit, -0.1),
            SizedBox(width: unit * 0.1),
            _BubbleLetter('2', AppColors.sky, unit, 0.03),
            SizedBox(width: unit * 0.1),
            _BubbleLetter('3', AppColors.mint, unit, -0.04),
          ],
        ),
        Positioned(
          top: -unit * 0.42,
          right: -unit * 0.18,
          child: _Balloon(size: unit * 0.62),
        ),
        Positioned(
          bottom: -unit * 0.26,
          left: -unit * 0.16,
          child: _Sparkle(size: unit * 0.32),
        ),
      ],
    );
  }
}

class _WordsArtwork extends StatelessWidget {
  const _WordsArtwork({required this.unit});

  final double unit;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _LetterTile('C', unit * 0.78, -0.07),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: unit * 0.035),
          child: Icon(
            Icons.remove_rounded,
            color: Colors.white.withValues(alpha: 0.7),
            size: unit * 0.25,
          ),
        ),
        _LetterTile('A', unit * 0.78, 0.05),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: unit * 0.035),
          child: Icon(
            Icons.remove_rounded,
            color: Colors.white.withValues(alpha: 0.7),
            size: unit * 0.25,
          ),
        ),
        _LetterTile('T', unit * 0.78, -0.04),
        SizedBox(width: unit * 0.12),
        _Book(size: unit * 1.05),
      ],
    );
  }
}

class _MathArtwork extends StatelessWidget {
  const _MathArtwork({required this.unit});

  final double unit;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _BubbleLetter('1', AppColors.coral, unit * 0.9, -0.06),
        _MathSymbol('+', unit * 0.62),
        _BubbleLetter('1', AppColors.sky, unit * 0.9, 0.03),
        _MathSymbol('=', unit * 0.62),
        _BubbleLetter('2', AppColors.sunny, unit * 0.9, -0.03),
        SizedBox(width: unit * 0.12),
        _Apple(size: unit * 0.7),
      ],
    );
  }
}

class _BubbleLetter extends StatelessWidget {
  const _BubbleLetter(this.text, this.color, this.fontSize, this.tilt);

  final String text;
  final Color color;
  final double fontSize;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tilt,
      child: BubblyText(text, color: color, fontSize: fontSize),
    );
  }
}

class _MathSymbol extends StatelessWidget {
  const _MathSymbol(this.text, this.fontSize);

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: fontSize * 0.12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          height: 1,
          fontWeight: FontWeight.w900,
          color: AppColors.white,
          shadows: <Shadow>[
            Shadow(
              color: AppColors.navy.withValues(alpha: 0.35),
              offset: Offset(0, fontSize * 0.09),
            ),
          ],
        ),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile(this.letter, this.size, this.tilt);

  final String letter;
  final double size;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tilt,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFFFFE5AE), Color(0xFFE9AE62)],
          ),
          borderRadius: BorderRadius.circular(size * 0.18),
          border: Border.all(color: Colors.white, width: size * 0.07),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF80512F).withValues(alpha: 0.32),
              offset: Offset(0, size * 0.1),
              blurRadius: size * 0.08,
            ),
          ],
        ),
        child: Center(
          child: Text(
            letter,
            style: TextStyle(
              fontSize: size * 0.62,
              height: 1,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF93562F),
            ),
          ),
        ),
      ),
    );
  }
}

class _Apple extends StatelessWidget {
  const _Apple({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _ApplePainter());
  }
}

class _ApplePainter extends CustomPainter {
  const _ApplePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final body = Path()
      ..moveTo(50, 32)
      ..cubicTo(24, 14, 5, 38, 14, 68)
      ..cubicTo(22, 94, 42, 96, 50, 88)
      ..cubicTo(58, 96, 78, 94, 86, 68)
      ..cubicTo(95, 38, 76, 14, 50, 32)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFF7A68), Color(0xFFE93842)],
        ).createShader(const Rect.fromLTWH(8, 18, 84, 78)),
    );
    final stem = Path()
      ..moveTo(50, 32)
      ..quadraticBezierTo(49, 16, 58, 7);
    canvas.drawPath(
      stem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF80502D),
    );
    final leaf = Path()
      ..moveTo(55, 19)
      ..quadraticBezierTo(65, 1, 84, 9)
      ..quadraticBezierTo(78, 27, 55, 19)
      ..close();
    canvas.drawPath(leaf, Paint()..color = const Color(0xFF49B85D));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(34, 40), width: 10, height: 18),
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      const Offset(39, 65),
      3.5,
      Paint()..color = AppColors.navy,
    );
    canvas.drawCircle(
      const Offset(61, 65),
      3.5,
      Paint()..color = AppColors.navy,
    );
    final smile = Path()
      ..moveTo(41, 74)
      ..quadraticBezierTo(50, 81, 59, 74);
    canvas.drawPath(
      smile,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = AppColors.navy,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ApplePainter oldDelegate) => false;
}

class _Book extends StatelessWidget {
  const _Book({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size * 0.86), painter: _BookPainter());
  }
}

class _BookPainter extends CustomPainter {
  const _BookPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 110);
    final h = size.height / (size.width / 110);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, 8, 102, h - 10),
        const Radius.circular(9),
      ),
      Paint()..color = const Color(0xFFE74D62),
    );
    final left = Path()
      ..moveTo(12, 14)
      ..quadraticBezierTo(35, 9, 54, 20)
      ..lineTo(54, h - 15)
      ..quadraticBezierTo(34, h - 25, 12, h - 17)
      ..close();
    final right = Path()
      ..moveTo(98, 14)
      ..quadraticBezierTo(75, 9, 56, 20)
      ..lineTo(56, h - 15)
      ..quadraticBezierTo(76, h - 25, 98, h - 17)
      ..close();
    final pagePaint = Paint()..color = const Color(0xFFFFF9E9);
    canvas.drawPath(left, pagePaint);
    canvas.drawPath(right, pagePaint);
    canvas.drawLine(
      Offset(55, 20),
      Offset(55, h - 15),
      Paint()
        ..strokeWidth = 3
        ..color = const Color(0xFFD8C9AC),
    );
    for (var i = 0; i < 3; i++) {
      final y = 30.0 + i * 12;
      canvas.drawLine(
        Offset(21, y),
        Offset(44, y + 3),
        Paint()
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFB9A98C),
      );
      canvas.drawLine(
        Offset(66, y + 3),
        Offset(89, y),
        Paint()
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFB9A98C),
      );
    }
    canvas.drawCircle(Offset(33, h - 34), 3, Paint()..color = AppColors.navy);
    canvas.drawCircle(Offset(43, h - 34), 3, Paint()..color = AppColors.navy);
    final smile = Path()
      ..moveTo(33, h - 27)
      ..quadraticBezierTo(38, h - 22, 43, h - 27);
    canvas.drawPath(
      smile,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..color = AppColors.navy,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BookPainter oldDelegate) => false;
}

class _Balloon extends StatelessWidget {
  const _Balloon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 1.35),
      painter: _BalloonPainter(),
    );
  }
}

class _BalloonPainter extends CustomPainter {
  const _BalloonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 70);
    final h = size.height / (size.width / 70);
    final body = Path()
      ..moveTo(35, 7)
      ..cubicTo(6, 7, 2, 40, 15, 57)
      ..cubicTo(22, 67, 30, 69, 35, 64)
      ..cubicTo(40, 69, 48, 67, 55, 57)
      ..cubicTo(68, 40, 64, 7, 35, 7)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFF8B8E), Color(0xFFE9435D)],
        ).createShader(Rect.fromLTWH(4, 7, 62, 60)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(24, 24), width: 8, height: 15),
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );
    final string = Path()
      ..moveTo(35, 65)
      ..cubicTo(28, h - 18, 44, h - 9, 34, h);
    canvas.drawPath(
      string,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.7),
    );
    canvas.drawCircle(
      const Offset(29, 42),
      2.6,
      Paint()..color = AppColors.navy,
    );
    canvas.drawCircle(
      const Offset(41, 42),
      2.6,
      Paint()..color = AppColors.navy,
    );
    final smile = Path()
      ..moveTo(30, 49)
      ..quadraticBezierTo(35, 54, 40, 49);
    canvas.drawPath(
      smile,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = AppColors.navy,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BalloonPainter oldDelegate) => false;
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _SparklePainter());
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + radius * 0.25, center.dy - radius * 0.25)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx + radius * 0.25, center.dy + radius * 0.25)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - radius * 0.25, center.dy + radius * 0.25)
      ..lineTo(center.dx - radius, center.dy)
      ..lineTo(center.dx - radius * 0.25, center.dy - radius * 0.25)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFE783));
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => false;
}
