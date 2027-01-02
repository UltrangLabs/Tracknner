import '../../interfaces/database_migration.dart';

/// Catálogo de comida de la mascota, con las comidas de
/// `.docs/economy-work.md` §4.1. Solo la galleta básica está disponible en el
/// MVP. Cambiar precios o agregar comidas es una migración nueva; una comida no
/// se borra, se desactiva con `isAvailable = 0`.
class CreatePetFoodTableMigration implements DatabaseMigration {
  @override
  String get id => 'pet.pet_core.002';

  @override
  Future<void> up(MigrationExecutor executor) async {
    await executor.execute('''
    CREATE TABLE IF NOT EXISTS PetFood (
      foodId TEXT PRIMARY KEY,
      price INTEGER NOT NULL CHECK (price > 0),
      experience INTEGER NOT NULL CHECK (experience > 0),
      isAvailable INTEGER NOT NULL CHECK (isAvailable IN (0, 1)),
      sortOrder INTEGER NOT NULL
    );
  ''');
    await executor.execute('''
    INSERT INTO PetFood (foodId, price, experience, isAvailable, sortOrder)
    VALUES
      ('basic_cookie', 25, 25, 1, 1),
      ('kibble', 100, 105, 0, 2),
      ('energy_steak', 250, 275, 0, 3),
      ('champion_feast', 500, 575, 0, 4);
  ''');
  }
}
