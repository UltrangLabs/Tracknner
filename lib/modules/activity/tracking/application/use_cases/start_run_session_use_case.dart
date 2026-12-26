import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../../core/infrastructure/adapters/uuid_adapter.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/services/run_session_rules.dart';

typedef ExecuteStartRunSessionUseCase = Future<ActiveRunSession> Function(
  AppUuid userId,
);

class StartRunSessionUseCase
    implements UseCaseStructure<ActiveRunSession, AppUuid> {
  final GenerateUuIdV4 _generateUuidV4;
  final GetCurrentTime _getCurrentTime;

  StartRunSessionUseCase({
    this._generateUuidV4 = generateUuidV4,
    this._getCurrentTime = currentUtcTime,
  });

  @override
  Future<ActiveRunSession> execute(AppUuid userId) async {
    return ActiveRunSession(
      id: _generateUuidV4(),
      userId: userId,
      segments: startTimeline(_getCurrentTime().toUtc()),
    );
  }
}
