import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Big, glossy, glowing PLAY button sized for small hands.
class WelcomePlayButton extends StatefulWidget {
  const WelcomePlayButton({
    super.key,
    required this.entrance,
    required this.ambient,
    required this.onTap,
    required this.scale,
    required this.reduceMotion,
  });

  final Animation<double> entrance;
  final Animation<double> ambient;
  final VoidCallback onTap;
  final double scale;
  final bool reduceMotion;

  @override
  State<WelcomePlayButton> createState() => _WelcomePlayButtonState();
}

class _WelcomePlayButtonState extends State<WelcomePlayButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final pop = CurvedAnimation(
      parent: widget.entrance,
      curve: const Interval(0.72, 1.0, curve: Curves.elasticOut),
    );
    final fade = CurvedAnimation(
      parent: widget.entrance,
      curve: const Interval(0.72, 0.85, curve: Curves.easeOut),
    );

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        widget.entrance,
        widget.ambient,
      ]),
      builder: (context, _) {
        final glow = widget.reduceMotion
            ? 0.55
            : 0.5 + 0.5 * math.sin(widget.ambient.value * math.pi * 2);
        // A gentle heartbeat invites a tap while the screen is idle.
        final pulse = widget.reduceMotion
            ? 1.0
            : 1 +
                  0.025 *
                      math.sin(widget.ambient.value * math.pi * 2 * 4) *
                      widget.entrance.value;
        final scale = pop.value.clamp(0.0, 1.15) * pulse;
        final fontSize = 34.0 * widget.scale;

        return Opacity(
          opacity: fade.value.clamp(0.0, 1.0),
          child: Semantics(
            button: true,
            label: 'Play',
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: const Key('welcome_play_button'),
                customBorder: const StadiumBorder(),
                borderRadius: BorderRadius.circular(999),
                onTapDown: (_) => _setPressed(true),
                onTapCancel: () => _setPressed(false),
                onTap: widget.onTap,
                child: Transform.scale(
                  scale: scale,
                  child: AnimatedScale(
                    scale: _pressed ? 0.94 : 1,
                    duration: widget.reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 100),
                    curve: Curves.easeOut,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 220,
                        minHeight: 72,
                      ),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 44 * widget.scale,
                          vertical: 16 * widget.scale,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              Color(0xFFA3EE70),
                              Color(0xFF58BC30),
                            ],
                          ),
                          border: Border.all(
                            color: AppColors.white,
                            width: 5 * widget.scale,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: const Color(0xFF2F7A18),
                              offset: Offset(0, 9 * widget.scale),
                            ),
                            BoxShadow(
                              color: const Color(0xFF8BE95A)
                                  .withValues(alpha: 0.4 + 0.38 * glow),
                              blurRadius: 28 + 24 * glow,
                              spreadRadius: 2 + 7 * glow,
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              offset: Offset(0, 18 * widget.scale),
                              blurRadius: 28 * widget.scale,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: <Color>[
                                          Colors.white.withValues(alpha: 0.28),
                                          Colors.white.withValues(alpha: 0),
                                        ],
                                        stops: const <double>[0, 0.62],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    'PLAY',
                                    style: TextStyle(
                                      fontSize: fontSize,
                                      height: 1,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 2,
                                      color: AppColors.white,
                                      shadows: <Shadow>[
                                        Shadow(
                                          color: AppColors.navy.withValues(
                                            alpha: 0.4,
                                          ),
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 8 * widget.scale),
                                  Icon(
                                    Icons.play_arrow_rounded,
                                    color: AppColors.white,
                                    size: fontSize * 1.3,
                                    shadows: <Shadow>[
                                      Shadow(
                                        color: AppColors.navy.withValues(
                                          alpha: 0.4,
                                        ),
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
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
