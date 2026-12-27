import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/gamification/rewards/domain/entities/run_reward.dart';
import 'package:running/modules/gamification/rewards/domain/entities/run_reward_breakdown.dart';
import 'package:running/modules/gamification/rewards/infrastructure/mappers/run_reward_mapper.dart';

void main() {
  final RunRewardMapperImpl mapper = RunRewardMapperImpl();

  final RunReward reward = RunReward(
    id: AppUuid('reward-id'),
    sessionId: AppUuid('session-id'),
    userId: AppUuid('user-id'),
    rewardDate: '2026-12-26',
    rewardedAt: DateTime.utc(2026, 12, 26, 12),
    breakdown: const RunRewardBreakdown(
      rewardedActiveSeconds: 900,
      timeCoins: 30,
      missionCoins: 70,
      bonusCoins: 0,
      grantedCoins: 100,
      missionAccomplished: true,
    ),
  );

  group('RunRewardMapperImpl', () {
    test('writes the reward as a RunReward row', () {
      expect(mapper.fromRunRewardToDb(reward), {
        'rewardId': 'reward-id',
        'sessionId': 'session-id',
        'userId': 'user-id',
        'rewardDate': '2026-12-26',
        'rewardedAt': '2026-12-26T12:00:00.000Z',
        'rewardedActiveSeconds': 900,
        'timeCoins': 30,
        'missionCoins': 70,
        'bonusCoins': 0,
        'grantedCoins': 100,
        'missionAccomplished': 1,
      });
    });

    test('reads back the same reward', () {
      final RunReward read = mapper.fromDbToRunReward(
        mapper.fromRunRewardToDb(reward),
      );

      expect(read.id, reward.id);
      expect(read.sessionId, reward.sessionId);
      expect(read.userId, reward.userId);
      expect(read.rewardDate, reward.rewardDate);
      expect(read.rewardedAt, reward.rewardedAt);
      expect(read.breakdown.grantedCoins, 100);
      expect(read.breakdown.missionAccomplished, isTrue);
    });

    test('a day without rewards has zero totals', () {
      final totals = mapper.fromDbToDailyTotals({
        'rewardedActiveSeconds': null,
        'grantedCoins': null,
      });

      expect(totals.rewardedActiveSeconds, 0);
      expect(totals.grantedCoins, 0);
    });
  });
}
