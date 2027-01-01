import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/home/constants/home_keys.dart';
import 'package:running/app/home/home_screen.dart';
import 'package:running/modules/pet/pet_core/presentation/constants/pet_constants.dart';
import 'package:running/modules/pet/pet_core/presentation/constants/pet_keys.dart';

import '../../helpers/seeders.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  /// Deja responder a la base y redibuja. Comprueba en cada ronda que el
  /// inicio no vuelva a la pantalla de carga.
  Future<void> settleWithDatabase(WidgetTester tester) async {
    for (var round = 0; round < 8; round++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      expect(find.byKey(HomeKeys.loading), findsNothing);
    }
  }

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    for (var round = 0; round < 8; round++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(find.byKey(HomeKeys.content), findsOneWidget);
    expect(find.byKey(HomeKeys.betaNotice), findsOneWidget);
  }

  Future<void> tapFeed(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(PetKeys.feedButton));
    await tester.tap(find.byKey(PetKeys.feedButton));
    await settleWithDatabase(tester);
    await tester.pump(const Duration(milliseconds: 500));
  }

  group('Home feed', () {
    testWidgets('feeding updates coins, XP and level without reloading', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final user = await seedUser(virtualCoins: 30);
        await seedPet(owner: user, experience: 90);
      });
      await pumpHome(tester);

      expect(find.text('30'), findsOneWidget);
      expect(find.text(levelLabelFor(1)), findsOneWidget);

      await tapFeed(tester);

      expect(find.byKey(PetKeys.levelUpCelebration), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text(levelLabelFor(2)), findsOneWidget);
      expect(
        find.text(experienceLabel(experience: 15, goal: 150)),
        findsOneWidget,
      );
    });

    testWidgets('without enough coins nothing changes', (tester) async {
      await tester.runAsync(() async {
        final user = await seedUser(virtualCoins: 10);
        await seedPet(owner: user, experience: 40);
      });
      await pumpHome(tester);

      await tapFeed(tester);

      expect(find.text(kPetStrings.notEnoughCoins), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(
        find.text(experienceLabel(experience: 40, goal: 100)),
        findsOneWidget,
      );
      expect(find.byKey(PetKeys.levelUpCelebration), findsNothing);
    });
  });
}
