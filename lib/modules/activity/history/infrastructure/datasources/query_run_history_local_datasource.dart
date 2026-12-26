import '../../../../../core/domain/errors/custom_error.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../domain/datasources/query_run_history_datasource.dart';
import '../../domain/entities/run_record.dart';
import '../../domain/mappers/run_record_mapper.dart';
import '../constants/run_history_tables.dart';

const String _newestFirst = 'startTime DESC';

const String _errorPath =
    'modules.activity.history.query_run_history_local_datasource';

class QueryRunHistoryLocalDatasource implements QueryRunHistoryDatasource {
  final LocalDbClient _dbClient;
  final RunRecordMapper _runRecordMapper;

  QueryRunHistoryLocalDatasource({
    required this._dbClient,
    required this._runRecordMapper,
  });

  @override
  Future<List<RunRecord>> queryRunHistory() async {
    final List<Unknown> rows = await _dbClient.query(
      kRunHistoryTables.runningSession,
      orderBy: _newestFirst,
    );

    return rows.map(_runRecordMapper.fromDbToRunRecord).toList();
  }

  @override
  Future<RunRecord> queryRunById(AppUuid sessionId) async {
    final List<Unknown> rows = await _dbClient.query(
      kRunHistoryTables.runningSession,
      conditions: (where: 'sessionId = ?', whereArgs: [sessionId.value]),
      limit: 1,
    );

    if (rows.isEmpty) {
      throw CustomError.notFound(
        message: 'No encontramos esa carrera',
        path: _errorPath,
      );
    }

    return _runRecordMapper.fromDbToRunRecord(rows.single);
  }

  @override
  Future<RunRecord?> queryLatestRun() async {
    final List<Unknown> rows = await _dbClient.query(
      kRunHistoryTables.runningSession,
      orderBy: _newestFirst,
      limit: 1,
    );

    return rows.isEmpty
        ? null
        : _runRecordMapper.fromDbToRunRecord(rows.single);
  }
}
