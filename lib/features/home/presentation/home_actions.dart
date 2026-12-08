import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../pop_match/presentation/pop_match_screen.dart';
import '../game_catalog.dart';

void openGameEntry(BuildContext context, WidgetRef ref, GameEntry entry) {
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
              Icon(Icons.lock_clock_rounded, color: AppColors.sunny, size: 28),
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
