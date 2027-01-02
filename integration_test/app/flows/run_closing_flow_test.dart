import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/daily_summary/constants/daily_summary_constants.dart';
import 'package:running/app/home/constants/home_keys.dart';
import 'package:running/app/layout/widgets/bottom_nav.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/tracking/presentation/constants/tracking_constants.dart';
import 'package:running/modules/gamification/gamification_module.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../test/helpers/database_reader.dart';
import '../../../test/helpers/seeders.dart';
import '../../helpers/hold_helpers.dart';
import '../../helpers/pump_helpers.dart';
import '../../helpers/test_app.dart';

void main() {
  useIntegrationTestApp();

  final Finder bottomNav = find.byType(BottomNav);
  final Finder summaryScreen = find.byKey(RewardsKeys.summaryScreen);

  Finder navTab(String title) =>
      find.descendant(of: bottomNav, matching: find.text(title));

  group('Cierre de carrera', () {
    testWidgets(
      'paga la carrera, cumple la misión y muestra el resumen en la pestaña',
      (tester) async {
        late User user;

        await pumpTestApp(
          tester,
          seed: () async {
            user = await seedUser(virtualCoins: 0);
            await seedPet(owner: user);
            // Carrera en curso desde hace 15 minutos: cumple la misión fácil.
            await sl<ExecuteStartRunSessionUseCase>(
              instanceName: startRunSessionActionName,
            )({
              StartRunSessionDto.userIdKey: user.id.value,
              StartRunSessionDto.startedAtKey: DateTime.now().toUtc().subtract(
                const Duration(minutes: 15),
              ),
            });
          },
        );
        await pumpUntilFound(tester, find.byKey(HomeKeys.content));

        // «Carrera» abre la sesión en curso; se finaliza manteniendo.
        await tapVisible(tester, navTab('Carrera'));
        await pumpUntilFound(tester, find.byKey(TrackingKeys.sessionScreen));
        await pumpUntilFound(tester, find.byKey(TrackingKeys.finishButton));
        await holdControl(
          tester,
          TrackingKeys.finishButton,
          kTrackingHoldDurations.finish,
        );

        // Resumen dentro de «Resumen», con la barra inferior.
        await pumpUntilFound(tester, summaryScreen);
        await pumpUntilFound(tester, find.text('¡Misión cumplida!'));
        expect(bottomNav, findsOneWidget);
        expect(find.text('+100'), findsWidgets);
        expect((await readUserById(user.id))?.virtualCoins, 100);

        // Atrás: «Tu día» con la carrera y las monedas de hoy.
        await tester.binding.handlePopRoute();
        await pumpUntilFound(tester, find.byKey(DailySummaryKeys.todayScreen));
        await pumpUntilFound(tester, find.text('100 / 350'));
        expect(find.byType(RunHistoryCard), findsOneWidget);

        // Inicio con el saldo nuevo y la misión cumplida.
        await tapVisible(tester, navTab('Inicio'));
        await pumpUntilFound(tester, find.byKey(HomeKeys.content));
        await pumpUntilFound(tester, find.text('100'));
        await pumpUntilFound(tester, find.text('MISIÓN CUMPLIDA'));
      },
    );

    testWidgets('sin carreras hoy, «Resumen» invita a correr', (tester) async {
      await pumpTestApp(
        tester,
        seed: () async {
          final user = await seedUser();
          await seedPet(owner: user);
        },
      );
      await pumpUntilFound(tester, find.byKey(HomeKeys.content));

      await tapVisible(tester, navTab('Resumen'));
      await pumpUntilFound(tester, find.byKey(DailySummaryKeys.noRunsScreen));
      expect(find.text('Aún no corres hoy'), findsOneWidget);
      await pumpUntilFound(tester, find.text('MISIÓN DIARIA'));
    });
  });
}
