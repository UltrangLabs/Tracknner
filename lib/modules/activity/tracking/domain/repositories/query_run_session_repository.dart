import '../entities/active_run_session.dart';

abstract class QueryRunSessionRepository {
  Future<ActiveRunSession?> queryActiveSession();
}
