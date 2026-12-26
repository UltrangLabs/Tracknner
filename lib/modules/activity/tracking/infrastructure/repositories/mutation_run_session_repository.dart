import '../../domain/datasources/mutation_run_session_datasource.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/entities/run_session.dart';
import '../../domain/repositories/mutation_run_session_repository.dart';

class MutationRunSessionRepositoryImpl implements MutationRunSessionRepository {
  final MutationRunSessionDatasource _mutationDatasource;

  MutationRunSessionRepositoryImpl({required this._mutationDatasource});

  @override
  Future<void> createActiveSession(ActiveRunSession session) {
    return _mutationDatasource.createActiveSession(session);
  }

  @override
  Future<void> saveActiveSession(ActiveRunSession session) {
    return _mutationDatasource.saveActiveSession(session);
  }

  @override
  Future<void> finishSession(RunSession session) {
    return _mutationDatasource.finishSession(session);
  }
}
