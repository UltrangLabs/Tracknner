import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/profile/account/presentation/constants/profile_constants.dart';
import 'package:running/modules/profile/account/presentation/constants/profile_keys.dart';

import '../../../../test/helpers/database_reader.dart';
import '../../../helpers/pump_helpers.dart';
import '../../../helpers/test_app.dart';

void main() {
  useIntegrationTestApp();

  final nameField = find.byKey(ProfileKeys.userFormNameField);
  final nextPetButton = find.byKey(ProfileKeys.userFormNextPetButton);
  final submitButton = find.byKey(ProfileKeys.userFormSubmitButton);
  final profileContent = find.byKey(ProfileKeys.myProfileContent);

  String? nameErrorText(WidgetTester tester) {
    return tester.widget<TextField>(nameField).decoration?.errorText;
  }

  Future<void> openUserForm(WidgetTester tester) async {
    await pumpTestApp(tester);
    await pumpUntilFound(tester, nameField);
    // Termina la animación de entrada del modal antes de interactuar.
    await tester.pumpAndSettle();
  }

  Future<void> enterName(WidgetTester tester, String name) async {
    await tester.enterText(nameField, name);
    await tester.pump();

    expect(
      tester.widget<TextField>(nameField).controller?.text,
      name,
      reason: 'El texto no llegó al campo del nombre',
    );
  }

  group('Onboarding (sin cuenta)', () {
    testWidgets('crea el usuario y la mascota elegida, y muestra el perfil', (
      tester,
    ) async {
      final chosenPet = kAvailablePets[1];

      await openUserForm(tester);

      await enterName(tester, 'Jonnathan');
      await tapVisible(tester, nextPetButton);
      await tester.pumpAndSettle();
      await tapVisible(tester, submitButton);
      await pumpUntilFound(tester, profileContent);

      final users = await readUsers();
      expect(users, hasLength(1));
      expect(users.single.name, 'Jonnathan');

      final pet = await readPetByUser(users.single.id);
      expect(pet?.name, chosenPet.name);
      expect(pet?.breed, chosenPet.breed);
      expect(pet?.imageAssetName, chosenPet.imagePath);

      await pumpUntilGone(tester, nameField);
    });

    testWidgets(
      'muestra el error de validación y no guarda nada con un nombre inválido',
      (tester) async {
        await openUserForm(tester);

        await enterName(tester, 'Jo');
        await tapVisible(tester, submitButton);
        await pumpUntil(
          tester,
          condition: () => nameErrorText(tester) != null,
          description: 'el error de validación del nombre',
        );

        expect(await readUsers(), isEmpty);
        expect(await readPets(), isEmpty);
        expect(nameField, findsOneWidget);
        expect(profileContent, findsNothing);
      },
    );
  });
}
