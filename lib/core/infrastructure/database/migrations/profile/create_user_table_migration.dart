import '../../interfaces/database_migration.dart';

class CreateUserTableMigration implements DatabaseMigration {
  @override
  String get id => 'profile.account.001';

  @override
  Future<void> up(MigrationExecutor executor) {
    return executor.execute('''
    CREATE TABLE IF NOT EXISTS User (
      userId TEXT PRIMARY KEY,
      name TEXT NOT NULL,      
      virtualCoins INTEGER NOT NULL DEFAULT 0,
      currentStreak INTEGER NOT NULL DEFAULT 0,
      highestStreak INTEGER NOT NULL DEFAULT 0,
      isPremium BOOLEAN NOT NULL CHECK (isPremium IN (0, 1)) DEFAULT 0
    )
  ''');
  }
}
