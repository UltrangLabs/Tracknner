import '../../core/di/injection_container.dart';
import '../../core/infrastructure/database/di/database_di.dart';
import '../../modules/activity/activity_module.dart';
import '../../modules/gamification/gamification_module.dart';
import '../../modules/pet/pet_module.dart';
import '../../modules/profile/profile_module.dart';

Future<void> initAppDependencies(String databaseName) async {
  await initDatabaseDi(databaseName);
  initAccountDi();
  initWalletDi();
  initPetCoreDi();
  initMissionsDi();
  initTrackingDi();
}

Future<void> resetAppDependencies() async {
  await sl.reset();
}
