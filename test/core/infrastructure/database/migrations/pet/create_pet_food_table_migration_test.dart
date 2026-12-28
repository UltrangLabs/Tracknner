import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/infrastructure/database/migrations/migration_runner.dart';
import 'package:running/core/infrastructure/database/migrations/pet/create_pet_food_table_migration.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const String _table = 'PetFood';

Map<String, Object?> _foodRow({
  String foodId = 'test_food',
  int price = 10,
  int experience = 10,
  int isAvailable = 1,
}) => {
  'foodId': foodId,
  'price': price,
  'experience': experience,
  'isAvailable': isAvailable,
  'sortOrder': 9,
};

void main() {
  late Database db;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    await MigrationRunner(migrations: [CreatePetFoodTableMigration()]).run(db);
  });

  tearDown(() => db.close());

  group('CreatePetFoodTableMigration', () {
    test(
      'seeds the four foods of the economy, only the cookie available',
      () async {
        final rows = await db.query(_table, orderBy: 'sortOrder');

        expect(rows, [
          {
            'foodId': 'basic_cookie',
            'price': 25,
            'experience': 25,
            'isAvailable': 1,
            'sortOrder': 1,
          },
          {
            'foodId': 'kibble',
            'price': 100,
            'experience': 105,
            'isAvailable': 0,
            'sortOrder': 2,
          },
          {
            'foodId': 'energy_steak',
            'price': 250,
            'experience': 275,
            'isAvailable': 0,
            'sortOrder': 3,
          },
          {
            'foodId': 'champion_feast',
            'price': 500,
            'experience': 575,
            'isAvailable': 0,
            'sortOrder': 4,
          },
        ]);
      },
    );

    test('rejects a price or experience that is not positive', () async {
      expect(
        () => db.insert(_table, _foodRow(price: 0)),
        throwsA(isA<DatabaseException>()),
      );
      expect(
        () => db.insert(_table, _foodRow(experience: -5)),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('isAvailable only takes 0 or 1', () async {
      expect(
        () => db.insert(_table, _foodRow(isAvailable: 2)),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('each food id is unique', () async {
      expect(
        () => db.insert(_table, _foodRow(foodId: 'basic_cookie')),
        throwsA(isA<DatabaseException>()),
      );
    });
  });
}
