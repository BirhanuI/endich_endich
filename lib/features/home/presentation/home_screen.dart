import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../rewards/star_controller.dart';
import '../../welcome/presentation/widgets/bubbly_text.dart';
import '../../welcome/presentation/widgets/welcome_mascots.dart';
import '../game_catalog.dart';
import 'home_actions.dart';
import 'widgets/game_tile.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _ambient;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion == _reduceMotion) return;
    _reduceMotion = reduceMotion;
    if (reduceMotion) {
      _ambient
        ..stop()
        ..value = 0;
      _entrance.value = 1;
    } else {
      _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _ambient.dispose();
    super.dispose();
  }

  void _greetMascot() {
    unawaited(HapticFeedback.selectionClick());
  }

  void _showComingSoon(String label) {
    unawaited(HapticFeedback.selectionClick());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1400),
          content: Text('$label is coming soon!'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('home_screen'),
      backgroundColor: const Color(0xFF8EB9F7),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final shortest = math.min(width, height);
          final narrow = width < 600;
          final horizontal = (width * (narrow ? 0.045 : 0.075)).clamp(
            narrow ? 14.0 : 32.0,
            narrow ? 22.0 : 76.0,
          );
          final gap = (shortest * 0.028).clamp(12.0, 24.0);
          final headerHeight = (shortest * 0.23).clamp(112.0, 154.0);
          final footerHeight = narrow
              ? (height * 0.19).clamp(132.0, 184.0)
              : (shortest * 0.21).clamp(112.0, 154.0);

          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              const Positioned.fill(child: _HomeBackdrop()),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        children: <Widget>[
                          SizedBox(
                            height: headerHeight,
                            child: _HomeHeader(
                              width: width,
                              shortest: shortest,
                              narrow: narrow,
                            ),
                          ),
                          SizedBox(height: gap * 0.25),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: horizontal,
                              ),
                              child: Column(
                                children: <Widget>[
                                  Expanded(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        _gameTile(0),
                                        SizedBox(width: gap),
                                        _gameTile(1),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: gap),
                                  Expanded(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        _gameTile(2),
                                        SizedBox(width: gap),
                                        _gameTile(3),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            height: footerHeight,
                            child: _HomeFooter(
                              height: footerHeight,
                              narrow: narrow,
                              entrance: _entrance,
                              ambient: _ambient,
                              reduceMotion: _reduceMotion,
                              onMascotTap: _greetMascot,
                              onComingSoon: _showComingSoon,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _gameTile(int index) {
    final entry = GameCatalog.entries[index];
    return Expanded(
      child: GameTile(
        key: Key('game_tile_${entry.id}'),
        entry: entry,
        onTap: () => openGameEntry(context, ref, entry),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.width,
    required this.shortest,
    required this.narrow,
  });

  final double width;
  final double shortest;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final logoWidth = narrow
        ? math.min(width * 0.62, 250.0)
        : (shortest * 0.5).clamp(280.0, 390.0);

    return Stack(
      alignment: Alignment.topCenter,
      children: <Widget>[
        Center(
          child: Padding(
            padding: EdgeInsets.only(right: narrow ? 34 : 0),
            child: SizedBox(
              width: logoWidth,
              child: _HomeLogo(fontSize: logoWidth * 0.155),
            ),
          ),
        ),
        Positioned(
          top: narrow ? 0 : 8,
          right: narrow ? 0 : 14,
          child: _StarRewardBadge(size: narrow ? 84 : 108),
        ),
      ],
    );
  }
}

class _HomeLogo extends StatelessWidget {
  const _HomeLogo({required this.fontSize});

  final double fontSize;

  static const _letters = <String>['E', 'N', 'D', 'I', 'C', 'H'];
  static const _colors = <Color>[
    AppColors.coral,
    AppColors.sunny,
    AppColors.sky,
    AppColors.bubblegum,
    AppColors.mint,
    AppColors.grape,
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: 'Endich Endich',
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[_logoRow(false), _logoRow(true)],
          ),
        ),
      ),
    );
  }

  Widget _logoRow(bool punctuation) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < _letters.length; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: fontSize * 0.015),
            child: Transform.rotate(
              angle: (i.isEven ? -0.035 : 0.025),
              child: BubblyText(
                _letters[i],
                color: _colors[i],
                fontSize: fontSize,
              ),
            ),
          ),
        if (punctuation)
          Padding(
            padding: EdgeInsets.only(left: fontSize * 0.02),
            child: BubblyText('!', color: AppColors.coral, fontSize: fontSize),
          ),
      ],
    );
  }
}

