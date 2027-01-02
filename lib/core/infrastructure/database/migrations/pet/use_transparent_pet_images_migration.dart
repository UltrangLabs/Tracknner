import '../../interfaces/database_migration.dart';

/// Las imágenes de las mascotas pasaron de JPG con fondo blanco a PNG con
/// fondo transparente. Cada mascota guarda la ruta de su imagen, así que se
/// actualiza la de las cuatro razas; el resto de los datos no cambia.
class UseTransparentPetImagesMigration implements DatabaseMigration {
  @override
  String get id => 'pet.pet_core.004';

  @override
  Future<void> up(MigrationExecutor executor) async {
    await executor.execute('''
    UPDATE Pet
    SET imageAssetName = replace(imageAssetName, '.jpg', '.png')
    WHERE imageAssetName IN (
      'assets/imgs/pets/golden.jpg',
      'assets/imgs/pets/chihuahua.jpg',
      'assets/imgs/pets/poodle.jpg',
      'assets/imgs/pets/shih-tzu.jpg'
    );
  ''');
  }
}
