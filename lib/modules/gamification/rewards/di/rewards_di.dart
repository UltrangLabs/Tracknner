import '../../../../core/di/injection_container.dart';
import '../../../../core/domain/database/run_in_transaction.dart';
import '../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../../profile/profile_module.dart';
import '../../missions/di/missions_di.dart';
import '../application/use_cases/close_run_rewards_use_case.dart';
import '../application/validators/schemas/close_run_rewards_schema.dart';
import '../domain/dtos/in/close_run_rewards_dto.dart';
import '../domain/services/run_reward_calculator.dart';
import '../domain/strategies/reward_bonus_strategy.dart';
import '../infrastructure/datasources/mutation_run_reward_local_datasource.dart';
import '../infrastructure/datasources/query_run_reward_local_datasource.dart';
import '../infrastructure/mappers/run_reward_mapper.dart';
import '../infrastructure/repositories/mutation_run_reward_repository.dart';
import '../infrastructure/repositories/query_run_reward_repository.dart';

/// Bonos sobre las monedas de una carrera. Vacía en el MVP: la racha
/// (HU 2.3), el anuncio (HU 4.2), el premium (HU 4.3) y la calidad de la
/// mascota se agregan aquí como estrategias nuevas.
const List<RewardBonusStrategy> kRewardBonusStrategies = [];

void initRewardsDi() {
  //* DB
  late final dbClient = sl.get<LocalDbClient>();

  //* Validators
  late final closeValidator = ValidatorAdapter<CloseRunRewardsDto>(
    CloseRunRewardsValidateSchema(),
  );

  //* Mappers
  late final runRewardMapper = RunRewardMapperImpl();

  //* Datasources
  late final queryDatasource = QueryRunRewardLocalDatasource(
    dbClient: dbClient,
    runRewardMapper: runRewardMapper,
  );
  late final mutationDatasource = MutationRunRewardLocalDatasource(
    dbClient: dbClient,
    runRewardMapper: runRewardMapper,
  );

  //* Repositories
  late final queryRepository = QueryRunRewardRepositoryImpl(
    queryDatasource: queryDatasource,
  );
  late final mutationRepository = MutationRunRewardRepositoryImpl(
    mutationDatasource: mutationDatasource,
  );

  //* Use Cases
  late final closeRunRewards = CloseRunRewardsUseCase(
    queryRepository: queryRepository,
    mutationRepository: mutationRepository,
    calculator: const RunRewardCalculator(
      bonusStrategies: kRewardBonusStrategies,
    ),
    getDailyMission: sl<DailyMissionAction>(
      instanceName: getDailyMissionActionName,
    ),
    completeDailyMission: sl<DailyMissionAction>(
      instanceName: completeDailyMissionActionName,
    ),
    addCoins: sl<ExecuteAddCoinsUseCase>(instanceName: addCoinsActionName),
    runInTransaction: sl<RunInTransaction>(),
    validator: closeValidator,
    getCurrentTime: sl<GetCurrentTime>(),
  );

  //* Actions
  sl.registerLazySingleton<ExecuteCloseRunRewardsUseCase>(
    () => closeRunRewards.execute,
  );
}
