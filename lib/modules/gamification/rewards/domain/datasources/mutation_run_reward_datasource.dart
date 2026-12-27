import '../entities/run_reward.dart';

abstract class MutationRunRewardDatasource {
  Future<void> saveReward(RunReward reward);
}
