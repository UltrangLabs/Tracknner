import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/domain/types/unknown_type.dart';
import 'package:running/modules/pet/pet_core/presentation/constants/pet_constants.dart';
import 'package:running/modules/pet/pet_core/presentation/controllers/feed_pet_controller.dart';
import 'package:running/modules/pet/pet_core/presentation/controllers/pet_screen_controller.dart';
import 'package:running/modules/pet/pet_module.dart';
import 'package:running/modules/profile/profile_module.dart';
import 'package:running/shared/theme/app_theme.dart';

import '../../../../../helpers/fake_error_logger.dart';

void main() {
  final AppUuid userId = AppUuid('3f1c2a5e-8d4b-4c7a-9e2f-1a2b3c4d5e6f');
  final PetOption petOption = kAvailablePets.first;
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
    PetFood(
      foodId: 'energy_steak',
      price: 250,
      experience: 275,
      isAvailable: false,
      sortOrder: 3,
    ),
  ];

  late int coins;
  late int level;
  late int experience;
  late bool hasAccount;
  late PetProgress nextProgress;
  late List<Unknown> feedCalls;
  late int fedCalls;

  User currentUser() => User(
    id: userId,
    name: 'Runner',
    virtualCoins: coins,
    currentStreak: 0,
    highestStreak: 0,
    isPremium: false,
  );

  Pet currentPet() => Pet(
    id: AppUuid('7a1c2a5e-8d4b-4c7a-9e2f-1a2b3c4d5e6f'),
    userId: userId,
    name: 'Toby',
    breed: 'Beagle',
    imageAssetName: petOption.imagePath,
    level: level,
    experience: experience,
  );

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PetScreen(
          onFed: () => fedCalls++,
          controllerFactory: () => PetScreenController(
            getUser: (_) async => hasAccount ? currentUser() : null,
            ensureUserPet: (_) async => currentPet(),
            getPetFoodCatalog: (_) async => catalog,
            errorLogger: FakeErrorLogger(),
          ),
          feedControllerFactory: () => FeedPetController(
            getAvailableFoods: (_) async => [catalog.first],
            feedPet: (rawData) async {
              feedCalls.add(rawData);
              coins -= 25;
              level = nextProgress.level;
              experience = nextProgress.experience;
              return nextProgress;
            },
            errorLogger: FakeErrorLogger(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder foodCard(String foodId) => find.byKey(ValueKey<String>(foodId));

  Future<void> feedCookie(WidgetTester tester) async {
    final Finder button = find.descendant(
      of: foodCard('basic_cookie'),
      matching: find.byKey(PetKeys.foodFeedButton),
    );
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  setUp(() {
    coins = 30;
    level = 1;
    experience = 40;
    hasAccount = true;
    nextProgress = (level: 1, experience: 65, levelsGained: 0);
    feedCalls = [];
    fedCalls = 0;
  });

  group('PetScreen', () {
    testWidgets('shows the pet, its progress, the food and the accessories', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.text('Toby'), findsOneWidget);
      expect(find.text('Beagle'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(find.text(levelLabelFor(1)), findsOneWidget);
      expect(
        find.text(experienceLabel(experience: 40, goal: 100)),
        findsOneWidget,
      );
      expect(find.byKey(PetKeys.foodCatalog), findsOneWidget);
      expect(find.text('Galleta básica'), findsOneWidget);
      expect(find.text('Croquetas'), findsOneWidget);
      expect(find.text('Filete energético'), findsOneWidget);
      expect(find.byKey(PetKeys.accessoriesComingSoon), findsOneWidget);
    });

    testWidgets('only available food can be given; the rest is coming soon', (
      tester,
    ) async {
      await pumpScreen(tester);

      for (final String foodId in ['kibble', 'energy_steak']) {
        expect(
          find.descendant(
            of: foodCard(foodId),
            matching: find.byKey(PetKeys.foodComingSoon),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: foodCard(foodId),
            matching: find.byKey(PetKeys.foodFeedButton),
          ),
          findsNothing,
        );
      }
      expect(
        find.descendant(
          of: foodCard('basic_cookie'),
          matching: find.byKey(PetKeys.foodFeedButton),
        ),
        findsOneWidget,
      );
    });

    testWidgets('feeding from the card refreshes coins and XP', (tester) async {
      await pumpScreen(tester);

      await feedCookie(tester);

      expect(feedCalls.single[FeedPetDto.foodIdKey], 'basic_cookie');
      expect(fedCalls, 1);
      expect(find.text('5'), findsOneWidget);
      expect(
        find.text(experienceLabel(experience: 65, goal: 100)),
        findsOneWidget,
      );
      expect(find.byKey(PetKeys.levelUpCelebration), findsNothing);
    });

    testWidgets('a level up from the card shows the celebration', (
      tester,
    ) async {
      experience = 90;
      nextProgress = (level: 2, experience: 15, levelsGained: 1);
      await pumpScreen(tester);

      await feedCookie(tester);

      expect(find.byKey(PetKeys.levelUpCelebration), findsOneWidget);
      expect(find.text(levelUpTitleFor(2)), findsOneWidget);
    });

    testWidgets('a food the coins do not cover has a muted button', (
      tester,
    ) async {
      coins = 5;
      await pumpScreen(tester);

      final ElevatedButton button = tester.widget<ElevatedButton>(
        find.descendant(
          of: foodCard('basic_cookie'),
          matching: find.byKey(PetKeys.foodFeedButton),
        ),
      );

      expect(
        button.style?.backgroundColor?.resolve(<WidgetState>{}),
        unaffordableButtonColor,
      );
    });

    testWidgets('a food the coins cover keeps the main color', (tester) async {
      coins = 25;
      await pumpScreen(tester);

      final ElevatedButton button = tester.widget<ElevatedButton>(
        find.descendant(
          of: foodCard('basic_cookie'),
          matching: find.byKey(PetKeys.foodFeedButton),
        ),
      );

      expect(
        button.style?.backgroundColor?.resolve(<WidgetState>{}),
        primaryColor,
      );
    });

    testWidgets('without enough coins it shows the notice', (tester) async {
      coins = 10;
      await pumpScreen(tester);

      await feedCookie(tester);

      expect(find.text(kPetStrings.notEnoughCoins), findsOneWidget);
      expect(feedCalls, isEmpty);
      expect(fedCalls, 0);
    });

    testWidgets('without an account it shows the error with a retry', (
      tester,
    ) async {
      hasAccount = false;
      await pumpScreen(tester);

      expect(find.byKey(PetKeys.petScreenError), findsOneWidget);
      expect(find.text(kPetStrings.accountNotFound), findsOneWidget);

      hasAccount = true;
      await tester.tap(find.text(kPetStrings.retryLabel));
      await tester.pumpAndSettle();

      expect(find.text('Toby'), findsOneWidget);
    });
  });
}
