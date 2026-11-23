import 'package:endich_endich/app.dart';
import 'package:endich_endich/core/storage/preferences_provider.dart';
import 'package:endich_endich/features/pop_match/presentation/widgets/answer_card.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home shows saved stars and launches Pop the Letter',
      (tester) async {
    SharedPreferences.setMockInitialValues(
      <String, Object>{'rewards.total_stars': 4},
    );
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const EndichApp(),
      ),
    );

    expect(find.text('4'), findsOneWidget);
    expect(find.text('ABC'), findsOneWidget);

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
}
