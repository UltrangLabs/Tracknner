import '../../core/di/injection_container.dart';
import '../../core/domain/database/run_in_transaction.dart';
import '../../core/domain/errors/error_logger.dart';
import '../../core/domain/notifications/notification_service.dart';
import '../../core/infrastructure/adapters/clock_adapter.dart';
import '../../core/infrastructure/adapters/error_logger_adapter.dart';
import '../../core/infrastructure/adapters/local_notifications_adapter.dart';
import '../../core/infrastructure/database/di/database_di.dart';
import '../../modules/activity/activity_module.dart';
import '../../modules/gamification/gamification_module.dart';
import '../../modules/pet/pet_module.dart';
import '../../modules/profile/profile_module.dart';
import '../daily_mission/controllers/today_mission_controller.dart';
import '../home/controllers/home_controller.dart';
import '../onboarding/controllers/onboarding_controller.dart';
import '../run_closing/controllers/run_closing_controller.dart';
import '../run_closing/run_closing_coordinator.dart';
import '../run_companion/controllers/run_companion_controller.dart';
import '../run_companion/services/user_pet_loader.dart';

/// Registra las dependencias de la app. [errorLogger] se crea en `main` antes
/// que la DI para registrar también los fallos del arranque. [getCurrentTime]
/// y [notificationService] permiten a los tests usar un reloj y un notificador
/// falsos.
Future<void> initAppDependencies(
  String databaseName, {
  ErrorLogger? errorLogger,
  GetCurrentTime getCurrentTime = currentUtcTime,
  NotificationService? notificationService,
}) async {
  final ErrorLogger logger = errorLogger ?? ErrorLoggerAdapter();

  sl.registerSingleton<ErrorLogger>(logger);
  sl.registerSingleton<GetCurrentTime>(getCurrentTime);
  sl.registerSingleton<NotificationService>(
    notificationService ?? LocalNotificationsAdapter(),
  );
  await initDatabaseDi(databaseName: databaseName, errorLogger: logger);
  registerProfileModule();
  registerPetModule();
  registerGamificationModule();
  registerActivityModule();
  _initAppControllers();
}

Future<void> resetAppDependencies() async {
  await sl.reset();
}

/// Coordinadores de `app/` que combinan casos de uso de varios módulos.
void _initAppControllers() {
  sl.registerFactory<HomeController>(
    () => HomeController(
      getUserAction: sl<ExecuteGetUserAlreadyHaveAnAccountUseCase>(),
      ensureUserPetAction: sl<ExecuteEnsureUserPetUseCase>(),
      getDailyMissionAction: sl<ExecuteGetDailyMissionUseCase>(
        instanceName: getDailyMissionActionName,
      ),
    ),
  );
  sl.registerFactory<OnboardingController>(
    () => OnboardingController(
      createUserAction: sl<ExecuteCreateUserUseCase>(),
      ensureUserPetAction: sl<ExecuteEnsureUserPetUseCase>(),
    ),
  );
  sl.registerFactory<RunCompanionController>(
    () => RunCompanionController(
      getUserAction: sl<ExecuteGetUserAlreadyHaveAnAccountUseCase>(),
      ensureUserPetAction: sl<ExecuteEnsureUserPetUseCase>(),
    ),
  );
  sl.registerFactory<TodayMissionController>(
    () => TodayMissionController(
      userPetLoader: UserPetLoader(
        getUserAction: sl<ExecuteGetUserAlreadyHaveAnAccountUseCase>(),
        ensureUserPetAction: sl<ExecuteEnsureUserPetUseCase>(),
      ),
      getDailyMissionAction: sl<ExecuteGetDailyMissionUseCase>(
        instanceName: getDailyMissionActionName,
      ),
    ),
  );
  sl.registerFactory<RunClosingController>(
    () => RunClosingController(coordinator: sl<RunClosingCoordinator>()),
  );
  sl.registerLazySingleton<RunClosingCoordinator>(
    () => RunClosingCoordinator(
      userPetLoader: UserPetLoader(
        getUserAction: sl<ExecuteGetUserAlreadyHaveAnAccountUseCase>(),
        ensureUserPetAction: sl<ExecuteEnsureUserPetUseCase>(),
      ),
      getRunDetailAction: sl<ExecuteGetRunDetailUseCase>(),
      recordRunPetAction: sl<ExecuteRecordRunPetUseCase>(
        instanceName: recordRunPetActionName,
      ),
      closeRunRewardsAction: sl<ExecuteCloseRunRewardsUseCase>(),
      recordEarnedCoinsAction: sl<ExecuteRecordEarnedCoinsUseCase>(
        instanceName: recordEarnedCoinsActionName,
      ),
      getDailyMissionAction: sl<ExecuteGetDailyMissionUseCase>(
        instanceName: getDailyMissionActionName,
      ),
      runInTransaction: sl<RunInTransaction>(),
      errorLogger: sl<ErrorLogger>(),
    ),
  );
}
