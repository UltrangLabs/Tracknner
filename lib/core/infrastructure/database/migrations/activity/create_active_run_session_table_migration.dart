import '../../interfaces/database_migration.dart';

/// Carrera en curso. `singleton` garantiza que haya como máximo una fila.
class CreateActiveRunSessionTableMigration implements DatabaseMigration {
  @override
  String get id => 'activity.tracking.002';

  @override
  Future<void> up(MigrationExecutor executor) {
    return executor.execute('''
    CREATE TABLE IF NOT EXISTS ActiveRunSession (
      singleton INTEGER PRIMARY KEY CHECK (singleton = 1),
      sessionId TEXT NOT NULL UNIQUE,
      userId TEXT NOT NULL,
      FOREIGN KEY (userId) REFERENCES User(userId) ON DELETE CASCADE
    )
  ''');
  }
}
