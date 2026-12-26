import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/run_companion/constants/run_companion_constants.dart';
import 'package:running/app/run_companion/controllers/run_companion_controller.dart';
import 'package:running/app/run_companion/widgets/run_companion.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';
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

  late User? storedUser;
  late bool petFails;

  RunCompanionController createController() => RunCompanionController(
    getUserAction: (_) async => storedUser,
    ensureUserPetAction: (_) async {
      if (petFails) {
        throw CustomError.internalServer(path: 'test');
      }
      return pet;
    },
    errorLogger: FakeErrorLogger(),
  );

  setUp(() {
    storedUser = user;
    petFails = false;
  });

  group('RunCompanionController', () {
    test('loads the pet of the user', () async {
      final controller = createController();

      await controller.load();

      expect(controller.data?.name, pet.name);
      controller.dispose();
    });

    test('shows no pet without a user', () async {
      storedUser = null;
      final controller = createController();

      await controller.load();

      expect(controller.data, isNull);
      expect(controller.errorMessage, isNull);
      controller.dispose();
    });

    test('shows no pet when loading fails', () async {
      petFails = true;
      final controller = createController();

      await controller.load();

      expect(controller.data, isNull);
      controller.dispose();
    });
  });

  group('RunCompanion', () {
    Future<void> pumpCompanion(
      WidgetTester tester,
      RunCompanionState state,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RunCompanion(
              state: state,
              controllerFactory: createController,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('shows the caption of each state', (tester) async {
      final Map<RunCompanionState, String> captions = {
        RunCompanionState.ready: readyCaptionFor(pet.name),
        RunCompanionState.running: runningCaptionFor(pet.name),
        RunCompanionState.paused: pausedCaptionFor(pet.name),
        RunCompanionState.finished: kFinishedCaption,
      };

      for (final MapEntry(key: state, value: caption) in captions.entries) {
        await pumpCompanion(tester, state);

        expect(find.text(caption), findsOneWidget, reason: state.name);
        expect(find.byType(PetAvatar), findsOneWidget);
      }

      // El rebote al correr repite su animación: se quita al terminar.
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('shows nothing without a pet', (tester) async {
      storedUser = null;

      await pumpCompanion(tester, RunCompanionState.running);

      expect(find.byType(PetAvatar), findsNothing);
    });
  });
}
