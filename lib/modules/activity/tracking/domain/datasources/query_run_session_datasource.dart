import '../entities/active_run_session.dart';

abstract class QueryRunSessionDatasource {
  Future<ActiveRunSession?> queryActiveSession();
}
