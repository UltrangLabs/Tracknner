import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../../core/infrastructure/adapters/uuid_adapter.dart';
import '../../domain/dtos/in/start_run_session_dto.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/repositories/mutation_run_session_repository.dart';
import '../../domain/services/run_session_rules.dart';
import '../dtos/in/start_run_session_dto.dart';

typedef ExecuteStartRunSessionUseCase = Future<ActiveRunSession> Function(
  Unknown rawData,
);

class StartRunSessionUseCase
    implements UseCaseStructure<ActiveRunSession, Unknown> {
  final MutationRunSessionRepository _mutationRepository;
  final ValidatorStartRunSessionDto _validator;
  final GenerateUuIdV4 _generateUuidV4;
  final GetCurrentTime _getCurrentTime;

  StartRunSessionUseCase({
    required this._mutationRepository,
    required this._validator,
    this._generateUuidV4 = generateUuidV4,
    this._getCurrentTime = currentUtcTime,
  });

  /// Crea y guarda la carrera en curso. Si ya hay una, da 409.
  @override
  Future<ActiveRunSession> execute(Unknown rawData) async {
    final StartRunSessionDto dto = _createDto(rawData);
    final session = ActiveRunSession(
      id: _generateUuidV4(),
      userId: dto.userId,
      segments: startTimeline(dto.startedAt),
    );

    await _mutationRepository.createActiveSession(session);

    return session;
  }

  StartRunSessionDto _createDto(Unknown rawData) {
    final dto = StartRunSessionDtoImpl.create(
      rawData: rawData,
      validator: _validator,
    );
    validateNotInFuture(
      at: dto.startedAt,
      now: _getCurrentTime(),
      field: StartRunSessionDto.startedAtKey,
    );

    return dto;
  }
}
