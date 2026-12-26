import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../domain/datasources/query_run_session_datasource.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/mappers/run_session_mapper.dart';
import '../constants/run_session_tables.dart';

class QueryRunSessionLocalDatasource implements QueryRunSessionDatasource {
  final LocalDbClient _dbClient;
  final RunSessionMapper _runSessionMapper;

  QueryRunSessionLocalDatasource({
    required this._dbClient,
    required this._runSessionMapper,
  });

  @override
  Future<ActiveRunSession?> queryActiveSession() async {
    final List<Unknown> sessionRows = await _dbClient.query(
      kRunSessionTables.activeSession,
      limit: 1,
    );

    if (sessionRows.isEmpty) {
      return null;
    }

    final Unknown sessionRow = sessionRows.first;

    return _runSessionMapper.fromDbToActiveSession(
      sessionRow: sessionRow,
      segmentRows: await _querySegments(sessionRow['sessionId'] as String),
    );
  }

  Future<List<Unknown>> _querySegments(String sessionId) {
    return _dbClient.query(
      kRunSessionTables.segment,
      conditions: (where: 'sessionId = ?', whereArgs: [sessionId]),
      orderBy: 'position ASC',
    );
  }
}
