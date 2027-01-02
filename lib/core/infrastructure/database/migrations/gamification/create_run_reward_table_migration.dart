import '../../interfaces/database_migration.dart';

/// Recompensa acreditada por cada carrera: una por `sessionId`, con el
/// desglose de monedas y el día local, para el tope diario y el resumen.
class CreateRunRewardTableMigration implements DatabaseMigration {
  @override
  String get id => 'gamification.rewards.001';

  @override
  Future<void> up(MigrationExecutor executor) async {
    await executor.execute('''
    CREATE TABLE IF NOT EXISTS RunReward (
      rewardId TEXT PRIMARY KEY,
      sessionId TEXT NOT NULL UNIQUE,
      userId TEXT NOT NULL,
      rewardDate DATE NOT NULL,
      rewardedAt TEXT NOT NULL,
      rewardedActiveSeconds INTEGER NOT NULL CHECK (rewardedActiveSeconds >= 0),
      timeCoins INTEGER NOT NULL CHECK (timeCoins >= 0),
      missionCoins INTEGER NOT NULL CHECK (missionCoins >= 0),
      bonusCoins INTEGER NOT NULL CHECK (bonusCoins >= 0),
      grantedCoins INTEGER NOT NULL CHECK (grantedCoins >= 0),
      missionAccomplished BOOLEAN NOT NULL CHECK (missionAccomplished IN (0, 1)) DEFAULT 0,
      FOREIGN KEY (userId) REFERENCES User(userId) ON DELETE CASCADE
    )
  ''');
    await executor.execute('''
    CREATE INDEX IF NOT EXISTS idx_run_reward_user_date
    ON RunReward (userId, rewardDate)
  ''');
  }
}
