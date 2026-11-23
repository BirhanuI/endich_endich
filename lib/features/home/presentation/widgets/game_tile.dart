import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../game_catalog.dart';

class GameTile extends StatefulWidget {
  const GameTile({super.key, required this.entry, required this.onTap});

  final GameEntry entry;
  final VoidCallback onTap;

  @override
  State<GameTile> createState() => _GameTileState();
}

class _GameTileState extends State<GameTile> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;

    return LayoutBuilder(
      builder: (context, constraints) {
        final shortest = math.min(constraints.maxWidth, constraints.maxHeight);
        final radius = BorderRadius.circular(shortest * 0.22);
        final iconSize = shortest * 0.32;

        return AnimatedScale(
          scale: _pressed ? 0.94 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Semantics(
            button: true,
            label: entry.isLocked
                ? '${entry.label} games, coming soon'
                : '${entry.label} games',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _setPressed(true),
              onTapUp: (_) => _setPressed(false),
              onTapCancel: () => _setPressed(false),
              onTap: widget.onTap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: entry.colors,
                  ),
                  borderRadius: radius,
                  boxShadow: [
                    BoxShadow(
                      color: entry.colors.last.withValues(alpha: 0.38),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: radius,
                  child: Stack(
                    children: [
                      Positioned(
                        top: -shortest * 0.18,
                        right: -shortest * 0.12,
                        child: _Bubble(size: shortest * 0.5),
                      ),
                      Positioned(
                        bottom: -shortest * 0.25,
                        left: -shortest * 0.18,
                        child: _Bubble(size: shortest * 0.62),
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              entry.icon,
                              size: iconSize,
                              color: entry.foreground,
                            ),
                            SizedBox(height: shortest * 0.045),
                            Text(
                              entry.label,
                              style: TextStyle(
                                fontSize: iconSize * 0.34,
                                fontWeight: FontWeight.w900,
                                color: entry.foreground,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (entry.isLocked)
                        Positioned(
                          top: shortest * 0.07,
                          right: shortest * 0.07,
                          child: Container(
                            padding: EdgeInsets.all(shortest * 0.035),
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.lock_rounded,
                              size: shortest * 0.11,
                              color: AppColors.navy.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                    ],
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

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
    );
  }
}
