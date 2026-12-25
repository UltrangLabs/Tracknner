import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/game_engine/game_engine_module.dart';
import 'package:running/modules/profile/account/domain/entities/user_entity.dart';
import 'package:running/modules/profile/account/presentation/constants/profile_constants.dart';
import 'package:running/modules/profile/account/presentation/constants/profile_keys.dart';

import '../../../../test/helpers/database_reader.dart';
import '../../../../test/helpers/seeders.dart';
import '../../../helpers/pump_helpers.dart';
import '../../../helpers/test_app.dart';

void main() {
  useIntegrationTestApp();

  final nameField = find.byKey(ProfileKeys.userFormNameField);
  final profileContent = find.byKey(ProfileKeys.myProfileContent);

  group('Usuario que vuelve', () {
    testWidgets('carga el perfil directo sin duplicar la mascota', (
      tester,
    ) async {
      late Pet seededPet;

      await pumpTestApp(
        tester,
        seed: () async {
          final user = await seedUser();
          seededPet = await seedPet(owner: user, level: 2, experience: 40);
        },
      );
      await pumpUntilFound(tester, profileContent);

      expect(nameField, findsNothing);
      expect(await readUsers(), hasLength(1));

      final pets = await readPets();
      expect(pets, hasLength(1));
      expect(pets.single.id, seededPet.id);
      expect(pets.single.level, 2);
      expect(pets.single.experience, 40);
    });

    testWidgets('crea la mascota por defecto si el usuario no tiene', (
      tester,
    ) async {
      late User user;
      final defaultPet = kAvailablePets.first;

      await pumpTestApp(
        tester,
        seed: () async {
          user = await seedUser();
        },
      );
      await pumpUntilFound(tester, profileContent);

      expect(nameField, findsNothing);

      final pet = await readPetByUser(user.id);
      expect(pet?.name, defaultPet.name);
      expect(pet?.breed, defaultPet.breed);
      expect(pet?.imageAssetName, defaultPet.imagePath);
    });
  });
}
