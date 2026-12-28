import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/pet/pet_core/presentation/constants/pet_constants.dart';
import 'package:running/modules/pet/pet_core/presentation/controllers/feed_pet_controller.dart';
import 'package:running/modules/pet/pet_module.dart';
import 'package:running/shared/theme/app_theme.dart';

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

  late PetProgress nextProgress;
  late CustomError? feedError;
  late int feedCalls;
  late int fedCalls;

  Future<void> pumpSection(WidgetTester tester, {required int coins}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PetProgressSection(
              level: 1,
              experience: 90,
              requiredExperience: 100,
              isMaxLevel: false,
              userId: userId,
              coins: coins,
              onFed: () => fedCalls++,
              feedControllerFactory: () => FeedPetController(
                getAvailableFoods: (_) async => [basicCookie],
                feedPet: (_) async {
                  feedCalls++;
                  if (feedError != null) {
                    throw feedError!;
                  }
                  return nextProgress;
                },
                errorLogger: FakeErrorLogger(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tapFeed(WidgetTester tester) async {
    await tester.tap(find.byKey(PetKeys.feedButton));
    await tester.pumpAndSettle();
  }

  setUp(() {
    nextProgress = (level: 1, experience: 115, levelsGained: 0);
    feedError = null;
    feedCalls = 0;
    fedCalls = 0;
  });

  group('FeedPetButton', () {
    testWidgets('shows the price and reward of the catalog food', (
      tester,
    ) async {
      await pumpSection(tester, coins: 30);

      expect(find.text('25'), findsOneWidget);
      expect(find.text('Galleta básica · +25 XP'), findsOneWidget);
      expect(find.byKey(PetKeys.feedMessage), findsNothing);
    });

    Color feedButtonColor(WidgetTester tester) {
      return tester
          .widget<Material>(
            find
                .ancestor(
                  of: find.byKey(PetKeys.feedButton),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color!;
    }

    testWidgets('the button is muted when the coins do not cover the price', (
      tester,
    ) async {
      await pumpSection(tester, coins: 5);

      expect(feedButtonColor(tester), unaffordableButtonColor);
    });

    testWidgets('the button keeps its tone when the coins cover the price', (
      tester,
    ) async {
      await pumpSection(tester, coins: 25);

      expect(feedButtonColor(tester), whiteColor);
    });

    testWidgets('without enough coins it shows the notice and does not feed', (
      tester,
    ) async {
      await pumpSection(tester, coins: 10);

      await tapFeed(tester);

      expect(find.text(kPetStrings.notEnoughCoins), findsOneWidget);
      expect(feedCalls, 0);
      expect(fedCalls, 0);
    });

    testWidgets(
      'feeding without a level up calls onFed and does not celebrate',
      (tester) async {
        await pumpSection(tester, coins: 30);

        await tapFeed(tester);

        expect(feedCalls, 1);
        expect(fedCalls, 1);
        expect(find.byKey(PetKeys.levelUpCelebration), findsNothing);
      },
    );

    testWidgets('a level up shows the celebration until it is closed', (
      tester,
    ) async {
      nextProgress = (level: 2, experience: 15, levelsGained: 1);
      await pumpSection(tester, coins: 30);

      await tapFeed(tester);

      expect(fedCalls, 1);
      expect(find.byKey(PetKeys.levelUpCelebration), findsOneWidget);
      expect(find.text(levelUpTitleFor(2)), findsOneWidget);

      await tester.tap(find.byKey(PetKeys.levelUpCloseButton));
      await tester.pumpAndSettle();

      expect(find.byKey(PetKeys.levelUpCelebration), findsNothing);
    });

    testWidgets('a failed feed shows its message and does not call onFed', (
      tester,
    ) async {
      feedError = CustomError.conflict(
        message: 'Tu mascota ya está en el nivel máximo',
        path: 'test',
      );
      await pumpSection(tester, coins: 30);

      await tapFeed(tester);

      expect(
        find.text('Tu mascota ya está en el nivel máximo'),
        findsOneWidget,
      );
      expect(fedCalls, 0);
    });
  });
}
