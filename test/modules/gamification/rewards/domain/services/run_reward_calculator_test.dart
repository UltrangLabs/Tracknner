import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/gamification/missions/domain/entities/daily_mission.dart';
import 'package:running/modules/gamification/missions/domain/entities/daily_mission_status.dart';
import 'package:running/modules/gamification/missions/domain/entities/mission_difficulty.dart';
import 'package:running/modules/gamification/missions/domain/entities/mission_goal.dart';
import 'package:running/modules/gamification/rewards/domain/entities/daily_reward_totals.dart';
import 'package:running/modules/gamification/rewards/domain/entities/run_reward_breakdown.dart';
import 'package:running/modules/gamification/rewards/domain/services/run_reward_calculator.dart';
import 'package:running/modules/gamification/rewards/domain/strategies/reward_bonus_strategy.dart';

class _FixedBonus implements RewardBonusStrategy {
  final double rate;
  RewardContext? lastContext;

  _FixedBonus(this.rate);

  @override
  double bonusRateFor(RewardContext context) {
    lastContext = context;
    return rate;
  }
}

DailyMission _mission({
  Duration target = const Duration(minutes: 15),
  int rewardCoins = 70,
  DailyMissionStatus status = DailyMissionStatus.pending,
}) {
  return DailyMission(
    id: AppUuid('mission-id'),
    userId: AppUuid('user-id'),
    assignedDate: '2026-12-26',
    difficulty: MissionDifficulty.easy,
    goal: ActiveTimeGoal(targetDuration: target),
    rewardCoins: rewardCoins,
    status: status,
  );
}

void main() {
  RunRewardBreakdown calculate({
    required Duration activeDuration,
    DailyMission? mission,
    DailyRewardTotals rewardedToday = DailyRewardTotals.none,
    List<RewardBonusStrategy> bonusStrategies = const [],
  }) {
    return RunRewardCalculator(bonusStrategies: bonusStrategies).calculate(
      activeDuration: activeDuration,
      mission: mission ?? _mission(),
      rewardedToday: rewardedToday,
    );
  }

  group('RunRewardCalculator without bonuses', () {
    test('15 minutes accomplish the easy mission: 30 + 70 = 100', () {
      final reward = calculate(activeDuration: const Duration(minutes: 15));

      expect(reward.timeCoins, 30);
      expect(reward.missionCoins, 70);
      expect(reward.bonusCoins, 0);
      expect(reward.grantedCoins, 100);
      expect(reward.missionAccomplished, isTrue);
      expect(reward.rewardedActiveSeconds, 900);
    });

    test('a shorter run gives only time coins, by whole minutes', () {
      final reward = calculate(
        activeDuration: const Duration(minutes: 10, seconds: 59),
      );

      expect(reward.timeCoins, 20);
      expect(reward.missionCoins, 0);
      expect(reward.grantedCoins, 20);
      expect(reward.missionAccomplished, isFalse);
    });

    test('a mission completed earlier today is not paid again', () {
      final reward = calculate(
        activeDuration: const Duration(minutes: 20),
        mission: _mission(status: DailyMissionStatus.completed),
      );

      expect(reward.missionCoins, 0);
      expect(reward.missionAccomplished, isFalse);
      expect(reward.grantedCoins, 40);
    });

    test('pays the reward coins of the mission difficulty', () {
      final reward = calculate(
        activeDuration: const Duration(minutes: 25),
        mission: _mission(
          target: const Duration(minutes: 25),
          rewardCoins: 100,
        ),
      );

      expect(reward.timeCoins, 50);
      expect(reward.missionCoins, 100);
      expect(reward.grantedCoins, 150);
    });

    test('time counts up to 60 minutes per run', () {
      final reward = calculate(activeDuration: const Duration(minutes: 90));

      expect(reward.rewardedActiveSeconds, 3600);
      expect(reward.timeCoins, 120);
    });

    test('time counts up to 60 minutes per day across runs', () {
      final reward = calculate(
        activeDuration: const Duration(minutes: 30),
        mission: _mission(status: DailyMissionStatus.completed),
        rewardedToday: const DailyRewardTotals(
          rewardedActiveSeconds: 50 * 60,
          grantedCoins: 170,
        ),
      );

      expect(reward.rewardedActiveSeconds, 600);
      expect(reward.timeCoins, 20);
    });

    test('grants only what is left of the 350 daily cap', () {
      final reward = calculate(
        activeDuration: const Duration(minutes: 15),
        rewardedToday: const DailyRewardTotals(
          rewardedActiveSeconds: 0,
          grantedCoins: 300,
        ),
      );

      expect(reward.earnedBeforeDailyCap, 100);
      expect(reward.grantedCoins, 50);
      expect(reward.reachedDailyCap, isTrue);
    });

    test('grants nothing once the daily cap was reached', () {
      final reward = calculate(
        activeDuration: const Duration(minutes: 15),
        rewardedToday: const DailyRewardTotals(
          rewardedActiveSeconds: 0,
          grantedCoins: 350,
        ),
      );

      expect(reward.grantedCoins, 0);
      expect(reward.reachedDailyCap, isTrue);
    });

    test('a reward under the cap did not reach it', () {
      final reward = calculate(activeDuration: const Duration(minutes: 15));

      expect(reward.reachedDailyCap, isFalse);
    });
  });

  group('RunRewardCalculator with bonus strategies', () {
    test('adds the rates of every bonus over the base coins', () {
      final reward = calculate(
        activeDuration: const Duration(minutes: 15),
        bonusStrategies: [_FixedBonus(0.10), _FixedBonus(0.20)],
      );

      expect(reward.bonusCoins, 30);
      expect(reward.grantedCoins, 130);
    });

    test('the bonus rates never add up to more than 0.80', () {
      final reward = calculate(
        activeDuration: const Duration(minutes: 15),
        bonusStrategies: [
          _FixedBonus(0.30),
          _FixedBonus(0.50),
          _FixedBonus(0.50),
        ],
      );

      expect(reward.bonusCoins, 80);
      expect(reward.grantedCoins, 180);
    });

    test('rounds the coins with bonus down', () {
      final reward = calculate(
        activeDuration: const Duration(minutes: 7),
        bonusStrategies: [_FixedBonus(0.10)],
      );

      expect(reward.timeCoins, 14);
      expect(reward.bonusCoins, 1);
      expect(reward.grantedCoins, 15);
    });

    test('the daily cap also limits the coins with bonus', () {
      final reward = calculate(
        activeDuration: const Duration(minutes: 15),
        rewardedToday: const DailyRewardTotals(
          rewardedActiveSeconds: 0,
          grantedCoins: 250,
        ),
        bonusStrategies: [_FixedBonus(0.50)],
      );

      expect(reward.earnedBeforeDailyCap, 150);
      expect(reward.grantedCoins, 100);
    });

    test('gives each bonus the run context', () {
      final bonus = _FixedBonus(0);

      calculate(
        activeDuration: const Duration(minutes: 15),
        bonusStrategies: [bonus],
      );

      expect(bonus.lastContext?.userId, AppUuid('user-id'));
      expect(bonus.lastContext?.activeDuration, const Duration(minutes: 15));
      expect(bonus.lastContext?.accomplishesMission, isTrue);
      expect(bonus.lastContext?.baseCoins, 100);
    });
  });
}
