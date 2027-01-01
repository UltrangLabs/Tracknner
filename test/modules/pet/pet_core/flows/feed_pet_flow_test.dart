import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/database/run_in_transaction.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/infrastructure/adapters/validator_adapter.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/pet/pet_core/application/validators/schemas/feed_pet_schema.dart';
import 'package:running/modules/pet/pet_core/domain/constants/progression_rules_values.dart';
import 'package:running/modules/pet/pet_core/infrastructure/datasources/pet_food_local_datasource.dart';
import 'package:running/modules/pet/pet_core/infrastructure/datasources/pet_local_datasource.dart';
import 'package:running/modules/pet/pet_core/infrastructure/mappers/pet_food_mapper.dart';
import 'package:running/modules/pet/pet_core/infrastructure/mappers/pet_mapper.dart';
import 'package:running/modules/pet/pet_core/infrastructure/repositories/pet_food_catalog_impl.dart';
import 'package:running/modules/pet/pet_core/infrastructure/repositories/pet_repository_impl.dart';
import 'package:running/modules/pet/pet_module.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/database_reader.dart';
import '../../../../helpers/seeders.dart';
import '../../../../helpers/test_dependencies.dart';

const String _basicCookie = 'basic_cookie';
const String _kibble = 'kibble';

void main() {
  useTestDependencies();

  ExecuteFeedPetUseCase feedPet() =>
      sl<ExecuteFeedPetUseCase>(instanceName: feedPetActionName);

  /// El caso de uso con sus piezas reales, salvo [addExperienceAction].
  ExecuteFeedPetUseCase feedPetWith(
    ExecuteAddExperienceUseCase addExperienceAction,
  ) {
    final LocalDbClient dbClient = sl<LocalDbClient>();

    return FeedPetUseCase(
      petFoodCatalog: PetFoodCatalogImpl(
        petFoodDatasource: PetFoodLocalDatasource(
          dbClient: dbClient,
          petFoodMapper: PetFoodMapperImpl(),
        ),
      ),
      petRepository: PetRepositoryImpl(
        petDatasource: PetLocalDatasource(
          dbClient: dbClient,
          petMapper: PetMapperImpl(),
        ),
      ),
      deductCoinsAction: sl<ExecuteDeductCoinsUseCase>(
        instanceName: deductCoinsActionName,
      ),
      addExperienceAction: addExperienceAction,
      runInTransaction: sl<RunInTransaction>(),
      feedPetValidator: ValidatorAdapter(FeedPetValidateSchema()),
    ).execute;
  }

  Map<String, Object?> feedRequest(User user, {String foodId = _basicCookie}) {
    return {FeedPetDto.userIdKey: user.id.value, FeedPetDto.foodIdKey: foodId};
  }

  /// Saldo y progreso guardados, para comparar antes y después.
  Future<({int? coins, int? level, int? experience})> readStored(
    User user,
  ) async {
    final storedUser = await readUserById(user.id);
    final storedPet = await readPetByUser(user.id);

    return (
      coins: storedUser?.virtualCoins,
      level: storedPet?.level,
      experience: storedPet?.experience,
    );
  }

  group('FeedPet', () {
    test('pays 25 coins and adds 25 XP to the pet', () async {
      final user = await seedUser(virtualCoins: 30);
      await seedPet(owner: user, experience: 10);

      final PetProgress progress = await feedPet()(feedRequest(user));

      expect(progress, (level: 1, experience: 35, levelsGained: 0));
      expect(await readStored(user), (coins: 5, level: 1, experience: 35));
    });

    test('levels the pet up when the XP reaches the requirement', () async {
      final user = await seedUser(virtualCoins: 25);
      await seedPet(owner: user, experience: 90);

      final PetProgress progress = await feedPet()(feedRequest(user));

      expect(progress, (level: 2, experience: 15, levelsGained: 1));
      expect(await readStored(user), (coins: 0, level: 2, experience: 15));
    });

    test('without enough coins changes neither coins nor XP', () async {
      final user = await seedUser(virtualCoins: 10);
      await seedPet(owner: user, experience: 10);

      await expectLater(
        feedPet()(feedRequest(user)),
        throwsCustomError(kErrorCodes.conflict),
      );

      expect(await readStored(user), (coins: 10, level: 1, experience: 10));
    });

    test('at the max level spends nothing', () async {
      final int maxLevel = kProgressionRules.maxLevel;
      final user = await seedUser(virtualCoins: 100);
      await seedPet(owner: user, level: maxLevel);
      expect(isMaxLevel(maxLevel), isTrue);

      await expectLater(
        feedPet()(feedRequest(user)),
        throwsCustomError(kErrorCodes.conflict),
      );

      expect(await readStored(user), (
        coins: 100,
        level: maxLevel,
        experience: 0,
      ));
    });

    test('an unknown food gives 404 and changes nothing', () async {
      final user = await seedUser(virtualCoins: 100);
      await seedPet(owner: user);

      await expectLater(
        feedPet()(feedRequest(user, foodId: 'golden_bone')),
        throwsCustomError(kErrorCodes.notFound),
      );

      expect(await readStored(user), (coins: 100, level: 1, experience: 0));
    });

    test(
      'a food that is not available yet gives 409 and changes nothing',
      () async {
        final user = await seedUser(virtualCoins: 500);
        await seedPet(owner: user);
        // Una comida no se borra: se desactiva con isAvailable = 0.
        await sl<LocalDbClient>().update(
          'PetFood',
          {'isAvailable': 0},
          conditions: (where: 'foodId = ?', whereArgs: [_kibble]),
        );

        await expectLater(
          feedPet()(feedRequest(user, foodId: _kibble)),
          throwsCustomError(kErrorCodes.conflict),
        );

        expect(await readStored(user), (coins: 500, level: 1, experience: 0));
      },
    );

    test('if adding the XP fails after paying, the coins come back', () async {
      final user = await seedUser(virtualCoins: 30);
      await seedPet(owner: user, experience: 10);
      final CustomError failure = CustomError.internalServer(path: 'test');

      await expectLater(
        feedPetWith((_) async => throw failure)(feedRequest(user)),
        throwsA(failure),
      );

      expect(await readStored(user), (coins: 30, level: 1, experience: 10));
    });

    test('without a pet gives 404 and keeps the coins', () async {
      final user = await seedUser(virtualCoins: 30);

      await expectLater(
        feedPet()(feedRequest(user)),
        throwsCustomError(kErrorCodes.notFound),
      );

      expect((await readUserById(user.id))?.virtualCoins, 30);
    });

    test('an invalid user id gives 400', () async {
      await expectLater(
        feedPet()({
          FeedPetDto.userIdKey: 'not-a-uuid',
          FeedPetDto.foodIdKey: _basicCookie,
        }),
        throwsValidationError(FeedPetDto.userIdKey),
      );
    });

    test('an empty food id gives 400', () async {
      final user = await seedUser();

      await expectLater(
        feedPet()(feedRequest(user, foodId: '  ')),
        throwsValidationError(FeedPetDto.foodIdKey),
      );
    });
  });
}
