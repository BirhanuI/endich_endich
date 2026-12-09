import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Soft oval that grounds a mascot on the hill so it no longer floats.
///
/// It breathes in sync with the mascot's idle bob: the further the mascot
/// rises, the smaller and fainter the shadow gets.
class MascotGroundShadow extends StatelessWidget {
  const MascotGroundShadow({
    super.key,
    required this.width,
    required this.entrance,
    required this.ambient,
    required this.entranceStart,
    required this.reduceMotion,
    this.phase = 0,
  });

  final double width;
  final Animation<double> entrance;
  final Animation<double> ambient;
  final double entranceStart;
  final bool reduceMotion;
  final double phase;

  @override
  Widget build(BuildContext context) {
    final appear = CurvedAnimation(
      parent: entrance,
      curve: Interval(entranceStart, entranceStart + 0.2, curve: Curves.easeOut),
    );
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[entrance, ambient]),
          builder: (context, _) {
            final wave = reduceMotion
                ? 0.0
                : math.sin(ambient.value * math.pi * 2 * 3 + phase);
            final breathe = 1 - 0.07 * wave;
            return Opacity(
              opacity: appear.value.clamp(0.0, 1.0),
              child: Container(
                width: width * 0.72 * breathe,
                height: width * 0.12 * breathe,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.navy.withValues(alpha: 0.26 - 0.05 * wave),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Small pill under the PLAY button saying what the app is about.
class WelcomeTagline extends StatelessWidget {
  const WelcomeTagline({
    super.key,
    required this.entrance,
    required this.scale,
  });

  final Animation<double> entrance;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(
      parent: entrance,
      curve: const Interval(0.82, 1.0, curve: Curves.easeOut),
    );
    return AnimatedBuilder(
      animation: fade,
      builder: (context, child) => Opacity(
        opacity: fade.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - fade.value) * 12),
          child: child,
        ),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 20 * scale,
          vertical: 8 * scale,
        ),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(999),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.14),
              offset: const Offset(0, 4),
              blurRadius: 10,
            ),
          ],
        ),
        child: Text(
          'Learn ABC & 123, collect stars!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17 * scale,
            height: 1.1,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
          ),
        ),
      ),
    );
  }
}
