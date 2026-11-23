import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class CelebrationOverlay extends StatelessWidget {
  const CelebrationOverlay({
    super.key,
    required this.starsEarned,
    required this.totalRounds,
    required this.onReplay,
    required this.onHome,
  });

  final int starsEarned;
  final int totalRounds;
  final VoidCallback onReplay;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.navy.withValues(alpha: 0.45),
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.8, end: 1),
          duration: const Duration(milliseconds: 500),
          curve: Curves.elasticOut,
          builder: (context, value, child) =>
              Transform.scale(scale: value, child: child),
          child: Container(
            margin: const EdgeInsets.all(24),
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(36),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: 0.25),
                  blurRadius: 40,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 64,
                  color: AppColors.sunny,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Great job!',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < totalRounds; i++)
                      Icon(
                        i < starsEarned
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: i < starsEarned
                            ? AppColors.star
                            : AppColors.navy.withValues(alpha: 0.15),
                        size: 34,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'You earned $starsEarned '
                  '${starsEarned == 1 ? 'star' : 'stars'}!',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onReplay,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.skyDeep,
                          foregroundColor: AppColors.white,
                          minimumSize: const Size.fromHeight(60),
                        ),
                        icon: const Icon(Icons.replay_rounded),
                        label: const Text('Again'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onHome,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.navy,
                          side: const BorderSide(
                            color: AppColors.navy,
                            width: 2,
                          ),
                          minimumSize: const Size.fromHeight(60),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.home_rounded),
                        label: const Text('Home'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
