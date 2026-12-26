import '../entities/active_run_session.dart';
import '../entities/run_session.dart';

abstract class MutationRunSessionDatasource {
  Future<void> createActiveSession(ActiveRunSession session);
  Future<void> saveActiveSession(ActiveRunSession session);
  Future<void> finishSession(RunSession session);
}