class _StarRewardBadge extends ConsumerWidget {
  const _StarRewardBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stars = ref.watch(totalStarsProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: '$stars stars earned',
      child: CustomPaint(
        size: Size.square(size),
        painter: _StarBadgePainter(),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.star_rounded,
                    color: AppColors.navy,
                    size: size * 0.27,
                  ),
                  SizedBox(width: size * 0.035),
                  AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 260),
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: Text(
                      '$stars',
                      key: ValueKey(stars),
                      style: TextStyle(
                        fontSize: size * 0.3,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StarBadgePainter extends CustomPainter {
  const _StarBadgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = _roundedStar(size);
    canvas.save();
    canvas.translate(0, size.height * 0.055);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFB96B00).withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.restore();
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.055
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFD88900),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFFFF59A),
            Color(0xFFFFD341),
            Color(0xFFFFAC00),
          ],
        ).createShader(path.getBounds()),
    );
    canvas.drawCircle(
      Offset(size.width * 0.35, size.height * 0.27),
      size.width * 0.055,
      Paint()..color = Colors.white.withValues(alpha: 0.72),
    );
  }

  Path _roundedStar(Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = size.shortestSide * 0.46;
    final inner = outer * 0.48;
    final points = <Offset>[
      for (var i = 0; i < 10; i++)
        center +
            Offset(
              math.cos(-math.pi / 2 + i * math.pi / 5) *
                  (i.isEven ? outer : inner),
              math.sin(-math.pi / 2 + i * math.pi / 5) *
                  (i.isEven ? outer : inner),
            ),
    ];
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final previous = points[(i - 1 + points.length) % points.length];
      final current = points[i];
      final next = points[(i + 1) % points.length];
      final entry = Offset.lerp(previous, current, 0.24)!;
      final exit = Offset.lerp(current, next, 0.24)!;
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
  bool shouldRepaint(_StarBadgePainter oldDelegate) => false;
}

class _HomeFooter extends StatelessWidget {
  const _HomeFooter({
    required this.height,
    required this.narrow,
    required this.entrance,
    required this.ambient,
    required this.reduceMotion,
    required this.onMascotTap,
    required this.onComingSoon,
  });

  final double height;
  final bool narrow;
  final Animation<double> entrance;
  final Animation<double> ambient;
  final bool reduceMotion;
  final VoidCallback onMascotTap;
  final ValueChanged<String> onComingSoon;

