import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../game/learning_item.dart';
import '../../pop_match_state.dart';

class AnswerCard extends StatefulWidget {
  const AnswerCard({
    super.key,
    required this.item,
    required this.phase,
    required this.isTapped,
    required this.size,
    required this.onTap,
  });

  final LearningItem item;
  final PopPhase phase;
  final bool isTapped;
  final double size;
  final VoidCallback onTap;

  @override
  State<AnswerCard> createState() => _AnswerCardState();
}

class _AnswerCardState extends State<AnswerCard>
    with TickerProviderStateMixin {
  late final AnimationController _idle;
  late final AnimationController _react;
  bool _pressed = false;

  bool get _isCorrectReveal =>
      widget.phase == PopPhase.correct && widget.isTapped;
  bool get _isWrongReveal =>
      widget.phase == PopPhase.wrong && widget.isTapped;

  String get _semanticsLabel => switch (widget.item.kind) {
        LearningKind.letter => 'Letter ${widget.item.label}',
        LearningKind.number => 'Number ${widget.item.label}',
        LearningKind.word => widget.item.label,
      };

  @override
  void initState() {
    super.initState();
    final phaseOffset = widget.item.label.codeUnitAt(0) % 4;
    _idle = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1400 + phaseOffset * 130),
    )..repeat(reverse: true);
    _react = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
  }

  @override
  void didUpdateWidget(covariant AnswerCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    final becameCorrect =
        _isCorrectReveal && oldWidget.phase != PopPhase.correct;
    final becameWrong = _isWrongReveal && oldWidget.phase != PopPhase.wrong;

    if (becameCorrect) {
      _idle.stop();
      _react.duration = const Duration(milliseconds: 650);
      _react.forward(from: 0);
    } else if (becameWrong) {
      _react.duration = const Duration(milliseconds: 520);
      _react.forward(from: 0);
    } else if (widget.phase == PopPhase.playing &&
        oldWidget.phase != PopPhase.playing &&
        !_idle.isAnimating) {
      _idle.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _react.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.item.accentColor;
    final foreground = AppColors.onColor(accent);
    final radius = widget.size * 0.24;
    final borderWidth =
        math.max(3.0, math.min(6.0, widget.size * 0.035));

    return AnimatedBuilder(
      animation: Listenable.merge([_idle, _react]),
      builder: (context, _) {
        final idleScale = 1 + _idle.value * 0.02;
        var scale = idleScale;
        var dx = 0.0;
        var angle = 0.0;

        final t = _react.value;
        if (_isCorrectReveal) {
          final bounce = math.sin(t * math.pi);
          scale = idleScale * (1 + 0.16 * bounce);
          angle = math.sin(t * math.pi * 2) * 0.02 * (1 - t);
        } else if (_isWrongReveal) {
          final damping = 1 - t;
          dx = math.sin(t * math.pi * 5) * 18 * damping;
          angle = math.sin(t * math.pi * 5) * 0.03 * damping;
        }

        if (_pressed) {
          scale *= 0.95;
        }

        return AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity:
              widget.phase == PopPhase.correct && !widget.isTapped ? 0.55 : 1,
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: Transform.rotate(
              angle: angle,
              child: Transform.scale(
                scale: scale,
                child: Semantics(
                  button: true,
                  label: _semanticsLabel,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (_) => setState(() => _pressed = true),
                    onTapUp: (_) => setState(() => _pressed = false),
                    onTapCancel: () => setState(() => _pressed = false),
                    onTap: widget.onTap,
                    child: _cardFace(
                      accent: accent,
                      foreground: foreground,
                      radius: radius,
                      borderWidth: borderWidth,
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

  Widget _cardFace({
    required Color accent,
    required Color foreground,
    required double radius,
    required double borderWidth,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent, AppColors.deepen(accent)],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.white, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.4),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - borderWidth),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: widget.size * 0.08,
              left: widget.size * 0.12,
              child: Container(
                width: widget.size * 0.28,
                height: widget.size * 0.1,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Center(
              child: Text(
                widget.item.label,
                style: TextStyle(
                  fontSize: widget.size * 0.42,
                  fontWeight: FontWeight.w900,
                  color: foreground,
                  height: 1,
                ),
              ),
            ),
            if (_isCorrectReveal)
              Positioned(
                top: widget.size * 0.06,
                right: widget.size * 0.06,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) =>
                      Transform.scale(scale: value, child: child),
                  child: Container(
                    padding: EdgeInsets.all(widget.size * 0.03),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.star_rounded,
                      color: AppColors.star,
                      size: widget.size * 0.18,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
