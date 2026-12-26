import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../domain/dtos/in/run_session_action_dto.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/entities/run_session.dart';
import '../../domain/repositories/mutation_run_session_repository.dart';
import '../../domain/repositories/query_run_session_repository.dart';
import '../../domain/services/run_session_rules.dart';
import '../dtos/in/run_session_action_dto.dart';
import '../services/active_session_finder.dart';

typedef ExecuteFinishRunSessionUseCase = Future<RunSession> Function(
  Unknown rawData,
);

class FinishRunSessionUseCase implements UseCaseStructure<RunSession, Unknown> {
  final QueryRunSessionRepository _queryRepository;
  final MutationRunSessionRepository _mutationRepository;
  final GetCurrentTime _getCurrentTime;

  FinishRunSessionUseCase({
    required this._queryRepository,
    required this._mutationRepository,
    this._getCurrentTime = currentUtcTime,
  });

  /// Cierra la carrera en curso, leída de la base, y la guarda como finalizada
  /// en una sola transacción.
  @override
  Future<RunSession> execute(Unknown rawData) async {
    final RunSessionActionDto dto = _createDto(rawData);
    final ActiveRunSession session = await findActiveSessionOrThrow(
      _queryRepository,
    );
    final RunSession runSession = _buildRunSession(
      session: session,
      endedAt: dto.tappedAt,
    );

    await _mutationRepository.finishSession(runSession);

    return runSession;
  }

  RunSessionActionDto _createDto(Unknown rawData) {
    final dto = RunSessionActionDtoImpl.create(rawData);
    validateNotInFuture(
      at: dto.tappedAt,
      now: _getCurrentTime(),
      field: RunSessionActionDto.tappedAtKey,
    );

    return dto;
  }

  RunSession _buildRunSession({
    required ActiveRunSession session,
    required DateTime endedAt,
  }) {
    final segments = closeTimeline(session: session, endedAt: endedAt);

    return RunSession(
      id: session.id,
      userId: session.userId,
      startedAt: session.startedAt,
      endedAt: endedAt,
      duration: calculateActiveDuration(segments: segments, now: endedAt),
      segments: segments,
    );
  }
}
