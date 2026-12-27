import '../entities/run_reward.dart';

abstract class MutationRunRewardRepository {
  Future<void> saveReward(RunReward reward);
}
