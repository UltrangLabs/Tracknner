import '../../core/di/injection_container.dart';
import '../../core/domain/errors/error_logger.dart';
import '../../core/infrastructure/adapters/clock_adapter.dart';
import '../../core/infrastructure/adapters/error_logger_adapter.dart';
import '../../core/infrastructure/database/di/database_di.dart';
import '../../modules/activity/activity_module.dart';
import '../../modules/gamification/gamification_module.dart';
import '../../modules/pet/pet_module.dart';
import '../../modules/profile/profile_module.dart';
import '../home/controllers/home_controller.dart';
import '../onboarding/controllers/onboarding_controller.dart';
import '../run_companion/controllers/run_companion_controller.dart';

/// Registra las dependencias de la app. [errorLogger] se crea en `main` antes
/// que la DI para registrar también los fallos del arranque. [getCurrentTime]
/// permite a los tests usar un reloj falso.
Future<void> initAppDependencies(
  String databaseName, {
  ErrorLogger? errorLogger,
  GetCurrentTime getCurrentTime = currentUtcTime,
}) async {
  final ErrorLogger logger = errorLogger ?? ErrorLoggerAdapter();

  sl.registerSingleton<ErrorLogger>(logger);
  sl.registerSingleton<GetCurrentTime>(getCurrentTime);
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
      getDailyMissionAction: sl<ExecuteGetDailyMissionUseCase>(),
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
}
