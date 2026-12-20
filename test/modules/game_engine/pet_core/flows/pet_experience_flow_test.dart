import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/modules/game_engine/game_engine_module.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/database_reader.dart';
import '../../../../helpers/seeders.dart';
import '../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  ExecuteAddExperienceUseCase addExperience() =>
      sl<ExecuteAddExperienceUseCase>();

  group('AddExperience', () {
    test('accumulates experience without leveling up', () async {
      final user = await seedUser();
      await seedPet(owner: user, level: 1, experience: 20);

      final progress = await addExperience()({
        'userId': user.id.value,
        'amount': 50,
      });

      expect(progress, (level: 1, experience: 70));
      final storedPet = await readPetByUser(user.id);
      expect(storedPet?.level, 1);
      expect(storedPet?.experience, 70);
    });

    test('levels up several times and persists the remainder', () async {
      final user = await seedUser();
      await seedPet(owner: user);

      // Nivel 1 requiere 100 y nivel 2 requiere 200: 350 = 100 + 200 + 50.
      final progress = await addExperience()({
        'userId': user.id.value,
        'amount': 350,
      });

      expect(progress, (level: 3, experience: 50));
      final storedPet = await readPetByUser(user.id);
      expect(storedPet?.level, 3);
      expect(storedPet?.experience, 50);
    });

    test('fails when the user has no pet', () async {
      final user = await seedUser();

      await expectLater(
        addExperience()({'userId': user.id.value, 'amount': 10}),
        throwsCustomError(kErrorCodes.notFound),
      );
    });

    test('rejects a non-positive amount', () async {
      final user = await seedUser();
      await seedPet(owner: user, experience: 20);

      await expectLater(
        addExperience()({'userId': user.id.value, 'amount': -5}),
        throwsValidationError('amount'),
      );

      expect((await readPetByUser(user.id))?.experience, 20);
    });
  });
}
