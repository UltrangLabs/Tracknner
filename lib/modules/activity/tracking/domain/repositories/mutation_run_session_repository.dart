import '../../../../../core/domain/types/app_uuid.dart';
import '../entities/active_run_session.dart';
import '../entities/run_session.dart';

abstract class MutationRunSessionRepository {
  Future<void> createActiveSession(ActiveRunSession session);
  Future<void> saveActiveSession(ActiveRunSession session);
  Future<void> finishSession(RunSession session);
  Future<void> recordEarnedCoins({
    required AppUuid sessionId,
    required int earnedCoins,
  });
  Future<void> recordRunPet({
    required AppUuid sessionId,
    required AppUuid petId,
  });
}
