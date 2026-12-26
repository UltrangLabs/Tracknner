import '../../../../../core/domain/types/app_uuid.dart';
import '../../domain/datasources/query_run_history_datasource.dart';
import '../../domain/entities/run_record.dart';
import '../../domain/repositories/query_run_history_repository.dart';

class QueryRunHistoryRepositoryImpl implements QueryRunHistoryRepository {
  final QueryRunHistoryDatasource _queryDatasource;

  QueryRunHistoryRepositoryImpl({required this._queryDatasource});

  @override
  Future<List<RunRecord>> queryRunHistory() {
    return _queryDatasource.queryRunHistory();
  }

  @override
  Future<RunRecord> queryRunById(AppUuid sessionId) {
    return _queryDatasource.queryRunById(sessionId);
  }

  @override
  Future<RunRecord?> queryLatestRun() {
    return _queryDatasource.queryLatestRun();
  }
}
