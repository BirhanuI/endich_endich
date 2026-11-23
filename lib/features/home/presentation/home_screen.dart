import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/star_counter.dart';
import '../../pop_match/presentation/pop_match_screen.dart';
import '../game_catalog.dart';
import 'widgets/game_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned(
              top: -70,
              right: -50,
              child: _BackgroundBubble(
                color: AppColors.sunny,
                size: 190,
                opacity: 0.22,
              ),
            ),
            const Positioned(
              bottom: -90,
              left: -70,
              child: _BackgroundBubble(
                color: AppColors.sky,
                size: 240,
                opacity: 0.16,
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final columns = width >= 1000
                    ? 4
                    : width >= 660
                        ? 3
                        : 2;
                final padding = width >= 660 ? 32.0 : 18.0;

                return Padding(
                  padding: EdgeInsets.fromLTRB(padding, 16, padding, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _HomeHeader(),
                      const SizedBox(height: 22),
                      Expanded(
                        child: GridView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 24),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            mainAxisSpacing: 18,
                            crossAxisSpacing: 18,
                            childAspectRatio: columns == 2 ? 0.94 : 1.0,
                          ),
                          itemCount: GameCatalog.entries.length,
                          itemBuilder: (context, index) {
                            final entry = GameCatalog.entries[index];
                            return GameTile(
                              key: Key('game_tile_${entry.id}'),
                              entry: entry,
                              onTap: () => _openGame(context, ref, entry),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openGame(BuildContext context, WidgetRef ref, GameEntry entry) {
    final audio = ref.read(audioServiceProvider);
    final deck = entry.deck;

    if (entry.isLocked || deck == null) {
      unawaited(audio.playSfx(AudioService.lockedSfx));
      unawaited(HapticFeedback.selectionClick());
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            duration: Duration(milliseconds: 1400),
            content: Row(
              children: [
                Icon(
                  Icons.lock_clock_rounded,
                  color: AppColors.sunny,
                  size: 28,
                ),
                SizedBox(width: 10),
                Text('Coming soon!'),
              ],
            ),
          ),
        );
      return;
    }

    unawaited(audio.playSfx(AudioService.tapSfx));
    Navigator.of(context).push(PopMatchScreen.route(deck));
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.sunny, Color(0xFFFF9F1C)],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.sunny.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: AppColors.navy,
            size: 30,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Endich Endich',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.navy,
                  height: 1.05,
                ),
              ),
              Text(
                'Play & learn',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        const StarCounter(),
      ],
    );
  }
}

class _BackgroundBubble extends StatelessWidget {
  const _BackgroundBubble({
    required this.color,
    required this.size,
    required this.opacity,
  });

  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: opacity),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
