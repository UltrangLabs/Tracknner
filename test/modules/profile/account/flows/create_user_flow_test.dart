import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/use_cases/interfaces/structure_use_case.dart';
import 'package:running/modules/pet/pet_module.dart';
import 'package:running/modules/profile/account/application/use_cases/create_user_use_case.dart';
import 'package:running/modules/profile/account/application/use_cases/get_user_already_have_an_account_use_case.dart';
import 'package:running/modules/profile/account/domain/constants/base_user_values.dart';
import 'package:running/modules/profile/account/domain/dtos/in/create_user_dto.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/database_reader.dart';
import '../../../../helpers/seeders.dart';
import '../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  ExecuteCreateUserUseCase createUser() => sl<ExecuteCreateUserUseCase>();
  ExecuteGetUserAlreadyHaveAnAccountUseCase getUser() =>
      sl<ExecuteGetUserAlreadyHaveAnAccountUseCase>();
  ExecuteEnsureUserPetUseCase ensurePet() => sl<ExecuteEnsureUserPetUseCase>();

  group('CreateUser', () {
    test(
      'persists the user with the default values and returns its id',
      () async {
        final userId = await createUser()({CreateUserDto.nameKey: 'Jonnathan'});

        final users = await readUsers();
        expect(users, hasLength(1));
        expect(users.single.id, userId);
        expect(users.single.name, 'Jonnathan');
        expect(users.single.virtualCoins, kDefaultUserValues.virtualCoins);
        expect(users.single.currentStreak, kDefaultUserValues.currentStreak);
        expect(users.single.highestStreak, kDefaultUserValues.highestStreak);
        expect(users.single.isPremium, kDefaultUserValues.isPremium);
      },
    );

    test('rejects an invalid name and persists nothing', () async {
      await expectLater(
        createUser()({CreateUserDto.nameKey: 'Jo'}),
        throwsValidationError(CreateUserDto.nameKey),
      );

      expect(await readUsers(), isEmpty);
    });

    test('rejects a duplicated name and keeps a single user', () async {
      await seedUser(name: 'Jonnathan');

      await expectLater(
        createUser()({CreateUserDto.nameKey: 'Jonnathan'}),
        throwsCustomError(kErrorCodes.badRequest),
      );

      expect(await readUsers(), hasLength(1));
    });
  });

  group('GetUserAlreadyHaveAnAccount', () {
    test('returns null when there is no account', () async {
      expect(await getUser()(const NoParams()), isNull);
    });

    test('returns the persisted account', () async {
      final seeded = await seedUser();

      final user = await getUser()(const NoParams());

      expect(user?.id, seeded.id);
    });
  });

  group('Onboarding: CreateUser → EnsureUserPet', () {
    test('creates the user and its pet with the chosen data', () async {
      final userId = await createUser()({CreateUserDto.nameKey: 'Jonnathan'});

      final pet = await ensurePet()({
        EnsureUserPetDto.userIdKey: userId.value,
        EnsureUserPetDto.nameKey: 'Firulais',
        EnsureUserPetDto.breedKey: 'Husky',
        EnsureUserPetDto.imageAssetNameKey: 'assets/imgs/pets/husky.png',
      });

      final storedPet = await readPetByUser(userId);
      expect(storedPet?.id, pet.id);
      expect(storedPet?.name, 'Firulais');
      expect(storedPet?.breed, 'Husky');
      expect(storedPet?.imageAssetName, 'assets/imgs/pets/husky.png');
      expect(storedPet?.level, 1);
      expect(storedPet?.experience, 0);
    });

    test('returns the existing pet instead of creating another', () async {
      final user = await seedUser();
      final seededPet = await seedPet(owner: user, level: 3, experience: 40);

      final pet = await ensurePet()({
        EnsureUserPetDto.userIdKey: user.id.value,
        EnsureUserPetDto.nameKey: 'Otro',
        EnsureUserPetDto.breedKey: 'Otra',
        EnsureUserPetDto.imageAssetNameKey: 'assets/imgs/pets/other.png',
      });

      expect(pet.id, seededPet.id);
      expect(pet.level, 3);
      expect(await readPets(), hasLength(1));
    });

    test('rejects invalid pet data and persists no pet', () async {
      final user = await seedUser();

      await expectLater(
        ensurePet()({
          EnsureUserPetDto.userIdKey: user.id.value,
          EnsureUserPetDto.nameKey: 'F',
          EnsureUserPetDto.breedKey: 'Husky',
          EnsureUserPetDto.imageAssetNameKey: 'assets/imgs/pets/husky.png',
        }),
        throwsValidationError(EnsureUserPetDto.nameKey),
      );

      expect(await readPets(), isEmpty);
    });
  });
}
