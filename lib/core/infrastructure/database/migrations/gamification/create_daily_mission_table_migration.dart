import '../../interfaces/database_migration.dart';

class CreateDailyMissionTableMigration implements DatabaseMigration {
  @override
  String get id => 'gamification.missions.001';

  @override
  Future<void> up(MigrationExecutor executor) {
    return executor.execute('''
    CREATE TABLE IF NOT EXISTS DailyMission (
      missionId TEXT PRIMARY KEY,
      userId TEXT NOT NULL,
      assignedDate DATE NOT NULL,
      targetDurationSeconds INTEGER NOT NULL,
      isCompleted BOOLEAN NOT NULL CHECK (isCompleted IN (0, 1)) DEFAULT 0,
      FOREIGN KEY (userId) REFERENCES User(userId) ON DELETE CASCADE
    );
  ''');
  }
}
