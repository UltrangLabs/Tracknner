import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/gamification/gamification_module.dart';

import '../reward_fixtures.dart';

void main() {
  late int exits;

  setUp(() => exits = 0);

  Future<void> pumpScreen(
    WidgetTester tester, {
    RunReward? reward,
    DailyMission? mission,
    Duration activeDuration = const Duration(minutes: 15),
    Widget? companion,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RunSummaryScreen(
          reward: reward ?? rewardWith(),
          mission: mission ?? missionWith(status: DailyMissionStatus.completed),
          activeDuration: activeDuration,
          onExit: () => exits++,
          companion: companion,
        ),
      ),
    );
  }

  group('RunSummaryScreen', () {
    testWidgets('shows the active time, the coins and the mission', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.text('¡Carrera terminada!'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(RewardsKeys.activeTime)).data,
        '15:00',
      );
      expect(find.byKey(RewardsKeys.totalCoins), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(RewardsKeys.missionOutcome),
          matching: find.text('¡Misión cumplida!'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a short run shows the minutes missing for the mission', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        reward: rewardWith(missionCoins: 0, missionAccomplished: false),
        mission: missionWith(),
        activeDuration: const Duration(minutes: 12),
      );

      expect(
        find.text('Te faltaron 3 min para la misión de hoy'),
        findsOneWidget,
      );
    });

    testWidgets('the exit button calls onExit', (tester) async {
      await pumpScreen(tester);

      await tester.ensureVisible(find.byKey(RewardsKeys.exitButton));
      await tester.tap(find.byKey(RewardsKeys.exitButton));

      expect(exits, 1);
    });

    testWidgets('the system back also calls onExit and stays', (tester) async {
      await pumpScreen(tester);

      final NavigatorState navigator = tester.state(find.byType(Navigator));
      await navigator.maybePop();
      await tester.pump();

      expect(exits, 1);
      expect(find.byKey(RewardsKeys.summaryScreen), findsOneWidget);
    });

    testWidgets('shows the companion when there is one', (tester) async {
      await pumpScreen(tester, companion: const Text('companion'));

      expect(find.text('companion'), findsOneWidget);
    });

    testWidgets('works without a companion', (tester) async {
      await pumpScreen(tester);

      expect(find.text('companion'), findsNothing);
      expect(find.byKey(RewardsKeys.summaryScreen), findsOneWidget);
    });
  });
}
