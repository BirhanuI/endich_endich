import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

import '../../features/rewards/star_controller.dart';
import '../theme/app_colors.dart';

class StarCounter extends ConsumerStatefulWidget {
  const StarCounter({super.key, this.compact = false});

  final bool compact;

  @override
  ConsumerState<StarCounter> createState() => _StarCounterState();
}

class _StarCounterState extends ConsumerState<StarCounter> {
  File? _starFile;
  RiveWidgetController? _starController;
  ViewModelInstance? _starInstance;

  @override
  void initState() {
    super.initState();
    _loadStar();
  }

  Future<void> _loadStar() async {
    try {
      final file = await File.asset(
        'assets/rive/star_pop.riv',
        riveFactory: Factory.flutter,
      );
      if (file == null) return;
      final controller = RiveWidgetController(file);
      final instance = controller.dataBind(const AutoBind());
      if (!mounted) {
        instance.dispose();
        controller.dispose();
        file.dispose();
        return;
      }
      setState(() {
        _starFile = file;
        _starController = controller;
        _starInstance = instance;
      });
    } catch (error) {
      // Rive is decorative here; keep the static icon when it cannot load.
      debugPrint('Rive star unavailable: $error');
    }
  }

  @override
  void dispose() {
    _starInstance?.dispose();
    _starController?.dispose();
    _starFile?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stars = ref.watch(totalStarsProvider);
    ref.listen<int>(totalStarsProvider, (previous, next) {
      if (previous != null && next > previous) {
        _starInstance?.trigger('pop')?.trigger();
      }
    });

    final starSize = widget.compact ? 26.0 : 30.0;
    final controller = _starController;

    return Semantics(
      label: '$stars stars earned',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 14 : 18,
          vertical: widget.compact ? 8 : 10,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: starSize,
              child: controller != null
                  ? RiveWidget(controller: controller, fit: Fit.contain)
                  : Icon(
                      Icons.star_rounded,
                      color: AppColors.star,
                      size: starSize,
                    ),
            ),
            const SizedBox(width: 6),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Text(
                '$stars',
                key: ValueKey(stars),
                style: TextStyle(
                  fontSize: widget.compact ? 19 : 23,
                  fontWeight: FontWeight.w900,
                  color: AppColors.navy,
                  height: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
