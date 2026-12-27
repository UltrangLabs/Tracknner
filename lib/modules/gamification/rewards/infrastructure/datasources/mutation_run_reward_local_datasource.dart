import '../../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../domain/datasources/mutation_run_reward_datasource.dart';
import '../../domain/entities/run_reward.dart';
import '../../domain/mappers/run_reward_mapper.dart';
import '../constants/run_reward_tables.dart';

class MutationRunRewardLocalDatasource implements MutationRunRewardDatasource {
  final LocalDbClient _dbClient;
  final RunRewardMapper _runRewardMapper;

  MutationRunRewardLocalDatasource({
    required this._dbClient,
    required this._runRewardMapper,
  });

  /// `rawInsert` sin reemplazo: si la carrera ya tiene recompensa, el índice
  /// único de `sessionId` hace fallar el insert en lugar de pisarla.
  @override
  Future<void> saveReward(RunReward reward) async {
    final values = _runRewardMapper.fromRunRewardToDb(reward);
    final String columns = values.keys.join(', ');
    final String placeholders = List.filled(values.length, '?').join(', ');

    await _dbClient.rawInsert(
      'INSERT INTO ${kRunRewardTables.runReward} ($columns) '
      'VALUES ($placeholders)',
      values.values.toList(),
    );
  }
}
