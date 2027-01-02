import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/modules/pet/pet_core/domain/dtos/in/user_amount_dto.dart';
import 'package:running/modules/pet/pet_module.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/database_reader.dart';
import '../../../../helpers/seeders.dart';
import '../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  ExecuteAddExperienceUseCase addExperience() =>
      sl<ExecuteAddExperienceUseCase>();

  Future<void> expectStoredProgress(
    Pet pet, {
    required int level,
    required int experience,
  }) async {
    final storedPet = await readPetByUser(pet.userId);
    expect(storedPet?.level, level);
    expect(storedPet?.experience, experience);
  }

  group('AddExperience', () {
    test('accumulates experience without leveling up', () async {
      final user = await seedUser();
      final pet = await seedPet(owner: user, level: 1, experience: 20);

      final progress = await addExperience()({
        UserAmountDto.userIdKey: user.id.value,
        UserAmountDto.amountKey: 50,
      });

      expect(progress, (level: 1, experience: 70, levelsGained: 0));
      await expectStoredProgress(pet, level: 1, experience: 70);
    });

    test('levels up exactly when reaching the requirement', () async {
      final user = await seedUser();
      final pet = await seedPet(owner: user);

      final progress = await addExperience()({
        UserAmountDto.userIdKey: user.id.value,
        UserAmountDto.amountKey: 100,
      });

      expect(progress, (level: 2, experience: 0, levelsGained: 1));
      await expectStoredProgress(pet, level: 2, experience: 0);
    });

    test('levels up and persists the remainder', () async {
      final user = await seedUser();
      final pet = await seedPet(owner: user, level: 1, experience: 80);

      final progress = await addExperience()({
        UserAmountDto.userIdKey: user.id.value,
        UserAmountDto.amountKey: 50,
      });

      expect(progress, (level: 2, experience: 30, levelsGained: 1));
      await expectStoredProgress(pet, level: 2, experience: 30);
    });

    test('levels up several times in a single call', () async {
      final user = await seedUser();
      final pet = await seedPet(owner: user);

      // 300 = 100 (nivel 1 → 2) + 150 (nivel 2 → 3) + 50 de remanente.
      final progress = await addExperience()({
        UserAmountDto.userIdKey: user.id.value,
        UserAmountDto.amountKey: 300,
      });

      expect(progress, (level: 3, experience: 50, levelsGained: 2));
      await expectStoredProgress(pet, level: 3, experience: 50);
    });

    test('stops at the max level and persists it', () async {
      final user = await seedUser();
      final pet = await seedPet(owner: user, level: 29, experience: 1490);

      final progress = await addExperience()({
        UserAmountDto.userIdKey: user.id.value,
        UserAmountDto.amountKey: 500,
      });

      expect(progress, (level: 30, experience: 0, levelsGained: 1));
      await expectStoredProgress(pet, level: 30, experience: 0);
    });

    test('ignores experience at the max level without failing', () async {
      final user = await seedUser();
      final pet = await seedPet(owner: user, level: 30, experience: 0);

      final progress = await addExperience()({
        UserAmountDto.userIdKey: user.id.value,
        UserAmountDto.amountKey: 50,
      });

      expect(progress, (level: 30, experience: 0, levelsGained: 0));
      await expectStoredProgress(pet, level: 30, experience: 0);
    });

    test('fails when the user has no pet', () async {
      final user = await seedUser();

      await expectLater(
        addExperience()({
          UserAmountDto.userIdKey: user.id.value,
          UserAmountDto.amountKey: 10,
        }),
        throwsCustomError(kErrorCodes.notFound),
      );
    });

    test('rejects a non-positive amount', () async {
      final user = await seedUser();
      final pet = await seedPet(owner: user, experience: 20);

      await expectLater(
        addExperience()({
          UserAmountDto.userIdKey: user.id.value,
          UserAmountDto.amountKey: 0,
        }),
        throwsValidationError(UserAmountDto.amountKey),
      );
      await expectLater(
        addExperience()({
          UserAmountDto.userIdKey: user.id.value,
          UserAmountDto.amountKey: -5,
        }),
        throwsValidationError(UserAmountDto.amountKey),
      );

      await expectStoredProgress(pet, level: 1, experience: 20);
    });
  });
}
