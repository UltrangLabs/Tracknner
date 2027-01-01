import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:running/app/home/constants/home_keys.dart';
import 'package:running/app/router/app_router.dart';
import 'package:running/app/router/constants/routes_path_constant.dart';
import 'package:running/modules/pet/pet_core/presentation/constants/pet_constants.dart';
import 'package:running/modules/pet/pet_module.dart';

import '../../helpers/seeders.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  Future<void> settleWithDatabase(WidgetTester tester) async {
    for (var round = 0; round < 8; round++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  /// Alimentar es una transacción real: se espera a [isReady] con un límite.
  Future<void> settleUntil(WidgetTester tester, bool Function() isReady) async {
    const int maxRounds = 20;

    for (var round = 0; round < maxRounds && !isReady(); round++) {
      await settleWithDatabase(tester);
    }
  }

  Future<GoRouter> pumpApp(WidgetTester tester, String location) async {
    final GoRouter router = createAppRouter(initialLocation: location);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await settleWithDatabase(tester);
    return router;
  }

  Future<void> goTo(WidgetTester tester, GoRouter router, String path) async {
    router.go(path);
    await tester.pump();
    await settleWithDatabase(tester);
  }

  Future<void> seedFedPet(WidgetTester tester) async {
    await tester.runAsync(() async {
      final user = await seedUser(virtualCoins: 30);
      await seedPet(owner: user, experience: 40);
    });
  }

  bool showsText(String text) => find.text(text).evaluate().isNotEmpty;

  final String fedXp = experienceLabel(experience: 65, goal: 100);

  group('Mascota tab', () {
    testWidgets('shows the pet screen with the food shop', (tester) async {
      await seedFedPet(tester);
      await pumpApp(tester, kRoutesPath.mascota);

      expect(find.byKey(PetKeys.petScreen), findsOneWidget);
      expect(find.byKey(PetKeys.foodCatalog), findsOneWidget);
      expect(find.text('Galleta básica'), findsOneWidget);
    });

    testWidgets('feeding on Mascota updates the home tab', (tester) async {
      await seedFedPet(tester);
      final GoRouter router = await pumpApp(tester, kRoutesPath.dashboard);
      expect(find.byKey(HomeKeys.content), findsOneWidget);

      await goTo(tester, router, kRoutesPath.mascota);
      final Finder cookieButton = find.descendant(
        of: find.byKey(const ValueKey<String>('basic_cookie')),
        matching: find.byKey(PetKeys.foodFeedButton),
      );
      await tester.ensureVisible(cookieButton);
      await tester.tap(cookieButton);
      await settleUntil(tester, () => showsText(fedXp));
      expect(find.text('5'), findsOneWidget);

      await goTo(tester, router, kRoutesPath.dashboard);
      await settleUntil(tester, () => showsText(fedXp));

      expect(find.text(fedXp), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('feeding on home updates the Mascota tab', (tester) async {
      await seedFedPet(tester);
      final GoRouter router = await pumpApp(tester, kRoutesPath.mascota);
      expect(find.byKey(PetKeys.petScreen), findsOneWidget);

      await goTo(tester, router, kRoutesPath.dashboard);
      await tester.ensureVisible(find.byKey(PetKeys.feedButton));
      await tester.tap(find.byKey(PetKeys.feedButton));
      await settleUntil(tester, () => showsText(fedXp));

      await goTo(tester, router, kRoutesPath.mascota);
      await settleUntil(tester, () => showsText(fedXp));

      expect(find.byKey(PetKeys.petScreen), findsOneWidget);
      expect(find.text(fedXp), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });
  });
}
