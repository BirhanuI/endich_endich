import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class PromptBubble extends StatelessWidget {
  const PromptBubble({
    super.key,
    required this.prompt,
    required this.targetLabel,
    required this.onSpeak,
  });

  final String prompt;
  final String targetLabel;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 24, 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          _SpeakButton(onTap: onSpeak),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prompt,
                  key: const Key('game_prompt_text'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy.withValues(alpha: 0.6),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.6, end: 1),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) => Transform.scale(
                    scale: value,
                    alignment: Alignment.centerLeft,
                    child: child,
                  ),
                  child: Text(
                    targetLabel,
                    key: const Key('game_target_label'),
                    style: const TextStyle(
                      fontSize: 60,
                      fontWeight: FontWeight.w900,
                      color: AppColors.navy,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeakButton extends StatelessWidget {
  const _SpeakButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Hear the prompt again',
      child: Material(
        color: AppColors.sunny,
        shape: const CircleBorder(),
        elevation: 2,
        shadowColor: AppColors.navy.withValues(alpha: 0.25),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox(
            width: 68,
            height: 68,
            child: Icon(
              Icons.volume_up_rounded,
              size: 34,
              color: AppColors.navy,
            ),
          ),
        ),
      ),
    );
  }
}
