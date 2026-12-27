import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../../core/infrastructure/adapters/uuid_adapter.dart';
import '../../domain/dtos/in/get_daily_mission_dto.dart';
import '../../domain/entities/daily_mission.dart';
import '../../domain/factories/daily_mission_factory.dart';
import '../../domain/repositories/mutation_daily_mission_repository.dart';
import '../../domain/repositories/query_daily_mission_repository.dart';
import '../../domain/services/local_date_key.dart';
import '../dtos/in/get_daily_mission_dto.dart';

typedef ExecuteGetDailyMissionUseCase = Future<DailyMission> Function(
  Unknown rawData,
);

/// Devuelve la misión de hoy (día local) del usuario. Si aún no tiene, la crea
/// con el factory según el nivel de su mascota; después ya no cambia ese día.
class GetDailyMissionUseCase
    implements UseCaseStructure<DailyMission, Unknown> {
  final QueryDailyMissionRepository _queryRepository;
  final MutationDailyMissionRepository _mutationRepository;
  final DailyMissionFactory _missionFactory;
  final ValidatorGetDailyMissionDto _validator;
  final GetCurrentTime _getCurrentTime;
  final GenerateUuIdV4 _generateUuidV4;

  GetDailyMissionUseCase({
    required this._queryRepository,
    required this._mutationRepository,
    required this._missionFactory,
    required this._validator,
    required this._getCurrentTime,
    this._generateUuidV4 = generateUuidV4,
  });

  @override
  Future<DailyMission> execute(Unknown rawData) async {
    final GetDailyMissionDto dto = GetDailyMissionDtoImpl.create(
      rawData: rawData,
      validator: _validator,
    );
    final String today = localDateKeyFor(_getCurrentTime());

    final DailyMission? savedMission = await _queryRepository
        .queryMissionForDate(userId: dto.userId, assignedDate: today);

    if (savedMission != null) {
      return savedMission;
    }

    final DailyMission newMission = _missionFactory.create(
      MissionCreationContext(
        missionId: _generateUuidV4(),
        userId: dto.userId,
        assignedDate: today,
        petLevel: dto.petLevel,
      ),
    );

    return _mutationRepository.ensureMissionForDate(newMission);
  }
}
