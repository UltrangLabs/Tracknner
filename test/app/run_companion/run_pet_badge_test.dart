import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/run_companion/controllers/run_companion_controller.dart';
import 'package:running/app/run_companion/widgets/run_pet_badge.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/pet/pet_module.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../helpers/fake_error_logger.dart';

void main() {
  final User user = User(
    id: AppUuid('3f1c2a5e-8d4b-4c7a-9e2f-1a2b3c4d5e6f'),
    name: 'Runner',
    virtualCoins: 0,
    currentStreak: 0,
    highestStreak: 0,
    isPremium: false,
  );
  final PetOption petOption = kAvailablePets.first;
  final Pet pet = Pet(
    id: AppUuid('pet-id'),
    userId: user.id,
    name: petOption.name,
    breed: petOption.breed,
    imageAssetName: petOption.imagePath,
    level: 1,
    experience: 0,
  );

  Future<int> pumpBadges(WidgetTester tester, List<AppUuid> petIds) async {
    var loads = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RunPetScope(
            controllerFactory: () => RunCompanionController(
              getUserAction: (_) async {
                loads++;
                return user;
              },
              ensureUserPetAction: (_) async => pet,
              errorLogger: FakeErrorLogger(),
            ),
            child: Column(
              children: [
                for (final AppUuid petId in petIds)
                  Builder(
                    builder: (context) => buildRunPetBadge(context, petId),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return loads;
  }

  group('RunPetBadge', () {
    testWidgets('shows the pet of the user when the run had it', (
      tester,
    ) async {
      await pumpBadges(tester, [pet.id]);

      expect(find.byType(PetAvatar), findsOneWidget);
      expect(find.text(pet.name), findsOneWidget);
    });

    testWidgets('shows nothing for a pet that is not the user one', (
      tester,
    ) async {
      await pumpBadges(tester, [AppUuid('other-pet')]);

      expect(find.byType(PetAvatar), findsNothing);
    });

    testWidgets('loads the pet once for every run of the screen', (
      tester,
    ) async {
      final int loads = await pumpBadges(tester, [pet.id, pet.id, pet.id]);

      expect(find.byType(PetAvatar), findsNWidgets(3));
      expect(loads, 1);
    });
  });
}
