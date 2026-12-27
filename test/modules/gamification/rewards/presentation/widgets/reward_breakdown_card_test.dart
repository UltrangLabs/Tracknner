import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/gamification/gamification_module.dart';
import 'package:running/modules/gamification/rewards/presentation/constants/rewards_keys.dart';
import 'package:running/modules/gamification/rewards/presentation/widgets/reward_breakdown_card.dart';

import '../reward_fixtures.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, {required RunReward reward}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: RewardBreakdownCard(breakdown: reward.breakdown)),
      ),
    );
  }

  String rowText(WidgetTester tester, RewardsKeys key) {
    return tester
        .widgetList<Text>(
          find.descendant(of: find.byKey(key), matching: find.byType(Text)),
        )
        .map((text) => text.data)
        .join(' ');
  }

  group('RewardBreakdownCard', () {
    testWidgets('shows the coins of time, mission and the total', (
      tester,
    ) async {
      await pumpCard(tester, reward: rewardWith());

      expect(rowText(tester, RewardsKeys.timeCoins), 'Tiempo +30');
      expect(rowText(tester, RewardsKeys.missionCoins), 'Misión del día +70');
      expect(rowText(tester, RewardsKeys.totalCoins), 'Total +100');
    });

    testWidgets('hides the bonus row when there are no bonuses', (
      tester,
    ) async {
      await pumpCard(tester, reward: rewardWith());

      expect(find.byKey(RewardsKeys.bonusCoins), findsNothing);
      expect(find.byKey(RewardsKeys.dailyCapNotice), findsNothing);
    });

    testWidgets('shows the bonus row when there are bonuses', (tester) async {
      await pumpCard(tester, reward: rewardWith(bonusCoins: 10));

      expect(rowText(tester, RewardsKeys.bonusCoins), 'Bonos +10');
      expect(rowText(tester, RewardsKeys.totalCoins), 'Total +110');
    });

    testWidgets('warns about the daily cap and shows what was granted', (
      tester,
    ) async {
      await pumpCard(tester, reward: rewardWith(grantedCoins: 50));

      expect(rowText(tester, RewardsKeys.totalCoins), 'Total +50');
      expect(find.byKey(RewardsKeys.dailyCapNotice), findsOneWidget);
      expect(
        find.text('Llegaste al tope de 350 monedas de hoy'),
        findsOneWidget,
      );
    });
  });
}
