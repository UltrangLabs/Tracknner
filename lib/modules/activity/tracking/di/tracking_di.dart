import '../../../../core/di/injection_container.dart';
import '../../../../core/domain/errors/error_logger.dart';
import '../../../../core/domain/notifications/notification_service.dart';
import '../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../../profile/profile_module.dart';
import '../application/use_cases/finish_run_session_use_case.dart';
import '../application/use_cases/get_active_run_session_use_case.dart';
import '../application/use_cases/pause_run_session_use_case.dart';
import '../application/use_cases/record_earned_coins_use_case.dart';
import '../application/use_cases/record_run_pet_use_case.dart';
import '../application/use_cases/resume_run_session_use_case.dart';
import '../application/use_cases/start_run_session_use_case.dart';
import '../application/validators/schemas/record_earned_coins_schema.dart';
import '../application/validators/schemas/record_run_pet_schema.dart';
import '../application/validators/schemas/start_run_session_schema.dart';
import '../domain/dtos/in/record_earned_coins_dto.dart';
import '../domain/dtos/in/record_run_pet_dto.dart';
import '../domain/dtos/in/start_run_session_dto.dart';
import '../infrastructure/datasources/mutation_run_session_local_datasource.dart';
import '../infrastructure/datasources/query_run_session_local_datasource.dart';
import '../infrastructure/mappers/run_session_mapper.dart';
import '../infrastructure/repositories/mutation_run_session_repository.dart';
import '../infrastructure/repositories/query_run_session_repository.dart';
import '../presentation/controllers/active_session_controller.dart';
import '../presentation/controllers/run_ready_controller.dart';
import '../presentation/notifications/run_notifier.dart';

// Iniciar, pausar y reanudar comparten firma
// (Future<ActiveRunSession> Function(Unknown)), por lo que GetIt los distingue
// mediante instanceName.
const String startRunSessionActionName = 'startRunSessionAction';
const String pauseRunSessionActionName = 'pauseRunSessionAction';
const String resumeRunSessionActionName = 'resumeRunSessionAction';

// Anotar monedas y anotar la mascota también comparten firma
// (Future<void> Function(Unknown)).
const String recordEarnedCoinsActionName = 'recordEarnedCoinsAction';
const String recordRunPetActionName = 'recordRunPetAction';

void initTrackingDi() {
  //* DB
  late final dbClient = sl.get<LocalDbClient>();

  //* Clock
  late final getCurrentTime = sl<GetCurrentTime>();

  //* Validators
  late final startValidator = ValidatorAdapter<StartRunSessionDto>(
    StartRunSessionValidateSchema(),
  );
  late final recordEarnedCoinsValidator =
      ValidatorAdapter<RecordEarnedCoinsDto>(RecordEarnedCoinsValidateSchema());
  late final recordRunPetValidator = ValidatorAdapter<RecordRunPetDto>(
    RecordRunPetValidateSchema(),
  );

  //* Mappers
  late final runSessionMapper = RunSessionMapperImpl(
    errorLogger: sl<ErrorLogger>(),
  );

  //* Datasources
  late final queryDatasource = QueryRunSessionLocalDatasource(
    dbClient: dbClient,
    runSessionMapper: runSessionMapper,
  );
  late final mutationDatasource = MutationRunSessionLocalDatasource(
    dbClient: dbClient,
    runSessionMapper: runSessionMapper,
  );

  //* Repositories
  late final queryRepository = QueryRunSessionRepositoryImpl(
    queryDatasource: queryDatasource,
  );
  late final mutationRepository = MutationRunSessionRepositoryImpl(
    mutationDatasource: mutationDatasource,
  );

  //* Use Cases
  late final startRunSession = StartRunSessionUseCase(
    mutationRepository: mutationRepository,
    validator: startValidator,
    getCurrentTime: getCurrentTime,
  );
  late final pauseRunSession = PauseRunSessionUseCase(
    queryRepository: queryRepository,
    mutationRepository: mutationRepository,
    getCurrentTime: getCurrentTime,
  );
  late final resumeRunSession = ResumeRunSessionUseCase(
    queryRepository: queryRepository,
    mutationRepository: mutationRepository,
    getCurrentTime: getCurrentTime,
  );
  late final finishRunSession = FinishRunSessionUseCase(
    queryRepository: queryRepository,
    mutationRepository: mutationRepository,
    getCurrentTime: getCurrentTime,
  );
  late final getActiveRunSession = GetActiveRunSessionUseCase(
    queryRepository: queryRepository,
  );
  late final recordEarnedCoins = RecordEarnedCoinsUseCase(
    mutationRepository: mutationRepository,
    validator: recordEarnedCoinsValidator,
  );
  late final recordRunPet = RecordRunPetUseCase(
    mutationRepository: mutationRepository,
    validator: recordRunPetValidator,
  );

  //* Presentation services
  late final runNotifier = RunNotifier(
    service: sl<NotificationService>(),
    getCurrentTime: getCurrentTime,
    errorLogger: sl<ErrorLogger>(),
  );

  //* Actions
  sl.registerLazySingleton<RunNotifier>(() => runNotifier);
  sl.registerLazySingleton<ExecuteStartRunSessionUseCase>(
    () => startRunSession.execute,
    instanceName: startRunSessionActionName,
  );
  sl.registerLazySingleton<ExecutePauseRunSessionUseCase>(
    () => pauseRunSession.execute,
    instanceName: pauseRunSessionActionName,
  );
  sl.registerLazySingleton<ExecuteResumeRunSessionUseCase>(
    () => resumeRunSession.execute,
    instanceName: resumeRunSessionActionName,
  );
  sl.registerLazySingleton<ExecuteFinishRunSessionUseCase>(
    () => finishRunSession.execute,
  );
  sl.registerLazySingleton<ExecuteGetActiveRunSessionUseCase>(
    () => getActiveRunSession.execute,
  );
  sl.registerLazySingleton<ExecuteRecordEarnedCoinsUseCase>(
    () => recordEarnedCoins.execute,
    instanceName: recordEarnedCoinsActionName,
  );
  sl.registerLazySingleton<ExecuteRecordRunPetUseCase>(
    () => recordRunPet.execute,
    instanceName: recordRunPetActionName,
  );

  //* Controllers
  sl.registerFactory<RunReadyController>(
    () => RunReadyController(
      getActiveRunSession: sl<ExecuteGetActiveRunSessionUseCase>(),
      startRunSession: sl<ExecuteStartRunSessionUseCase>(
        instanceName: startRunSessionActionName,
      ),
      getUser: sl<ExecuteGetUserAlreadyHaveAnAccountUseCase>(),
      getCurrentTime: getCurrentTime,
      runNotifier: runNotifier,
    ),
  );
  sl.registerFactory<ActiveSessionController>(
    () => ActiveSessionController(
      getActiveRunSession: sl<ExecuteGetActiveRunSessionUseCase>(),
      pauseRunSession: sl<ExecutePauseRunSessionUseCase>(
        instanceName: pauseRunSessionActionName,
      ),
      resumeRunSession: sl<ExecuteResumeRunSessionUseCase>(
        instanceName: resumeRunSessionActionName,
      ),
      finishRunSession: sl<ExecuteFinishRunSessionUseCase>(),
      getCurrentTime: getCurrentTime,
      runNotifier: runNotifier,
    ),
  );
}
