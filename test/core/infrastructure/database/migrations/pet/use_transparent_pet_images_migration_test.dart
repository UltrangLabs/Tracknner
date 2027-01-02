import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/infrastructure/database/migrations/migration_runner.dart';
import 'package:running/core/infrastructure/database/migrations/pet/create_pet_table_migration.dart';
import 'package:running/core/infrastructure/database/migrations/pet/use_transparent_pet_images_migration.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    await MigrationRunner(migrations: [CreatePetTableMigration()]).run(db);
  });

  tearDown(() => db.close());

  Future<void> insertPet(String petId, String imageAssetName) {
    return db.insert('Pet', {
      'petId': petId,
      'userId': 'user-$petId',
      'petName': 'Max',
      'petBreed': 'Golden Retriever',
      'imageAssetName': imageAssetName,
      'currentLevel': 4,
      'currentExperience': 30,
    });
  }

  Future<Map<String, Object?>> petRow(String petId) async {
    final rows = await db.query('Pet', where: 'petId = ?', whereArgs: [petId]);
    return rows.single;
  }

  test('points the saved pets to the transparent PNG images', () async {
    await insertPet('golden', 'assets/imgs/pets/golden.jpg');
    await insertPet('shih-tzu', 'assets/imgs/pets/shih-tzu.jpg');

    await MigrationRunner(
      migrations: [
        CreatePetTableMigration(),
        UseTransparentPetImagesMigration(),
      ],
    ).run(db);

    expect(
      (await petRow('golden'))['imageAssetName'],
      'assets/imgs/pets/golden.png',
    );
    expect(
      (await petRow('shih-tzu'))['imageAssetName'],
      'assets/imgs/pets/shih-tzu.png',
    );
  });

  test('keeps the progress and any other image as it is', () async {
    await insertPet('golden', 'assets/imgs/pets/golden.jpg');
    await insertPet('other', 'assets/imgs/pets/other.jpg');

    await MigrationRunner(
      migrations: [
        CreatePetTableMigration(),
        UseTransparentPetImagesMigration(),
      ],
    ).run(db);

    final golden = await petRow('golden');
    expect(golden['currentLevel'], 4);
    expect(golden['currentExperience'], 30);
    expect(
      (await petRow('other'))['imageAssetName'],
      'assets/imgs/pets/other.jpg',
    );
  });
}
