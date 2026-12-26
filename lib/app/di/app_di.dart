import '../../core/di/injection_container.dart';
import '../../core/infrastructure/database/di/database_di.dart';
import '../../modules/activity/activity_module.dart';
import '../../modules/gamification/gamification_module.dart';
import '../../modules/pet/pet_module.dart';
import '../../modules/profile/profile_module.dart';
import '../home/controllers/home_controller.dart';
import '../onboarding/controllers/onboarding_controller.dart';

Future<void> initAppDependencies(String databaseName) async {
  await initDatabaseDi(databaseName);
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
}
