import '../../../../../core/domain/types/unknown_type.dart';
import '../entities/daily_reward_totals.dart';
import '../entities/run_reward.dart';

abstract class RunRewardMapper {
  RunReward fromDbToRunReward(Unknown row);
  Unknown fromRunRewardToDb(RunReward reward);
  DailyRewardTotals fromDbToDailyTotals(Unknown row);
}
