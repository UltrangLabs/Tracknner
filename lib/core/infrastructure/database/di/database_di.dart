import '../../../di/injection_container.dart';
import '../../../domain/database/run_in_transaction.dart';
import '../../../domain/errors/error_logger.dart';
import '../config/database_connection.dart';
import '../interfaces/database_migration.dart';
import '../interfaces/local_db_client.dart';
import '../migrations/activity/create_active_run_session_table_migration.dart';
import '../migrations/activity/create_run_session_segment_table_migration.dart';
import '../migrations/activity/create_running_session_table_migration.dart';
import '../migrations/gamification/add_daily_mission_difficulty_migration.dart';
import '../migrations/gamification/create_daily_mission_table_migration.dart';
import '../migrations/gamification/create_run_reward_table_migration.dart';
import '../migrations/pet/create_pet_food_table_migration.dart';
import '../migrations/pet/create_pet_table_migration.dart';
import '../migrations/pet/enable_pet_foods_migration.dart';
import '../migrations/pet/use_transparent_pet_images_migration.dart';
import '../migrations/profile/create_user_table_migration.dart';

/// Todas las migraciones de la app, en el orden en que se aplican. Cada id
/// sigue `<módulo>.<feature>.<nnn>` (regla 10 de `project-structure.md`); lo
/// vigila `test/architecture/migration_rules_test.dart`.
List<DatabaseMigration> appMigrations() => [
  CreateUserTableMigration(),
  CreatePetTableMigration(),
  CreateDailyMissionTableMigration(),
  CreateRunningSessionTableMigration(),
  CreateActiveRunSessionTableMigration(),
  CreateRunSessionSegmentTableMigration(),
  AddDailyMissionDifficultyMigration(),
  CreateRunRewardTableMigration(),
  CreatePetFoodTableMigration(),
  EnablePetFoodsMigration(),
  UseTransparentPetImagesMigration(),
];

Future<void> initDatabaseDi({
  required String databaseName,
  required ErrorLogger errorLogger,
}) async {
  final databaseConnection = DatabaseConnection(
    errorLogger: errorLogger,
    migrations: appMigrations(),
    databaseName: databaseName,
  );

  await databaseConnection.initForDesktop();
  await databaseConnection.connect();

  sl.registerSingleton<LocalDbClient>(
    databaseConnection,
    dispose: (_) => databaseConnection.disconnect(),
  );
  sl.registerSingleton<RunInTransaction>(
    databaseConnection.runInSharedTransaction,
  );
}
