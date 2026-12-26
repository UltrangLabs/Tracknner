import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../domain/dtos/in/run_session_action_dto.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/repositories/mutation_run_session_repository.dart';
import '../../domain/repositories/query_run_session_repository.dart';
import '../../domain/services/run_session_rules.dart';
import '../dtos/in/run_session_action_dto.dart';
import '../services/active_session_finder.dart';

typedef ExecuteResumeRunSessionUseCase = Future<ActiveRunSession> Function(
  Unknown rawData,
);

class ResumeRunSessionUseCase
    implements UseCaseStructure<ActiveRunSession, Unknown> {
  final QueryRunSessionRepository _queryRepository;
  final MutationRunSessionRepository _mutationRepository;
  final GetCurrentTime _getCurrentTime;

  ResumeRunSessionUseCase({
    required this._queryRepository,
    required this._mutationRepository,
    this._getCurrentTime = currentUtcTime,
  });

  /// Reanuda la carrera pausada y guarda el tramo nuevo.
  @override
  Future<ActiveRunSession> execute(Unknown rawData) async {
    final RunSessionActionDto dto = _createDto(rawData);
    final ActiveRunSession session = await findActiveSessionOrThrow(
      _queryRepository,
    );
    final ActiveRunSession resumed = resumeRunSession(
      session: session,
      resumedAt: dto.tappedAt,
    );

    await _mutationRepository.saveActiveSession(resumed);

    return resumed;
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
}
