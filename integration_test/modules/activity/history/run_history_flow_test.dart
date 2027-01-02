import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/home/constants/home_keys.dart';
import 'package:running/app/layout/widgets/bottom_nav.dart';
import 'package:running/app/router/config/menu_items.dart';
import 'package:running/app/router/constants/routes_path_constant.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/tracking/presentation/constants/tracking_constants.dart';
import 'package:running/modules/gamification/gamification_module.dart';
import 'package:running/modules/pet/pet_module.dart';

import '../../../../test/helpers/seeders.dart';
import '../../../helpers/hold_helpers.dart';
import '../../../helpers/pump_helpers.dart';
import '../../../helpers/test_app.dart';

/// Cuánto se desplaza el detalle en cada paso al buscar un widget.
const double kDetailScrollStep = 200;

void main() {
  useIntegrationTestApp();

  final Finder historyScreen = find.byKey(HistoryKeys.historyScreen);
  final Finder historyList = find.byKey(HistoryKeys.historyList);
  final Finder detailScreen = find.byKey(HistoryKeys.detailScreen);
  final Finder todayRuns = find.byKey(HistoryKeys.todayRunsSummary);
  final Finder readyScreen = find.byKey(TrackingKeys.readyScreen);

  Finder tab(String route) => find.descendant(
    of: find.byType(BottomNav),
    matching: find.text(
      appMenuItems.firstWhere((item) => item.link == route).title,
    ),
  );

  Future<void> openTab(WidgetTester tester, String route) async {
    await tapVisible(tester, tab(route));
    await tester.pump();
  }

  Finder inList(Finder finder) =>
      find.descendant(of: historyList, matching: finder);

  /// La mascota se muestra en la tarjeta de cada carrera que la tuvo.
  Finder petAvatarsInList() => inList(find.byType(PetAvatar));

  Future<void> startApp(WidgetTester tester, {SeedDatabase? seed}) async {
    await pumpTestApp(tester, seed: seed);
    await pumpUntilFound(tester, find.byKey(HomeKeys.content));
  }

  group('Historial de carreras', () {
    testWidgets('sin carreras explica que aún no hay ninguna', (tester) async {
      await startApp(
        tester,
        seed: () async {
          final user = await seedUser();
          await seedPet(owner: user);
        },
      );

      await openTab(tester, kRoutesPath.historia);
      await pumpUntilFound(tester, find.byKey(HistoryKeys.historyEmpty));

      // «Carrera» no muestra las carreras de hoy si no hay ninguna.
      await openTab(tester, kRoutesPath.carrera);
      await pumpUntilFound(tester, readyScreen);
      expect(todayRuns, findsNothing);
    });

    testWidgets(
      'lista las carreras de la más reciente, con la mascota, y abre el detalle',
      (tester) async {
        final DateTime now = DateTime.now().toUtc();
        final DateTime localNow = DateTime.now();
        // Un minuto después de la medianoche local: siempre es «hoy».
        final DateTime startOfToday = DateTime(
          localNow.year,
          localNow.month,
          localNow.day,
          0,
          1,
        ).toUtc();
        await startApp(
          tester,
          seed: () async {
            final user = await seedUser();
            final pet = await seedPet(owner: user);
            await seedRunSession(
              owner: user,
              startedAt: now.subtract(const Duration(days: 3)),
              activeDuration: const Duration(minutes: 20),
              pet: pet,
            );
            await seedRunSession(
              owner: user,
              startedAt: now.subtract(const Duration(days: 2)),
              activeDuration: const Duration(minutes: 30),
            );
            await seedRunSession(
              owner: user,
              startedAt: startOfToday,
              activeDuration: const Duration(minutes: 40),
              pet: pet,
            );
          },
        );

        // «Carrera» lista solo la carrera de hoy, debajo de «Empezar».
        await openTab(tester, kRoutesPath.carrera);
        await pumpUntilFound(tester, todayRuns);
        expect(
          find.descendant(of: todayRuns, matching: find.text('40:00')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: todayRuns, matching: find.text('30:00')),
          findsNothing,
        );

        // Historial: de la más reciente a la más antigua, mascota en dos.
        await openTab(tester, kRoutesPath.historia);
        await pumpUntilFound(tester, historyList);
        await pumpUntil(
          tester,
          condition: () => petAvatarsInList().evaluate().length == 2,
          description: 'la mascota en las dos carreras que la tuvieron',
        );
        final double newest = tester.getTopLeft(inList(find.text('40:00'))).dy;
        final double middle = tester.getTopLeft(inList(find.text('30:00'))).dy;
        final double oldest = tester.getTopLeft(inList(find.text('20:00'))).dy;
        expect(newest, lessThan(middle));
        expect(middle, lessThan(oldest));

        // Detalle de la carrera con la mascota, y volver a la lista.
        await tapVisible(tester, inList(find.text('40:00')));
        await pumpUntilFound(tester, detailScreen);
        await pumpUntilFound(
          tester,
          find.descendant(of: detailScreen, matching: find.byType(PetAvatar)),
        );
        expect(
          tester.widget<Text>(find.byKey(HistoryKeys.detailActiveTime)).data,
          '40:00',
        );
        // El detalle es una lista: en pantallas chicas el mapa queda abajo y
        // no se construye hasta que se desplaza.
        await tester.scrollUntilVisible(
          find.byKey(HistoryKeys.mapPlaceholder),
          kDetailScrollStep,
          scrollable: find.descendant(
            of: detailScreen,
            matching: find.byType(Scrollable),
          ),
        );
        expect(find.byKey(HistoryKeys.mapPlaceholder), findsOneWidget);

        await tapVisible(tester, find.byKey(HistoryKeys.backButton));
        await pumpUntilGone(tester, detailScreen);
        expect(historyList, findsOneWidget);
      },
    );

    testWidgets(
      'una carrera recién terminada aparece con la mascota en el historial',
      (tester) async {
        await startApp(
          tester,
          seed: () async {
            final user = await seedUser();
            await seedPet(owner: user);
          },
        );

        // Abrir el historial antes: la pestaña sigue viva y debe recargarse.
        await openTab(tester, kRoutesPath.historia);
        await pumpUntilFound(tester, find.byKey(HistoryKeys.historyEmpty));

        // Correr unos segundos y finalizar.
        await openTab(tester, kRoutesPath.carrera);
        await pumpUntilFound(tester, readyScreen);
        await tapVisible(tester, find.byKey(TrackingKeys.startButton));
        await pumpUntilFound(tester, find.byKey(TrackingKeys.sessionScreen));
        await pumpUntilFound(
          tester,
          find.descendant(
            of: find.byKey(TrackingKeys.timer),
            matching: find.textContaining(RegExp(r'^00:0[1-9]$')),
          ),
        );
        await holdControl(
          tester,
          TrackingKeys.finishButton,
          kTrackingHoldDurations.finish,
        );
        // Al terminar se abre su resumen, que cierra la carrera.
        await pumpUntilFound(tester, find.byKey(RewardsKeys.summaryScreen));
        await openTab(tester, kRoutesPath.carrera);
        await pumpUntilFound(tester, readyScreen);

        // «Carrera» ya lista la carrera de hoy.
        await pumpUntilFound(tester, todayRuns);

        // El historial se recargó con la carrera nueva y su mascota.
        await openTab(tester, kRoutesPath.historia);
        await pumpUntilFound(tester, historyList);
        await pumpUntil(
          tester,
          condition: () => petAvatarsInList().evaluate().length == 1,
          description: 'la mascota en la carrera recién terminada',
        );
        expect(find.byKey(HistoryKeys.historyEmpty), findsNothing);
        expect(historyScreen, findsOneWidget);
      },
    );
  });
}
