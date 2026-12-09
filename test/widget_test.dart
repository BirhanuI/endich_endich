import 'package:endich_endich/app.dart';
import 'package:endich_endich/core/storage/preferences_provider.dart';
import 'package:endich_endich/features/home/presentation/home_screen.dart';
import 'package:endich_endich/features/pop_match/presentation/widgets/answer_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home shows saved stars and launches Pop the Letter', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'rewards.total_stars': 4,
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const EndichApp(),
      ),
    );

    expect(find.byKey(const Key('welcome_screen')), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byKey(const Key('welcome_play_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('4'), findsOneWidget);
    expect(find.text('ALPHABET'), findsWidgets);
    expect(find.text('NUMBERS'), findsWidgets);
    expect(find.text('WORDS'), findsWidgets);
    expect(find.text('MATH'), findsWidgets);

    await tester.tap(find.byKey(const Key('game_tile_alphabet')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.textContaining('Find the letter'), findsOneWidget);
    expect(find.byType(AnswerCard), findsNWidgets(4));

    final targetLatin = tester
        .widget<Text>(find.byKey(const Key('game_target_label')))
        .data!;
    final targetCard = find.descendant(
      of: find.byType(AnswerCard),
      matching: find.text(targetLatin),
    );

    await tester.tap(targetCard);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('5'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('welcome respects reduced motion and keeps a large PLAY target', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const EndichApp(),
      ),
    );

    final playButton = find.byKey(const Key('welcome_play_button'));
    expect(playButton, findsOneWidget);
    expect(tester.getSize(playButton).width, greaterThanOrEqualTo(220));
    expect(tester.getSize(playButton).height, greaterThanOrEqualTo(72));

    await tester.tap(find.byKey(const Key('welcome_star_mascot')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('welcome_dino_mascot')));
    await tester.pump();
    // The lion's Rive file cannot load in a plain widget test; tapping it must
    // still be safe (the wave is queued, nothing throws).
    await tester.tap(find.byKey(const Key('welcome_lion_mascot')));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.tap(playButton);
    await tester.pump();
    expect(find.byKey(const Key('welcome_screen')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'main menu fits both orientations and handles coming soon actions',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
          child: const MaterialApp(home: HomeScreen()),
        ),
      );

      for (final id in ['alphabet', 'numbers', 'words', 'math']) {
        expect(find.byKey(Key('game_tile_$id')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('game_tile_numbers')));
      await tester.pump();
      expect(find.text('Coming soon!'), findsOneWidget);

      await tester.tap(find.byKey(const Key('home_parents_button')));
      await tester.pump();
      expect(find.text('Parents is coming soon!'), findsOneWidget);

      tester.view.physicalSize = const Size(844, 390);
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
