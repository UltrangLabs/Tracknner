import '../../../../../core/domain/types/app_uuid.dart';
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

  @override
  Future<void> recordEarnedCoins({
    required AppUuid sessionId,
    required int earnedCoins,
  }) {
    return _mutationDatasource.recordEarnedCoins(
      sessionId: sessionId,
      earnedCoins: earnedCoins,
    );
  }

  @override
  Future<void> recordRunPet({
    required AppUuid sessionId,
    required AppUuid petId,
  }) {
    return _mutationDatasource.recordRunPet(sessionId: sessionId, petId: petId);
  }
}
