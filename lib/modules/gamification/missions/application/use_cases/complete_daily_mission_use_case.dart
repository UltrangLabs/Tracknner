import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../domain/dtos/in/complete_daily_mission_dto.dart';
import '../../domain/entities/daily_mission.dart';
import '../../domain/repositories/mutation_daily_mission_repository.dart';
import '../../domain/services/local_date_key.dart';
import '../dtos/in/complete_daily_mission_dto.dart';

typedef ExecuteCompleteDailyMissionUseCase = Future<DailyMission> Function(
  Unknown rawData,
);

/// Marca cumplida la misión de hoy (día local). Sin misión hoy da 404 y, si ya
/// estaba cumplida, 409.
class CompleteDailyMissionUseCase
    implements UseCaseStructure<DailyMission, Unknown> {
  final MutationDailyMissionRepository _mutationRepository;
  final ValidatorCompleteDailyMissionDto _validator;
  final GetCurrentTime _getCurrentTime;

  CompleteDailyMissionUseCase({
    required this._mutationRepository,
    required this._validator,
    required this._getCurrentTime,
  });

  @override
  Future<DailyMission> execute(Unknown rawData) async {
    final CompleteDailyMissionDto dto = CompleteDailyMissionDtoImpl.create(
      rawData: rawData,
      validator: _validator,
    );

    return _mutationRepository.completeMissionForDate(
      userId: dto.userId,
      assignedDate: localDateKeyFor(_getCurrentTime()),
    );
  }
}
