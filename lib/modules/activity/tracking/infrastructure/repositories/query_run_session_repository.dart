import '../../domain/datasources/query_run_session_datasource.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/repositories/query_run_session_repository.dart';

class QueryRunSessionRepositoryImpl implements QueryRunSessionRepository {
  final QueryRunSessionDatasource _queryDatasource;

  QueryRunSessionRepositoryImpl({required this._queryDatasource});

  @override
  Future<ActiveRunSession?> queryActiveSession() {
    return _queryDatasource.queryActiveSession();
  }
}
