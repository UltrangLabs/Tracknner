import '../../modules/activity/activity_module.dart';
import '../../modules/game_engine/game_engine_module.dart';
import '../../modules/profile/di/profile_di.dart';
import '../infrastructure/database/di/database_di.dart';
import 'injection_container.dart';

Future<void> initAppDependencies(String databaseName) async {
  await initDatabaseDi(databaseName);
  initProfileDi();
  initPetCoreDi();
  initMissionsDi();
  initTrackingDi();
}

Future<void> resetAppDependencies() async {
  await sl.reset();
}
