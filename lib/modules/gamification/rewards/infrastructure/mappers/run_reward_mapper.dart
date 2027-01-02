import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/types/unknown_type.dart';
import '../../domain/entities/daily_reward_totals.dart';
import '../../domain/entities/run_reward.dart';
import '../../domain/entities/run_reward_breakdown.dart';
import '../../domain/mappers/run_reward_mapper.dart';

const int _trueFlag = 1;
const int _falseFlag = 0;

class RunRewardMapperImpl implements RunRewardMapper {
  @override
  RunReward fromDbToRunReward(Unknown row) {
    return RunReward(
      id: AppUuid(row['rewardId'] as String),
      sessionId: AppUuid(row['sessionId'] as String),
      userId: AppUuid(row['userId'] as String),
      rewardDate: row['rewardDate'] as String,
      rewardedAt: DateTime.parse(row['rewardedAt'] as String),
      breakdown: RunRewardBreakdown(
        rewardedActiveSeconds: row['rewardedActiveSeconds'] as int,
        timeCoins: row['timeCoins'] as int,
        missionCoins: row['missionCoins'] as int,
        bonusCoins: row['bonusCoins'] as int,
        grantedCoins: row['grantedCoins'] as int,
        missionAccomplished: row['missionAccomplished'] == _trueFlag,
      ),
    );
  }

  @override
  Unknown fromRunRewardToDb(RunReward reward) {
    final RunRewardBreakdown breakdown = reward.breakdown;

    return {
      'rewardId': reward.id.value,
      'sessionId': reward.sessionId.value,
      'userId': reward.userId.value,
      'rewardDate': reward.rewardDate,
      'rewardedAt': reward.rewardedAt.toUtc().toIso8601String(),
      'rewardedActiveSeconds': breakdown.rewardedActiveSeconds,
      'timeCoins': breakdown.timeCoins,
      'missionCoins': breakdown.missionCoins,
      'bonusCoins': breakdown.bonusCoins,
      'grantedCoins': breakdown.grantedCoins,
      'missionAccomplished': breakdown.missionAccomplished
          ? _trueFlag
          : _falseFlag,
    };
  }

  @override
  DailyRewardTotals fromDbToDailyTotals(Unknown row) {
    return DailyRewardTotals(
      rewardedActiveSeconds: (row['rewardedActiveSeconds'] as int?) ?? 0,
      grantedCoins: (row['grantedCoins'] as int?) ?? 0,
    );
  }
}
