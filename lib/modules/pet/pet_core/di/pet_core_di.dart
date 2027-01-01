import '../../../../core/di/injection_container.dart';
import '../../../../core/domain/database/run_in_transaction.dart';
import '../../../../core/infrastructure/adapters/validator_adapter.dart';
import '../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../../profile/profile_module.dart'
    show
        ExecuteDeductCoinsUseCase,
        ExecuteGetUserAlreadyHaveAnAccountUseCase,
        deductCoinsActionName;
import '../application/use_cases/add_experience_use_case.dart';
import '../application/use_cases/ensure_user_pet_use_case.dart';
import '../application/use_cases/feed_pet_use_case.dart';
import '../application/use_cases/get_available_foods_use_case.dart';
import '../application/use_cases/get_pet_food_catalog_use_case.dart';
import '../application/validators/schemas/ensure_user_pet_schema.dart';
import '../application/validators/schemas/feed_pet_schema.dart';
import '../application/validators/schemas/user_amount_schema.dart';
import '../domain/dtos/in/ensure_user_pet_dto.dart';
import '../domain/dtos/in/feed_pet_dto.dart';
import '../domain/dtos/in/user_amount_dto.dart';
import '../infrastructure/datasources/pet_food_local_datasource.dart';
import '../infrastructure/datasources/pet_local_datasource.dart';
import '../infrastructure/mappers/pet_food_mapper.dart';
import '../infrastructure/mappers/pet_mapper.dart';
import '../infrastructure/repositories/pet_food_catalog_impl.dart';
import '../infrastructure/repositories/pet_repository_impl.dart';
import '../presentation/controllers/feed_pet_controller.dart';
import '../presentation/controllers/pet_screen_controller.dart';

// FeedPet y AddExperience tienen la misma firma: get_it los distingue por nombre.
const String feedPetActionName = 'feedPetAction';

// GetPetFoodCatalog y GetAvailableFoods tienen la misma firma.
const String petFoodCatalogActionName = 'petFoodCatalogAction';

void initPetCoreDi() {
  //* DB
  late final dbClient = sl.get<LocalDbClient>();

  //* Schemas
  late final ensureUserPetValidateSchema = EnsureUserPetValidateSchema();
  late final userAmountValidateSchema = UserAmountValidateSchema();
  late final feedPetValidateSchema = FeedPetValidateSchema();

  //* Validators
  late final ensureUserPetValidator = ValidatorAdapter<EnsureUserPetDto>(
    ensureUserPetValidateSchema,
  );
  late final userAmountValidator = ValidatorAdapter<UserAmountDto>(
    userAmountValidateSchema,
  );
  late final feedPetValidator = ValidatorAdapter<FeedPetDto>(
    feedPetValidateSchema,
  );

  //* Mappers
  late final petMapper = PetMapperImpl();
  late final petFoodMapper = PetFoodMapperImpl();

  //* Datasources
  late final petDatasource = PetLocalDatasource(
    dbClient: dbClient,
    petMapper: petMapper,
  );

  late final petFoodDatasource = PetFoodLocalDatasource(
    dbClient: dbClient,
    petFoodMapper: petFoodMapper,
  );

  //* Repositories
  late final petRepository = PetRepositoryImpl(petDatasource: petDatasource);
  late final petFoodCatalog = PetFoodCatalogImpl(
    petFoodDatasource: petFoodDatasource,
  );

  //* Use Cases
  late final addExperience = AddExperienceUseCase(
    petRepository: petRepository,
    userAmountValidator: userAmountValidator,
  );
  late final ensureUserPet = EnsureUserPetUseCase(
    petRepository: petRepository,
    ensureUserPetValidator: ensureUserPetValidator,
  );

  late final getAvailableFoods = GetAvailableFoodsUseCase(
    petFoodCatalog: petFoodCatalog,
  );
  late final getPetFoodCatalog = GetPetFoodCatalogUseCase(
    petFoodCatalog: petFoodCatalog,
  );

  //* Actions
  sl.registerLazySingleton<ExecuteAddExperienceUseCase>(
    () => addExperience.execute,
  );
  sl.registerLazySingleton<ExecuteEnsureUserPetUseCase>(
    () => ensureUserPet.execute,
  );
  sl.registerLazySingleton<ExecuteGetAvailableFoodsUseCase>(
    () => getAvailableFoods.execute,
  );
  sl.registerLazySingleton<ExecuteGetPetFoodCatalogUseCase>(
    () => getPetFoodCatalog.execute,
    instanceName: petFoodCatalogActionName,
  );
  sl.registerLazySingleton<ExecuteFeedPetUseCase>(
    () => FeedPetUseCase(
      petFoodCatalog: petFoodCatalog,
      petRepository: petRepository,
      deductCoinsAction: sl<ExecuteDeductCoinsUseCase>(
        instanceName: deductCoinsActionName,
      ),
      addExperienceAction: sl<ExecuteAddExperienceUseCase>(),
      runInTransaction: sl<RunInTransaction>(),
      feedPetValidator: feedPetValidator,
    ).execute,
    instanceName: feedPetActionName,
  );

  //* Controllers
  sl.registerFactory<PetScreenController>(
    () => PetScreenController(
      getUser: sl<ExecuteGetUserAlreadyHaveAnAccountUseCase>(),
      ensureUserPet: sl<ExecuteEnsureUserPetUseCase>(),
      getPetFoodCatalog: sl<ExecuteGetPetFoodCatalogUseCase>(
        instanceName: petFoodCatalogActionName,
      ),
    ),
  );
  sl.registerFactory<FeedPetController>(
    () => FeedPetController(
      getAvailableFoods: sl<ExecuteGetAvailableFoodsUseCase>(),
      feedPet: sl<ExecuteFeedPetUseCase>(instanceName: feedPetActionName),
    ),
  );
}
