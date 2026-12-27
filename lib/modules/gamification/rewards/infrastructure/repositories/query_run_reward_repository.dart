import '../../../../../core/domain/types/app_uuid.dart';
import '../../domain/datasources/query_run_reward_datasource.dart';
import '../../domain/entities/daily_reward_totals.dart';
import '../../domain/entities/run_reward.dart';
import '../../domain/repositories/query_run_reward_repository.dart';

class QueryRunRewardRepositoryImpl implements QueryRunRewardRepository {
  final QueryRunRewardDatasource _queryDatasource;

  QueryRunRewardRepositoryImpl({required this._queryDatasource});

  @override
  Future<RunReward?> queryRewardBySession(AppUuid sessionId) {
    return _queryDatasource.queryRewardBySession(sessionId);
  }

  @override
  Future<DailyRewardTotals> queryTotalsForDate({
    required AppUuid userId,
    required String rewardDate,
  }) {
    return _queryDatasource.queryTotalsForDate(
      userId: userId,
      rewardDate: rewardDate,
    );
  }
}
