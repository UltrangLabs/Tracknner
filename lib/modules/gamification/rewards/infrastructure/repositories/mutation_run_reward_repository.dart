import '../../domain/datasources/mutation_run_reward_datasource.dart';
import '../../domain/entities/run_reward.dart';
import '../../domain/repositories/mutation_run_reward_repository.dart';

class MutationRunRewardRepositoryImpl implements MutationRunRewardRepository {
  final MutationRunRewardDatasource _mutationDatasource;

  MutationRunRewardRepositoryImpl({required this._mutationDatasource});

  @override
  Future<void> saveReward(RunReward reward) {
    return _mutationDatasource.saveReward(reward);
  }
}
