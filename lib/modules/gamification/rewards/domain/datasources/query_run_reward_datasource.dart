import '../../../../../core/domain/types/app_uuid.dart';
import '../entities/daily_reward_totals.dart';
import '../entities/run_reward.dart';

abstract class QueryRunRewardDatasource {
  Future<RunReward?> queryRewardBySession(AppUuid sessionId);
  Future<DailyRewardTotals> queryTotalsForDate({
    required AppUuid userId,
    required String rewardDate,
  });
}
