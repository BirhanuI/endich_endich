// The lion exposes classic state machine inputs (Boolean/Trigger) on purpose:
// that is the contract in rive/lion/README.md. Rive marks them deprecated in
// favour of data binding, but they still load and run.
// ignore_for_file: deprecated_member_use

import 'dart:developer' as developer;

import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

/// Which emotion the lion shows while no one-shot action is playing.
///
/// Mirrors the `isHappy`, `isSad` and `isThinking` booleans of the
/// `LionController` state machine. Sad beats thinking, thinking beats happy.
enum LionMood { neutral, happy, sad, thinking }

/// Drives the lion from app code. Hold one next to the [LionMascot] it
/// controls; values set before the Rive file finishes loading are applied the
/// moment it does.
///
/// ```dart
/// final lion = LionMascotController();
/// LionMascot(controller: lion);
/// lion.mood = LionMood.happy;
/// lion.celebrate();
/// ```
class LionMascotController {
  StateMachine? _machine;
  LionMood _mood = LionMood.neutral;
  bool _talking = false;

  LionMood get mood => _mood;
  bool get talking => _talking;

  /// Sets the emotion. [LionMood.neutral] returns the lion to plain idle.
  set mood(LionMood value) {
    _mood = value;
    _applyState();
  }

  /// Starts or stops the speaking mouth shapes (`isTalking`).
  set talking(bool value) {
    _talking = value;
    _applyState();
  }

  /// An action requested before the Rive file finished loading; played as
  /// soon as it does so an early call is not lost.
  String? _queuedAction;

  /// Plays the jump-with-confetti celebration once (`celebrate` trigger).
  void celebrate() => _fire('celebrate');

  /// Plays the friendly wave once (`wave` trigger).
  void wave() => _fire('wave');

  void _fire(String trigger) {
    final machine = _machine;
    if (machine == null) {
      _queuedAction = trigger;
      return;
    }
    machine.trigger(trigger)?.fire();
  }

  void _attach(StateMachine machine) {
    _machine = machine;
    _applyState();
    final queued = _queuedAction;
    _queuedAction = null;
    if (queued != null) machine.trigger(queued)?.fire();
  }

  void _detach() => _machine = null;

  void _applyState() {
    final machine = _machine;
    if (machine == null) return;
    machine.boolean('isHappy')?.value = _mood == LionMood.happy;
    machine.boolean('isSad')?.value = _mood == LionMood.sad;
    machine.boolean('isThinking')?.value = _mood == LionMood.thinking;
    machine.boolean('isTalking')?.value = _talking;
  }
}

/// The animated lion mascot, drawn by `assets/rive/lion.riv`.
///
/// Shows [fallback] (an empty box by default) while loading or if the file is
/// missing, so screens that use it never break.
class LionMascot extends StatefulWidget {
  const LionMascot({
    super.key,
    this.controller,
    this.size,
    this.fallback = const SizedBox.shrink(),
  });

  static const asset = 'assets/rive/lion.riv';
  static const stateMachineName = 'LionController';

  final LionMascotController? controller;

  /// Edge of the square the lion is fitted into; fills its parent if null.
  final double? size;

  final Widget fallback;

  @override
  State<LionMascot> createState() => _LionMascotState();
}

class _LionMascotState extends State<LionMascot> {
  File? _file;
  RiveWidgetController? _rive;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final file = await File.asset(
        LionMascot.asset,
        riveFactory: Factory.flutter,
      );
      if (file == null) {
        throw StateError('${LionMascot.asset} could not be loaded');
      }
      final rive = RiveWidgetController(
        file,
        stateMachineSelector: StateMachineSelector.byName(
          LionMascot.stateMachineName,
        ),
      );
      if (!mounted) {
        rive.dispose();
        file.dispose();
        return;
      }
      widget.controller?._attach(rive.stateMachine);
      setState(() {
        _file = file;
        _rive = rive;
      });
    } catch (error, stackTrace) {
      developer.log(
        'Lion mascot unavailable',
        name: 'endich.mascot',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didUpdateWidget(LionMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller?._detach();
    final rive = _rive;
    if (rive != null) widget.controller?._attach(rive.stateMachine);
  }

  @override
  void dispose() {
    widget.controller?._detach();
    _rive?.dispose();
    _file?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rive = _rive;
    final Widget child = (_failed || rive == null)
        ? widget.fallback
        : Semantics(
            label: 'Friendly lion guide',
            child: RiveWidget(controller: rive, fit: Fit.contain),
          );
    final size = widget.size;
    if (size == null) return child;
    return SizedBox.square(dimension: size, child: child);
  }
}