  @override
  Widget build(BuildContext context) {
    final dinoSize = narrow
        ? (height * 0.68).clamp(96.0, 124.0)
        : (height * 1.04).clamp(102.0, 158.0);
    final starSize = narrow
        ? (height * 0.62).clamp(92.0, 116.0)
        : (height * 0.96).clamp(96.0, 148.0);

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned(
          left: narrow ? 0 : 18,
          bottom: 0,
          child: _CornerAction(
            buttonKey: const Key('home_parents_button'),
            label: 'PARENTS',
            icon: Icons.lock_rounded,
            colors: const [Color(0xFF69D8FF), Color(0xFF279DDD)],
            narrow: narrow,
            onTap: () => onComingSoon('Parents'),
          ),
        ),
        Positioned(
          right: narrow ? 0 : 18,
          bottom: 0,
          child: _CornerAction(
            buttonKey: const Key('home_stickers_button'),
            label: 'STICKERS',
            icon: Icons.card_giftcard_rounded,
            colors: const [Color(0xFFB79AFF), Color(0xFF7A55E8)],
            narrow: narrow,
            onTap: () => onComingSoon('Stickers'),
          ),
        ),
        Positioned(
          left: narrow ? 70 : 74,
          bottom: narrow ? 22 : 30,
          child: DinoMascot(
            key: const Key('home_dino_mascot'),
            size: dinoSize,
            entrance: entrance,
            ambient: ambient,
            entranceStart: 0.2,
            onTap: onMascotTap,
            reduceMotion: reduceMotion,
            phase: 1.8,
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Transform.translate(
            offset: Offset(narrow ? 24 : 0, 0),
            child: Padding(
              padding: EdgeInsets.only(bottom: narrow ? 0 : 4),
              child: StarMascot(
                key: const Key('home_star_mascot'),
                size: starSize,
                entrance: entrance,
                ambient: ambient,
                entranceStart: 0.12,
                onTap: onMascotTap,
                reduceMotion: reduceMotion,
                phase: 0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CornerAction extends StatelessWidget {
  const _CornerAction({
    required this.buttonKey,
    required this.label,
    required this.icon,
    required this.colors,
    required this.narrow,
    required this.onTap,
  });

  final String label;
  final Key buttonKey;
  final IconData icon;
  final List<Color> colors;
  final bool narrow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final diameter = narrow ? 58.0 : 68.0;

    return Semantics(
      button: true,
      label: '$label, coming soon',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Material(
            color: Colors.transparent,
            child: Container(
              width: diameter,
              height: diameter,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: colors.last.withValues(alpha: 0.4),
                    blurRadius: 14,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: InkWell(
                key: buttonKey,
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: Icon(
                  icon,
                  color: AppColors.white,
                  size: diameter * 0.46,
                ),
              ),
            ),
          ),
          SizedBox(height: narrow ? 3 : 5),
          ExcludeSemantics(
            child: Text(
              label,
              style: TextStyle(
                fontSize: narrow ? 10 : 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
                color: AppColors.navy,
                shadows: const <Shadow>[
                  Shadow(color: Colors.white, offset: Offset(0, 1)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeBackdrop extends StatelessWidget {
  const _HomeBackdrop();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(painter: _HomeBackdropPainter());
  }
}

class _HomeBackdropPainter extends CustomPainter {
  const _HomeBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sky = Rect.fromLTWH(0, 0, w, h);

    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF6E68ED),
            Color(0xFF67A4F6),
            Color(0xFF9DC7FF),
            Color(0xFFD7CEFF),
          ],
          stops: <double>[0, 0.36, 0.68, 1],
        ).createShader(sky),
    );

    final glowCenter = Offset(w * 0.5, h * 0.26);
    canvas.drawCircle(
      glowCenter,
      math.max(w * 0.34, h * 0.36),
      Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                Colors.white.withValues(alpha: 0.26),
                Colors.white.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(
                center: glowCenter,
                radius: math.max(w * 0.34, h * 0.36),
              ),
            ),
    );

    _cloud(canvas, Offset(w * 0.07, h * 0.12), w * 0.075, 0.96);
    _cloud(canvas, Offset(w * 0.9, h * 0.1), w * 0.065, 0.94);
    _cloud(canvas, Offset(w * 0.53, h * 0.045), w * 0.045, 0.62);
    _cloud(canvas, Offset(w * 0.015, h * 0.47), w * 0.06, 0.84);
    _cloud(canvas, Offset(w * 0.985, h * 0.45), w * 0.06, 0.84);

    _confetti(canvas, w, h);
    _bubbles(canvas, w, h);
    _sparkles(canvas, w, h);
    _hills(canvas, w, h);
    _trail(canvas, w, h);
    _trees(canvas, w, h);
  }

  void _cloud(Canvas canvas, Offset center, double unit, double opacity) {
    final paint = Paint()..color = Colors.white.withValues(alpha: opacity);
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(0, unit * 0.2),
        width: unit * 2.7,
        height: unit * 0.88,
      ),
      paint,
    );
    canvas.drawCircle(center - Offset(unit * 0.75, 0), unit * 0.56, paint);
    canvas.drawCircle(center - Offset(0, unit * 0.28), unit * 0.8, paint);
    canvas.drawCircle(
      center + Offset(unit * 0.78, unit * 0.02),
      unit * 0.58,
      paint,
    );
  }

  void _confetti(Canvas canvas, double w, double h) {
    const colors = <Color>[
      Color(0xFFFF6F8D),
      Color(0xFFFFD34E),
      Color(0xFF54D6A1),
      Color(0xFF65C9FF),
      Color(0xFFB18AFF),
    ];
    for (var i = 0; i < 28; i++) {
      final x = (0.035 + (i * 0.173) % 0.93) * w;
      final y = (0.035 + (i * 0.137) % 0.6) * h;
      final pieceSize = 4 + (i % 4) * 1.8;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(i * 0.71);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: pieceSize,
            height: pieceSize * 1.55,
          ),
          const Radius.circular(2),
        ),
        Paint()..color = colors[i % colors.length].withValues(alpha: 0.9),
      );
      canvas.restore();
    }
  }

  void _bubbles(Canvas canvas, double w, double h) {
    const bubbles = <Offset>[
      Offset(0.15, 0.2),
      Offset(0.2, 0.34),
      Offset(0.82, 0.26),
      Offset(0.88, 0.38),
      Offset(0.72, 0.08),
      Offset(0.29, 0.065),
      Offset(0.075, 0.59),
      Offset(0.93, 0.61),
    ];
    for (var i = 0; i < bubbles.length; i++) {
      final center = Offset(bubbles[i].dx * w, bubbles[i].dy * h);
      final radius = 8 + (i % 3) * 5;
      canvas.drawCircle(
        center,
        radius.toDouble(),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.09)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      canvas.drawCircle(
        center - Offset(radius * 0.28, radius * 0.3),
        radius * 0.19,
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );
    }
  }

  void _sparkles(Canvas canvas, double w, double h) {
    const centers = <Offset>[
      Offset(0.36, 0.13),
      Offset(0.65, 0.17),
      Offset(0.93, 0.26),
      Offset(0.055, 0.31),
      Offset(0.76, 0.52),
      Offset(0.24, 0.55),
    ];
    for (var i = 0; i < centers.length; i++) {
      final center = Offset(centers[i].dx * w, centers[i].dy * h);
      final radius = 6 + (i % 3) * 3;
      final path = Path()
        ..moveTo(center.dx, center.dy - radius)
        ..lineTo(center.dx + radius * 0.28, center.dy - radius * 0.28)
        ..lineTo(center.dx + radius, center.dy)
        ..lineTo(center.dx + radius * 0.28, center.dy + radius * 0.28)
        ..lineTo(center.dx, center.dy + radius)
        ..lineTo(center.dx - radius * 0.28, center.dy + radius * 0.28)
        ..lineTo(center.dx - radius, center.dy)
        ..lineTo(center.dx - radius * 0.28, center.dy - radius * 0.28)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = Colors.white.withValues(alpha: 0.78),
      );
    }
  }

  void _hills(Canvas canvas, double w, double h) {
    final far = Path()
      ..moveTo(0, h * 0.77)
      ..cubicTo(w * 0.18, h * 0.68, w * 0.34, h * 0.73, w * 0.52, h * 0.75)
      ..cubicTo(w * 0.73, h * 0.78, w * 0.86, h * 0.67, w, h * 0.72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(far, Paint()..color = const Color(0xFF8ED96E));

    final middle = Path()
      ..moveTo(0, h * 0.84)
      ..cubicTo(w * 0.2, h * 0.73, w * 0.39, h * 0.82, w * 0.59, h * 0.82)
      ..cubicTo(w * 0.79, h * 0.83, w * 0.9, h * 0.75, w, h * 0.8)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(middle, Paint()..color = const Color(0xFF58BE65));

    final near = Path()
      ..moveTo(0, h * 0.93)
      ..cubicTo(w * 0.25, h * 0.83, w * 0.42, h * 0.92, w * 0.62, h * 0.9)
      ..cubicTo(w * 0.82, h * 0.88, w * 0.91, h * 0.91, w, h * 0.87)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(near, Paint()..color = const Color(0xFF38A85A));
  }

  void _trail(Canvas canvas, double w, double h) {
    final path = Path()
      ..moveTo(w * 0.47, h)
      ..cubicTo(w * 0.42, h * 0.92, w * 0.62, h * 0.89, w * 0.56, h * 0.82)
      ..cubicTo(w * 0.49, h * 0.75, w * 0.58, h * 0.73, w * 0.54, h * 0.7);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(w * 0.075, 34)
        ..color = const Color(0xFFFFE6A3),
    );
  }

  void _trees(Canvas canvas, double w, double h) {
    for (final spec in const <Offset>[
      Offset(0.07, 0.82),
      Offset(0.19, 0.87),
      Offset(0.84, 0.84),
      Offset(0.94, 0.8),
    ]) {
      final x = spec.dx * w;
      final y = spec.dy * h;
      final scale = math.min(w, h) / 700;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, y + 12 * scale),
            width: 10 * scale,
            height: 32 * scale,
          ),
          Radius.circular(4 * scale),
        ),
        Paint()..color = const Color(0xFF96633D),
      );
      canvas.drawCircle(
        Offset(x, y - 8 * scale),
        24 * scale,
        Paint()..color = const Color(0xFF2F9B58),
      );
      canvas.drawCircle(
        Offset(x - 14 * scale, y + 2 * scale),
        17 * scale,
        Paint()..color = const Color(0xFF43B768),
      );
      canvas.drawCircle(
        Offset(x + 14 * scale, y + 2 * scale),
        17 * scale,
        Paint()..color = const Color(0xFF43B768),
      );
    }
  }

  @override
  bool shouldRepaint(_HomeBackdropPainter oldDelegate) => false;
}
