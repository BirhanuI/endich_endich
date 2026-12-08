import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/presentation/home_screen.dart';
import 'widgets/welcome_backdrop.dart';
import 'widgets/welcome_glyphs.dart';
import 'widgets/welcome_mascots.dart';
import 'widgets/welcome_play_button.dart';
import 'widgets/welcome_title.dart';

/// Animated entrance screen shown before the home screen.
///
/// Everything animates in on one staggered timeline, then the scene keeps
/// breathing (clouds, bubbles, bobbing letters) until PLAY is tapped.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _ambient;
  bool _launched = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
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

  void _startPlaying() {
    if (_launched) return;
    _launched = true;
    unawaited(ref.read(audioServiceProvider).playSfx(AudioService.tapSfx));
    unawaited(HapticFeedback.selectionClick());
    Navigator.of(context).pushReplacement(_homeRoute());
  }

  void _greetMascot() {
    unawaited(ref.read(audioServiceProvider).playSfx(AudioService.tapSfx));
    unawaited(HapticFeedback.selectionClick());
  }

  Route<void> _homeRoute() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return PageRouteBuilder<void>(
      transitionDuration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 520),
      pageBuilder: (context, animation, secondaryAnimation) =>
          const HomeScreen(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (reduceMotion) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('welcome_screen'),
      backgroundColor: AppColors.cream,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final shortest = math.min(width, height);

          final titleFont = (shortest * 0.2).clamp(40.0, 150.0);
          final starSize = (shortest * 0.28).clamp(92.0, 225.0);
          final dinoSize = starSize * 1.12;
          final glyphFont = (shortest * 0.052).clamp(20.0, 46.0);
          final buttonScale = (shortest / 650).clamp(0.82, 1.25);

          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              AnimatedBuilder(
                animation: _entrance,
                builder: (context, child) => Opacity(
                  opacity: const Interval(0, 0.3).transform(_entrance.value),
                  child: child,
                ),
                child: WelcomeBackdrop(ambient: _ambient),
              ),
              WelcomeGlyphs(
                entrance: _entrance,
                ambient: _ambient,
                fontSize: glyphFont,
                reduceMotion: _reduceMotion,
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.04,
                    vertical: height * 0.02,
                  ),
                  child: Column(
                    children: <Widget>[
                      Expanded(
                        flex: 42,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: WelcomeTitle(
                            entrance: _entrance,
                            ambient: _ambient,
                            fontSize: titleFont,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 50,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                StarMascot(
                                  key: const Key('welcome_star_mascot'),
                                  size: starSize,
                                  entrance: _entrance,
                                  ambient: _ambient,
                                  entranceStart: 0.5,
                                  onTap: _greetMascot,
                                  reduceMotion: _reduceMotion,
                                  phase: 0.0,
                                ),
                                SizedBox(width: starSize * 0.2),
                                DinoMascot(
                                  key: const Key('welcome_dino_mascot'),
                                  size: dinoSize,
                                  entrance: _entrance,
                                  ambient: _ambient,
                                  entranceStart: 0.56,
                                  onTap: _greetMascot,
                                  reduceMotion: _reduceMotion,
                                  phase: 1.8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 48,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: EdgeInsets.only(top: height * 0.045),
                            child: WelcomePlayButton(
                              entrance: _entrance,
                              ambient: _ambient,
                              onTap: _startPlaying,
                              scale: buttonScale,
                              reduceMotion: _reduceMotion,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
