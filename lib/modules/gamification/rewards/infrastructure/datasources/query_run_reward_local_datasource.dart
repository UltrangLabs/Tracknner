import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../domain/datasources/query_run_reward_datasource.dart';
import '../../domain/entities/daily_reward_totals.dart';
import '../../domain/entities/run_reward.dart';
import '../../domain/mappers/run_reward_mapper.dart';
import '../constants/run_reward_tables.dart';

class QueryRunRewardLocalDatasource implements QueryRunRewardDatasource {
  final LocalDbClient _dbClient;
  final RunRewardMapper _runRewardMapper;

  QueryRunRewardLocalDatasource({
    required this._dbClient,
    required this._runRewardMapper,
  });

  @override
  Future<RunReward?> queryRewardBySession(AppUuid sessionId) async {
    final List<Unknown> rows = await _dbClient.query(
      kRunRewardTables.runReward,
      conditions: (where: 'sessionId = ?', whereArgs: [sessionId.value]),
      limit: 1,
    );

    return rows.isEmpty
        ? null
        : _runRewardMapper.fromDbToRunReward(rows.single);
  }

  @override
  Future<DailyRewardTotals> queryTotalsForDate({
    required AppUuid userId,
    required String rewardDate,
  }) async {
    final List<Unknown> rows = await _dbClient.rawQuery(
      'SELECT SUM(rewardedActiveSeconds) AS rewardedActiveSeconds, '
      'SUM(grantedCoins) AS grantedCoins '
      'FROM ${kRunRewardTables.runReward} '
      'WHERE userId = ? AND rewardDate = ?',
      [userId.value, rewardDate],
    );

    return _runRewardMapper.fromDbToDailyTotals(rows.single);
  }
}
