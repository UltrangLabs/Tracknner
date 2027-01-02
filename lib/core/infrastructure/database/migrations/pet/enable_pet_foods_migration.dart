import '../../interfaces/database_migration.dart';

/// Habilita toda la comida del catálogo de `pet.pet_core.002`: croquetas,
/// filete energético y festín de campeón se suman a la galleta básica.
class EnablePetFoodsMigration implements DatabaseMigration {
  @override
  String get id => 'pet.pet_core.003';

  @override
  Future<void> up(MigrationExecutor executor) async {
    await executor.execute('''
    UPDATE PetFood
    SET isAvailable = 1
    WHERE foodId IN ('kibble', 'energy_steak', 'champion_feast');
  ''');
  }
}
