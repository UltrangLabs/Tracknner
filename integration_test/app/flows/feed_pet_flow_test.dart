import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/home/constants/home_keys.dart';
import 'package:running/app/layout/widgets/bottom_nav.dart';
import 'package:running/modules/pet/pet_core/presentation/constants/pet_constants.dart';
import 'package:running/modules/pet/pet_core/presentation/constants/pet_keys.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../test/helpers/database_reader.dart';
import '../../../test/helpers/seeders.dart';
import '../../helpers/pump_helpers.dart';
import '../../helpers/test_app.dart';

void main() {
  useIntegrationTestApp();

  final homeContent = find.byKey(HomeKeys.content);
  final feedButton = find.byKey(PetKeys.feedButton);
  final celebration = find.byKey(PetKeys.levelUpCelebration);
  final closeCelebration = find.byKey(PetKeys.levelUpCloseButton);
  final basicCookieReward = find.text('Galleta básica · +25 XP');

  group('Alimentar a la mascota', () {
    testWidgets('sube de nivel con la galleta y avisa cuando faltan monedas', (
      tester,
    ) async {
      late User user;

      await pumpTestApp(
        tester,
        seed: () async {
          user = await seedUser(virtualCoins: 30);
          await seedPet(owner: user, experience: 90);
        },
      );
      await pumpUntilFound(tester, homeContent);
      await pumpUntilFound(tester, basicCookieReward);

      await tapVisible(tester, feedButton);
      await pumpUntilFound(tester, celebration);

      expect(find.text(levelUpTitleFor(2)), findsOneWidget);
      await pumpUntilFound(tester, find.text(levelLabelFor(2)));
      expect(find.text('5'), findsOneWidget);
      expect(
        find.text(experienceLabel(experience: 15, goal: 150)),
        findsOneWidget,
      );

      final fedPet = await readPetByUser(user.id);
      expect(fedPet?.level, 2);
      expect(fedPet?.experience, 15);
      expect((await readUsers()).single.virtualCoins, 5);

      await tapVisible(tester, closeCelebration);
      await pumpUntilGone(tester, celebration);

      await tapVisible(tester, feedButton);
      await pumpUntilFound(tester, find.text(kPetStrings.notEnoughCoins));

      expect(celebration, findsNothing);
      final unchangedPet = await readPetByUser(user.id);
      expect(unchangedPet?.level, 2);
      expect(unchangedPet?.experience, 15);
      expect((await readUsers()).single.virtualCoins, 5);
    });

    testWidgets('alimenta desde la pestaña Mascota y el Inicio lo refleja', (
      tester,
    ) async {
      late User user;
      final Finder bottomNav = find.byType(BottomNav);
      final Finder cookieFeedButton = find.descendant(
        of: find.byKey(const ValueKey<String>('basic_cookie')),
        matching: find.byKey(PetKeys.foodFeedButton),
      );
      final String fedXp = experienceLabel(experience: 65, goal: 100);

      await pumpTestApp(
        tester,
        seed: () async {
          user = await seedUser(virtualCoins: 30);
          await seedPet(owner: user, experience: 40);
        },
      );
      await pumpUntilFound(tester, homeContent);

      await tester.tap(
        find.descendant(of: bottomNav, matching: find.text('Mascota')),
      );
      await pumpUntilFound(tester, find.byKey(PetKeys.foodCatalog));

      expect(
        find.descendant(
          of: find.byKey(const ValueKey<String>('kibble')),
          matching: find.byKey(PetKeys.foodFeedButton),
        ),
        findsOneWidget,
      );
      expect(find.byKey(PetKeys.foodComingSoon), findsNothing);
      expect(find.byKey(PetKeys.accessoriesComingSoon), findsOneWidget);

      await tapVisible(tester, cookieFeedButton);
      await pumpUntilFound(tester, find.text(fedXp));

      expect(celebration, findsNothing);
      final fedPet = await readPetByUser(user.id);
      expect(fedPet?.level, 1);
      expect(fedPet?.experience, 65);
      expect((await readUsers()).single.virtualCoins, 5);

      await tester.tap(
        find.descendant(of: bottomNav, matching: find.text('Inicio')),
      );
      await pumpUntilFound(tester, find.text(fedXp));

      expect(find.text('5'), findsOneWidget);
    });
  });
}
