import '../../interfaces/database_migration.dart';

/// Guarda la dificultad, el tipo de meta y las monedas de cada misión, y
/// asegura una sola misión por usuario y día.
class AddDailyMissionDifficultyMigration implements DatabaseMigration {
  @override
  String get id => 'gamification.missions.002';

  @override
  Future<void> up(MigrationExecutor executor) async {
    await executor.execute(
      "ALTER TABLE DailyMission ADD COLUMN difficulty TEXT NOT NULL DEFAULT 'easy'",
    );
    await executor.execute(
      "ALTER TABLE DailyMission ADD COLUMN goalType TEXT NOT NULL DEFAULT 'activeTime'",
    );
    await executor.execute(
      'ALTER TABLE DailyMission ADD COLUMN rewardCoins INTEGER NOT NULL DEFAULT 70',
    );
    await executor.execute('''
    CREATE UNIQUE INDEX IF NOT EXISTS idx_daily_mission_user_date
    ON DailyMission (userId, assignedDate)
  ''');
  }
}
