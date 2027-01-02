import '../../../../core/di/injection_container.dart';
import '../../../../core/domain/errors/error_logger.dart';
import '../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../application/use_cases/complete_daily_mission_use_case.dart';
import '../application/use_cases/get_daily_mission_use_case.dart';
import '../application/validators/schemas/complete_daily_mission_schema.dart';
import '../application/validators/schemas/get_daily_mission_schema.dart';
import '../domain/dtos/in/complete_daily_mission_dto.dart';
import '../domain/dtos/in/get_daily_mission_dto.dart';
import '../domain/factories/daily_mission_factory.dart';
import '../domain/factories/pet_level_daily_mission_factory.dart';
import '../infrastructure/datasources/mutation_daily_mission_local_datasource.dart';
import '../infrastructure/datasources/query_daily_mission_local_datasource.dart';
import '../infrastructure/mappers/daily_mission_mapper.dart';
import '../infrastructure/repositories/mutation_daily_mission_repository.dart';
import '../infrastructure/repositories/query_daily_mission_repository.dart';

// Obtener y cumplir la misión comparten firma
// (Future<DailyMission> Function(Unknown)), por lo que GetIt los distingue
// mediante instanceName.
const String getDailyMissionActionName = 'getDailyMissionAction';
const String completeDailyMissionActionName = 'completeDailyMissionAction';

void initMissionsDi() {
  //* DB
  late final dbClient = sl.get<LocalDbClient>();

  //* Clock
  late final getCurrentTime = sl<GetCurrentTime>();

  //* Factory: cambiar la regla de creación de misiones se hace aquí.
  sl.registerLazySingleton<DailyMissionFactory>(
    () => const PetLevelDailyMissionFactory(),
  );

  //* Validators
  late final getValidator = ValidatorAdapter<GetDailyMissionDto>(
    GetDailyMissionValidateSchema(),
  );
  late final completeValidator = ValidatorAdapter<CompleteDailyMissionDto>(
    CompleteDailyMissionValidateSchema(),
  );

  //* Mappers
  late final dailyMissionMapper = DailyMissionMapperImpl(
    errorLogger: sl<ErrorLogger>(),
  );

  //* Datasources
  late final queryDatasource = QueryDailyMissionLocalDatasource(
    dbClient: dbClient,
    dailyMissionMapper: dailyMissionMapper,
  );
  late final mutationDatasource = MutationDailyMissionLocalDatasource(
    dbClient: dbClient,
    dailyMissionMapper: dailyMissionMapper,
  );

  //* Repositories
  late final queryRepository = QueryDailyMissionRepositoryImpl(
    queryDatasource: queryDatasource,
  );
  late final mutationRepository = MutationDailyMissionRepositoryImpl(
    mutationDatasource: mutationDatasource,
  );

  //* Use Cases
  late final getDailyMission = GetDailyMissionUseCase(
    queryRepository: queryRepository,
    mutationRepository: mutationRepository,
    missionFactory: sl<DailyMissionFactory>(),
    validator: getValidator,
    getCurrentTime: getCurrentTime,
  );
  late final completeDailyMission = CompleteDailyMissionUseCase(
    mutationRepository: mutationRepository,
    validator: completeValidator,
    getCurrentTime: getCurrentTime,
  );

  //* Actions
  sl.registerLazySingleton<ExecuteGetDailyMissionUseCase>(
    () => getDailyMission.execute,
    instanceName: getDailyMissionActionName,
  );
  sl.registerLazySingleton<ExecuteCompleteDailyMissionUseCase>(
    () => completeDailyMission.execute,
    instanceName: completeDailyMissionActionName,
  );
}
