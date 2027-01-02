import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/infrastructure/database/migrations/migration_runner.dart';
import 'package:running/core/infrastructure/database/migrations/pet/create_pet_food_table_migration.dart';
import 'package:running/core/infrastructure/database/migrations/pet/enable_pet_foods_migration.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    await MigrationRunner(
      migrations: [CreatePetFoodTableMigration(), EnablePetFoodsMigration()],
    ).run(db);
  });

  tearDown(() => db.close());

  test('EnablePetFoodsMigration makes the four foods available', () async {
    final rows = await db.query('PetFood', orderBy: 'sortOrder');

    expect(rows.map((row) => row['foodId']), [
      'basic_cookie',
      'kibble',
      'energy_steak',
      'champion_feast',
    ]);
    expect(rows.map((row) => row['isAvailable']), [1, 1, 1, 1]);
    expect(rows.map((row) => row['price']), [25, 100, 250, 500]);
    expect(rows.map((row) => row['experience']), [25, 105, 275, 575]);
  });
}
