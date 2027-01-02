import '../../interfaces/database_migration.dart';

class CreatePetTableMigration implements DatabaseMigration {
  @override
  String get id => 'pet.pet_core.001';

  @override
  Future<void> up(MigrationExecutor executor) {
    return executor.execute('''
    CREATE TABLE IF NOT EXISTS Pet (
      petId TEXT PRIMARY KEY,
      userId TEXT NOT NULL UNIQUE,
      petName TEXT NOT NULL,
      petBreed TEXT NOT NULL,
      imageAssetName TEXT NOT NULL,
      currentLevel INTEGER NOT NULL DEFAULT 1,
      currentExperience INTEGER NOT NULL DEFAULT 0,
      performanceLevel INTEGER NOT NULL DEFAULT 100,
      FOREIGN KEY (userId) REFERENCES User(userId) ON DELETE CASCADE
    );
  ''');
  }
}
