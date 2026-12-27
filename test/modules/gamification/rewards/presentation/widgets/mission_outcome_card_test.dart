import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/gamification/rewards/presentation/utils/mission_outcome.dart';
import 'package:running/modules/gamification/rewards/presentation/widgets/mission_outcome_card.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, MissionOutcome outcome) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MissionOutcomeCard(outcome: outcome)),
      ),
    );
  }

  group('MissionOutcomeCard', () {
    testWidgets('celebrates an accomplished mission with its coins', (
      tester,
    ) async {
      await pumpCard(tester, const MissionAccomplishedNow(rewardCoins: 70));

      expect(find.text('¡Misión cumplida!'), findsOneWidget);
      expect(find.text('+70'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('says the mission was already completed today', (tester) async {
      await pumpCard(tester, const MissionAlreadyCompleted());

      expect(find.text('Ya cumpliste la misión de hoy'), findsOneWidget);
      expect(find.textContaining('+'), findsNothing);
    });

    testWidgets('tells the minutes missing for a pending mission', (
      tester,
    ) async {
      await pumpCard(tester, const MissionStillPending(missingMinutes: 5));

      expect(
        find.text('Te faltaron 5 min para la misión de hoy'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.flag_rounded), findsOneWidget);
    });
  });
}
