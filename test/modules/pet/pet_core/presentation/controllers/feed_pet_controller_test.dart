import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/domain/types/unknown_type.dart';
import 'package:running/modules/pet/pet_core/presentation/constants/pet_constants.dart';
import 'package:running/modules/pet/pet_core/presentation/controllers/feed_pet_controller.dart';
import 'package:running/modules/pet/pet_module.dart';

import '../../../../../helpers/fake_error_logger.dart';

void main() {
  final AppUuid userId = AppUuid('3f1c2a5e-8d4b-4c7a-9e2f-1a2b3c4d5e6f');
  const PetFood basicCookie = PetFood(
    foodId: 'basic_cookie',
    price: 25,
    experience: 25,
    isAvailable: true,
    sortOrder: 1,
  );
  const PetProgress leveledUp = (level: 2, experience: 15, levelsGained: 1);

  late List<PetFood> availableFoods;
  late List<Unknown> feedCalls;
  late CustomError? feedError;
  late FeedPetController controller;

  setUp(() {
    availableFoods = [basicCookie];
    feedCalls = [];
    feedError = null;
    controller = FeedPetController(
      getAvailableFoods: (_) async => availableFoods,
      feedPet: (rawData) async {
        feedCalls.add(rawData);
        if (feedError != null) {
          throw feedError!;
        }
        return leveledUp;
      },
      errorLogger: FakeErrorLogger(),
    );
  });

  group('load', () {
    test('ofrece la primera comida disponible', () async {
      await controller.load();

      expect(controller.data, same(basicCookie));
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
    });

    test('sin comida disponible muestra un mensaje', () async {
      availableFoods = [];

      await controller.load();

      expect(controller.data, isNull);
      expect(controller.errorMessage, kPetStrings.noFoodAvailable);
    });
  });

  group('feed', () {
    setUp(() => controller.load());

    test('con monedas suficientes alimenta y devuelve el progreso', () async {
      final PetProgress? progress = await controller.feed(
        userId: userId,
        coins: 30,
      );

      expect(progress, leveledUp);
      expect(feedCalls, [
        {
          FeedPetDto.userIdKey: userId.value,
          FeedPetDto.foodIdKey: basicCookie.foodId,
        },
      ]);
      expect(controller.data, same(basicCookie));
      expect(controller.notice, isNull);
      expect(controller.isLoading, isFalse);
    });

    test('sin monedas suficientes avisa y no llama al caso de uso', () async {
      final PetProgress? progress = await controller.feed(
        userId: userId,
        coins: 24,
      );

      expect(progress, isNull);
      expect(feedCalls, isEmpty);
      expect(controller.notice, kPetStrings.notEnoughCoins);
      expect(controller.errorMessage, isNull);
    });

    test('el aviso se limpia al alimentar con fondos', () async {
      await controller.feed(userId: userId, coins: 0);
      await controller.feed(userId: userId, coins: 25);

      expect(controller.notice, isNull);
      expect(feedCalls, hasLength(1));
    });

    test(
      'si el caso de uso falla muestra su mensaje y conserva la comida',
      () async {
        feedError = CustomError.conflict(
          message: 'Tu mascota ya está en el nivel máximo',
          path: 'test',
        );

        final PetProgress? progress = await controller.feed(
          userId: userId,
          coins: 100,
        );

        expect(progress, isNull);
        expect(
          controller.errorMessage,
          'Tu mascota ya está en el nivel máximo',
        );
        expect(controller.data, same(basicCookie));
      },
    );

    test(
      'un error inesperado se registra y muestra un mensaje seguro',
      () async {
        final FakeErrorLogger logger = FakeErrorLogger();
        controller = FeedPetController(
          getAvailableFoods: (_) async => availableFoods,
          feedPet: (_) async => throw StateError('db closed'),
          errorLogger: logger,
        );
        await controller.load();

        final PetProgress? progress = await controller.feed(
          userId: userId,
          coins: 100,
        );

        expect(progress, isNull);
        expect(controller.errorMessage, kUserErrorMessages.unexpected);
        expect(logger.records, hasLength(1));
      },
    );

    test('alimenta con la comida elegida aunque haya otra cargada', () async {
      const PetFood kibble = PetFood(
        foodId: 'kibble',
        price: 100,
        experience: 105,
        isAvailable: true,
        sortOrder: 2,
      );

      await controller.feed(userId: userId, coins: 100, food: kibble);

      expect(feedCalls.single[FeedPetDto.foodIdKey], 'kibble');
    });

    test('sin monedas para la comida elegida avisa', () async {
      const PetFood kibble = PetFood(
        foodId: 'kibble',
        price: 100,
        experience: 105,
        isAvailable: true,
        sortOrder: 2,
      );

      expect(
        await controller.feed(userId: userId, coins: 99, food: kibble),
        isNull,
      );
      expect(feedCalls, isEmpty);
      expect(controller.notice, kPetStrings.notEnoughCoins);
    });

    test('sin comida cargada no hace nada', () async {
      controller = FeedPetController(
        getAvailableFoods: (_) async => [],
        feedPet: (rawData) async {
          feedCalls.add(rawData);
          return leveledUp;
        },
        errorLogger: FakeErrorLogger(),
      );
      await controller.load();

      expect(await controller.feed(userId: userId, coins: 100), isNull);
      expect(feedCalls, isEmpty);
    });
  });
}
