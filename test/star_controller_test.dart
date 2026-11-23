import 'package:endich_endich/core/storage/preferences_provider.dart';
import 'package:endich_endich/features/rewards/star_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('awards stars and persists them locally', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(totalStarsProvider), 0);

    await container.read(totalStarsProvider.notifier).award();
    await container.read(totalStarsProvider.notifier).award(stars: 2);

    expect(container.read(totalStarsProvider), 3);
    expect(preferences.getInt('rewards.total_stars'), 3);

    final reloaded = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    addTearDown(reloaded.dispose);
    expect(reloaded.read(totalStarsProvider), 3);
  });

  test('ignores non-positive awards', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    addTearDown(container.dispose);

    await container.read(totalStarsProvider.notifier).award(stars: 0);
    await container.read(totalStarsProvider.notifier).award(stars: -3);

    expect(container.read(totalStarsProvider), 0);
  });
}
