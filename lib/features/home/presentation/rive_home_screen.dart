import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

import '../../../core/theme/app_colors.dart';
import '../../rewards/star_controller.dart';
import '../game_catalog.dart';
import 'home_actions.dart';
import 'home_screen.dart';

/// Home screen drawn and animated by `assets/rive/home.riv`.
///
/// Falls back to the widget-built [HomeScreen] when Rive cannot load.
class RiveHomeScreen extends ConsumerStatefulWidget {
  const RiveHomeScreen({super.key});

  @override
  ConsumerState<RiveHomeScreen> createState() => _RiveHomeScreenState();
}

class _RiveHomeScreenState extends ConsumerState<RiveHomeScreen> {
  File? _file;
  RiveWidgetController? _controller;
  ViewModelInstance? _instance;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final file = await File.asset(
        'assets/rive/home.riv',
        riveFactory: Factory.flutter,
      );
      if (file == null) {
        throw StateError('assets/rive/home.riv could not be loaded');
      }
      final controller = RiveWidgetController(file);
      final instance = controller.dataBind(const AutoBind());
      controller.stateMachine.addEventListener(_onRiveEvent);

      if (!mounted) {
        controller.stateMachine.removeEventListener(_onRiveEvent);
        instance.dispose();
        controller.dispose();
        file.dispose();
        return;
      }

      instance.number('stars')?.value = ref.read(totalStarsProvider).toDouble();

      setState(() {
        _file = file;
        _controller = controller;
        _instance = instance;
      });
    } catch (error, stackTrace) {
      developer.log(
        'Rive home unavailable',
        name: 'endich.home',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) setState(() => _failed = true);
    }
  }

  void _onRiveEvent(Event event) {
    final entryId = switch (event.name) {
      'abc' => 'alphabet',
      'numbers' => 'numbers',
      'words' => 'words',
      'math' => 'math',
      _ => null,
    };
    if (entryId == null || !mounted) return;

    GameEntry? entry;
    for (final candidate in GameCatalog.entries) {
      if (candidate.id == entryId) {
        entry = candidate;
        break;
      }
    }
    if (entry == null) return;
    openGameEntry(context, ref, entry);
  }

  @override
  void dispose() {
    _controller?.stateMachine.removeEventListener(_onRiveEvent);
    _instance?.dispose();
    _controller?.dispose();
    _file?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const HomeScreen();

    ref.listen<int>(totalStarsProvider, (previous, next) {
      final instance = _instance;
      if (instance == null) return;
      instance.number('stars')?.value = next.toDouble();
      if (previous != null && next > previous) {
        instance.trigger('starPop')?.trigger();
      }
    });

    final controller = _controller;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: controller == null
              ? const SizedBox.shrink()
              : AspectRatio(
                  aspectRatio: 4 / 3,
                  child: RiveWidget(controller: controller, fit: Fit.contain),
                ),
        ),
      ),
    );
  }
}
