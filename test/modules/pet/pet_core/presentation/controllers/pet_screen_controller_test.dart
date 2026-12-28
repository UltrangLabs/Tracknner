import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/domain/types/unknown_type.dart';
import 'package:running/modules/pet/pet_core/presentation/constants/pet_constants.dart';
import 'package:running/modules/pet/pet_core/presentation/controllers/pet_screen_controller.dart';
import 'package:running/modules/pet/pet_module.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../../../helpers/fake_error_logger.dart';

void main() {
  final AppUuid userId = AppUuid('3f1c2a5e-8d4b-4c7a-9e2f-1a2b3c4d5e6f');
  final User user = User(
    id: userId,
    name: 'Runner',
    virtualCoins: 30,
    currentStreak: 0,
    highestStreak: 0,
    isPremium: false,
  );
  final Pet pet = Pet(
    id: AppUuid('7a1c2a5e-8d4b-4c7a-9e2f-1a2b3c4d5e6f'),
    userId: userId,
    name: 'Toby',
    breed: 'Beagle',
    imageAssetName: 'assets/pets/toby.png',
    level: 1,
    experience: 90,
  );
  const List<PetFood> catalog = [
    PetFood(
      foodId: 'basic_cookie',
      price: 25,
      experience: 25,
      isAvailable: true,
      sortOrder: 1,
    ),
    PetFood(
      foodId: 'kibble',
      price: 100,
      experience: 105,
      isAvailable: false,
      sortOrder: 2,
    ),
  ];

  late User? storedUser;
  late List<Unknown> ensureCalls;
  late bool catalogFails;
  late FakeErrorLogger logger;
  late PetScreenController controller;

  setUp(() {
    storedUser = user;
    ensureCalls = [];
    catalogFails = false;
    logger = FakeErrorLogger();
    controller = PetScreenController(
      getUser: (_) async => storedUser,
      ensureUserPet: (rawData) async {
        ensureCalls.add(rawData);
        return pet;
      },
      getPetFoodCatalog: (_) async {
        if (catalogFails) {
          throw StateError('db closed');
        }
        return catalog;
      },
      errorLogger: logger,
    );
  });

  group('PetScreenController', () {
    test('loads the user, their pet and the whole catalog', () async {
      await controller.load();

      expect(controller.data?.user, same(user));
      expect(controller.data?.pet, same(pet));
      expect(controller.data?.foods, catalog);
      expect(ensureCalls.single[EnsureUserPetDto.userIdKey], userId.value);
    });

    test('without an account it shows a message', () async {
      storedUser = null;

      await controller.load();

      expect(controller.data, isNull);
      expect(controller.errorMessage, kPetStrings.accountNotFound);
    });

    test('refresh updates the data without the loading state', () async {
      await controller.load();
      final List<bool> loadingStates = [];
      controller.addListener(() => loadingStates.add(controller.isLoading));
      storedUser = User(
        id: userId,
        name: 'Runner',
        virtualCoins: 5,
        currentStreak: 0,
        highestStreak: 0,
        isPremium: false,
      );

      await controller.refresh();

      expect(controller.data?.user.virtualCoins, 5);
      expect(loadingStates, isNot(contains(true)));
    });

    test('a failed refresh reloads and shows the safe message', () async {
      await controller.load();
      catalogFails = true;

      await controller.refresh();

      expect(controller.errorMessage, kUserErrorMessages.unexpected);
      expect(logger.records, hasLength(1));
    });
  });
}
