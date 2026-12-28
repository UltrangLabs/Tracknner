import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/use_cases/interfaces/structure_use_case.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/pet/pet_core/infrastructure/datasources/pet_food_local_datasource.dart';
import 'package:running/modules/pet/pet_core/infrastructure/mappers/pet_food_mapper.dart';
import 'package:running/modules/pet/pet_core/infrastructure/repositories/pet_food_catalog_impl.dart';
import 'package:running/modules/pet/pet_module.dart';

import '../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  PetFoodCatalogImpl createCatalog() => PetFoodCatalogImpl(
    petFoodDatasource: PetFoodLocalDatasource(
      dbClient: sl<LocalDbClient>(),
      petFoodMapper: PetFoodMapperImpl(),
    ),
  );

  group('PetFoodCatalog', () {
    test('finds an available food with its price and experience', () async {
      final PetFood? cookie = await createCatalog().findById('basic_cookie');

      expect(cookie?.price, 25);
      expect(cookie?.experience, 25);
      expect(cookie?.isAvailable, isTrue);
    });

    test('finds a food that was deactivated', () async {
      await sl<LocalDbClient>().update(
        'PetFood',
        {'isAvailable': 0},
        conditions: (where: 'foodId = ?', whereArgs: ['kibble']),
      );

      final PetFood? kibble = await createCatalog().findById('kibble');

      expect(kibble?.isAvailable, isFalse);
      expect(kibble?.price, 100);
    });

    test('an unknown food is null', () async {
      expect(await createCatalog().findById('golden_bone'), isNull);
    });

    test('GetAvailableFoods lists the four foods in store order', () async {
      final List<PetFood> foods = await sl<ExecuteGetAvailableFoodsUseCase>()(
        const NoParams(),
      );

      expect(foods.map((food) => food.foodId), [
        'basic_cookie',
        'kibble',
        'energy_steak',
        'champion_feast',
      ]);
    });

    test('GetAvailableFoods leaves out a deactivated food', () async {
      await sl<LocalDbClient>().update(
        'PetFood',
        {'isAvailable': 0},
        conditions: (where: 'foodId = ?', whereArgs: ['energy_steak']),
      );

      final List<PetFood> foods = await sl<ExecuteGetAvailableFoodsUseCase>()(
        const NoParams(),
      );

      expect(foods.map((food) => food.foodId), [
        'basic_cookie',
        'kibble',
        'champion_feast',
      ]);
    });

    test('GetPetFoodCatalog lists every food in store order', () async {
      await sl<LocalDbClient>().update(
        'PetFood',
        {'sortOrder': 0},
        conditions: (where: 'foodId = ?', whereArgs: ['champion_feast']),
      );

      final List<PetFood> foods = await sl<ExecuteGetPetFoodCatalogUseCase>(
        instanceName: petFoodCatalogActionName,
      )(const NoParams());

      expect(foods.map((food) => food.foodId), [
        'champion_feast',
        'basic_cookie',
        'kibble',
        'energy_steak',
      ]);
      expect(foods.every((food) => food.isAvailable), isTrue);
    });
  });
}
