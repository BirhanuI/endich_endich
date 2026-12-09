import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/presentation/home_screen.dart';
import '../../mascot/lion_mascot.dart';
import 'widgets/welcome_backdrop.dart';
import 'widgets/welcome_details.dart';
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

/// Stacks a mascot above its ground shadow, tucking the shadow up under the
/// mascot's feet by [lift].
class _Grounded extends StatelessWidget {
  const _Grounded({
    required this.child,
    required this.shadow,
    required this.lift,
  });

  final Widget child;
  final Widget shadow;
  final double lift;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        child,
        Transform.translate(offset: Offset(0, -lift), child: shadow),
        SizedBox(height: lift * 0.4),
      ],
    );
  }
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _ambient;
  final LionMascotController _lion = LionMascotController();
  bool _launched = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();
    // The lion waves hello once everything else has popped in.
    _entrance.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_reduceMotion) _lion.wave();
    });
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

  void _greetLion() {
    _greetMascot();
    _lion.wave();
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
          final lionSize = starSize * 1.7;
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
                                _Grounded(
                                  shadow: MascotGroundShadow(
                                    width: starSize,
                                    entrance: _entrance,
                                    ambient: _ambient,
                                    entranceStart: 0.5,
                                    reduceMotion: _reduceMotion,
                                  ),
                                  lift: starSize * 0.05,
                                  child: StarMascot(
                                    key: const Key('welcome_star_mascot'),
                                    size: starSize,
                                    entrance: _entrance,
                                    ambient: _ambient,
                                    entranceStart: 0.5,
                                    onTap: _greetMascot,
                                    reduceMotion: _reduceMotion,
                                    phase: 0.0,
                                  ),
                                ),
                                SizedBox(width: starSize * 0.1),
                                // The lion is the hero in the middle. Its
                                // artboard carries its own ground shadow and
                                // some empty margin below the feet, so nudge it
                                // down to share the others' baseline.
                                Transform.translate(
                                  offset: Offset(0, lionSize * 0.07),
                                  child: LionGuide(
                                    key: const Key('welcome_lion_mascot'),
                                    size: lionSize,
                                    entrance: _entrance,
                                    ambient: _ambient,
                                    entranceStart: 0.44,
                                    onTap: _greetLion,
                                    reduceMotion: _reduceMotion,
                                    controller: _lion,
                                    phase: 0.9,
                                  ),
                                ),
                                SizedBox(width: starSize * 0.1),
                                _Grounded(
                                  shadow: MascotGroundShadow(
                                    width: dinoSize,
                                    entrance: _entrance,
                                    ambient: _ambient,
                                    entranceStart: 0.56,
                                    reduceMotion: _reduceMotion,
                                    phase: 1.8,
                                  ),
                                  lift: dinoSize * 0.05,
                                  child: DinoMascot(
                                    key: const Key('welcome_dino_mascot'),
                                    size: dinoSize,
                                    entrance: _entrance,
                                    ambient: _ambient,
                                    entranceStart: 0.56,
                                    onTap: _greetMascot,
                                    reduceMotion: _reduceMotion,
                                    phase: 1.8,
                                  ),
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
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  WelcomePlayButton(
                                    entrance: _entrance,
                                    ambient: _ambient,
                                    onTap: _startPlaying,
                                    scale: buttonScale,
                                    reduceMotion: _reduceMotion,
                                  ),
                                  if (height >= 480) ...<Widget>[
                                    SizedBox(height: 18 * buttonScale),
                                    WelcomeTagline(
                                      entrance: _entrance,
                                      scale: buttonScale,
                                    ),
                                  ],
                                ],
                              ),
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
