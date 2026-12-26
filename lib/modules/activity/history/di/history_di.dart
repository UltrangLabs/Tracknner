import '../../../../core/di/injection_container.dart';
import '../../../../core/domain/errors/error_logger.dart';
import '../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../application/use_cases/get_latest_run_use_case.dart';
import '../application/use_cases/get_run_detail_use_case.dart';
import '../application/use_cases/get_run_history_use_case.dart';
import '../application/validators/schemas/get_run_detail_schema.dart';
import '../domain/dtos/in/get_run_detail_dto.dart';
import '../infrastructure/datasources/query_run_history_local_datasource.dart';
import '../infrastructure/mappers/run_record_mapper.dart';
import '../infrastructure/repositories/query_run_history_repository.dart';
import '../presentation/controllers/run_detail_controller.dart';
import '../presentation/controllers/run_history_controller.dart';
import '../presentation/controllers/today_runs_controller.dart';

void initHistoryDi() {
  //* Dependencies
  late final dbClient = sl.get<LocalDbClient>();

  //* Validators
  late final getRunDetailValidator = ValidatorAdapter<GetRunDetailDto>(
    GetRunDetailValidateSchema(),
  );

  //* Mappers
  late final runRecordMapper = RunRecordMapperImpl(
    errorLogger: sl<ErrorLogger>(),
  );

  //* Datasources
  late final queryDatasource = QueryRunHistoryLocalDatasource(
    dbClient: dbClient,
    runRecordMapper: runRecordMapper,
  );

  //* Repositories
  late final queryRepository = QueryRunHistoryRepositoryImpl(
    queryDatasource: queryDatasource,
  );

  //* Use Cases
  late final getRunHistory = GetRunHistoryUseCase(
    queryRepository: queryRepository,
  );
  late final getRunDetail = GetRunDetailUseCase(
    queryRepository: queryRepository,
    validator: getRunDetailValidator,
  );
  late final getLatestRun = GetLatestRunUseCase(
    queryRepository: queryRepository,
  );

  //* Actions
  sl.registerLazySingleton<ExecuteGetRunHistoryUseCase>(
    () => getRunHistory.execute,
  );
  sl.registerLazySingleton<ExecuteGetRunDetailUseCase>(
    () => getRunDetail.execute,
  );
  sl.registerLazySingleton<ExecuteGetLatestRunUseCase>(
    () => getLatestRun.execute,
  );

  //* Controllers
  sl.registerFactory<RunHistoryController>(
    () => RunHistoryController(getRunHistory: getRunHistory.execute),
  );
  sl.registerFactory<RunDetailController>(
    () => RunDetailController(getRunDetail: getRunDetail.execute),
  );
  sl.registerFactory<TodayRunsController>(
    () => TodayRunsController(
      getRunHistory: getRunHistory.execute,
      getCurrentTime: sl<GetCurrentTime>(),
    ),
  );
}
