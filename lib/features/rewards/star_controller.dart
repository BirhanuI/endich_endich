import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/preferences_provider.dart';

const _totalStarsKey = 'rewards.total_stars';

/// Owns the single source of truth for stars and persists every change locally.
class StarController extends Notifier<int> {
  @override
  int build() => ref.read(sharedPreferencesProvider).getInt(_totalStarsKey) ?? 0;

  Future<void> award({int stars = 1}) async {
    if (stars <= 0) return;
    state += stars;
    await ref.read(sharedPreferencesProvider).setInt(_totalStarsKey, state);
  }

  Future<void> reset() async {
    state = 0;
    await ref.read(sharedPreferencesProvider).remove(_totalStarsKey);
  }
}

final totalStarsProvider = NotifierProvider<StarController, int>(
  StarController.new,
);
