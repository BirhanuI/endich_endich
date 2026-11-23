import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/star_counter.dart';
import '../../../game/learning_deck.dart';
import '../../../game/learning_item.dart';
import '../pop_match_controller.dart';
import '../pop_match_state.dart';
import 'widgets/answer_card.dart';
import 'widgets/celebration_overlay.dart';
import 'widgets/prompt_bubble.dart';

class PopMatchScreen extends ConsumerWidget {
  const PopMatchScreen({super.key, required this.deck});

  final LearningDeck deck;

  static Route<void> route(LearningDeck deck) {
    return MaterialPageRoute<void>(
      builder: (_) => PopMatchScreen(deck: deck),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(popMatchProvider(deck));
    final controller = ref.read(popMatchProvider(deck).notifier);

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isTablet = constraints.maxWidth >= 700;
                final compactLandscape = constraints.maxHeight < 560 &&
                    constraints.maxWidth > constraints.maxHeight;
                final horizontal = isTablet ? 40.0 : 16.0;

                final topBar = _TopBar(
                  state: state,
                  onBack: () => Navigator.of(context).maybePop(),
                );

                final prompt = Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: PromptBubble(
                      key: ValueKey('prompt-${state.roundNumber}'),
                      prompt: state.round.prompt,
                      targetLabel: state.round.target.label,
                      onSpeak: controller.repeatPrompt,
                    ),
                  ),
                );

                final answers = _AnswerGrid(
                  state: state,
                  onTap: controller.tap,
                );

                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontal,
                    8,
                    horizontal,
                    isTablet ? 28 : 16,
                  ),
                  child: compactLandscape
                      ? Column(
                          children: [
                            topBar,
                            const SizedBox(height: 10),
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(right: 16),
                                      child: prompt,
                                    ),
                                  ),
                                  Expanded(flex: 6, child: answers),
                                ],
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            topBar,
                            SizedBox(height: isTablet ? 22 : 14),
                            prompt,
                            SizedBox(height: isTablet ? 26 : 18),
                            Expanded(child: answers),
                          ],
                        ),
                );
              },
            ),
          ),
          if (state.isFinished)
            Positioned.fill(
              child: CelebrationOverlay(
                starsEarned: state.starsEarned,
                totalRounds: state.totalRounds,
                onReplay: controller.replay,
                onHome: () => Navigator.of(context).maybePop(),
              ),
            ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.state, required this.onBack});

  final PopMatchState state;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _RoundIconButton(
          icon: Icons.arrow_back_rounded,
          label: 'Back to games',
          onTap: onBack,
        ),
        Expanded(
          child: Semantics(
            label: 'Round '
                '${math.min(state.roundNumber, state.totalRounds)} '
                'of ${state.totalRounds}',
            child: Center(child: _ProgressDots(state: state)),
          ),
        ),
        const StarCounter(compact: true),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.white,
        shape: const CircleBorder(),
        elevation: 3,
        shadowColor: AppColors.navy.withValues(alpha: 0.18),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 56,
            height: 56,
            child: Icon(icon, color: AppColors.navy, size: 28),
          ),
        ),
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.state});

  final PopMatchState state;

  @override
  Widget build(BuildContext context) {
    final completed = state.completedRounds;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < state.totalRounds; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == completed && !state.isFinished ? 26 : 12,
            height: 12,
            decoration: BoxDecoration(
              color: i < completed
                  ? AppColors.skyDeep
                  : i == completed && !state.isFinished
                      ? AppColors.sunny
                      : AppColors.navy.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
      ],
    );
  }
}

class _AnswerGrid extends StatelessWidget {
  const _AnswerGrid({required this.state, required this.onTap});

  final PopMatchState state;
  final ValueChanged<LearningItem> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;
        final options = state.round.options;
        final columns = constraints.maxWidth >= 780 ? 4 : 2;
        final rows = (options.length / columns).ceil();
        final widthPerCard =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final heightPerCard = constraints.maxHeight.isFinite
            ? (constraints.maxHeight - spacing * (rows - 1)) / rows
            : widthPerCard;
        final cardSize = math.max(
          56.0,
          math.min(math.min(widthPerCard, heightPerCard), 230.0),
        );

        // Cap the Wrap width so a height-clamped card size can never pack
        // more per row than the chosen column count (matters in split
        // landscape where height limits the card but width would fit 3+).
        final gridWidth = cardSize * columns + spacing * (columns - 1);

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: gridWidth),
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              alignment: WrapAlignment.center,
              runAlignment: WrapAlignment.center,
              children: [
                for (final item in options)
                  SizedBox(
                    width: cardSize,
                    height: cardSize,
                    child: AnswerCard(
                      key: ValueKey('card-${state.roundNumber}-${item.id}'),
                      item: item,
                      phase: state.phase,
                      isTapped: state.isTapped(item),
                      size: cardSize,
                      onTap: () => onTap(item),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
