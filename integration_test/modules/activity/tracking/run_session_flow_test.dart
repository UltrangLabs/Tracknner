import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/home/constants/home_constants.dart';
import 'package:running/app/home/constants/home_keys.dart';
import 'package:running/app/layout/widgets/bottom_nav.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/use_cases/interfaces/structure_use_case.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/tracking/presentation/constants/tracking_constants.dart';
import 'package:running/modules/gamification/gamification_module.dart';
import 'package:running/modules/pet/pet_module.dart';

import '../../../../test/helpers/seeders.dart';
import '../../../helpers/hold_helpers.dart';
import '../../../helpers/notification_helpers.dart';
import '../../../helpers/pump_helpers.dart';
import '../../../helpers/test_app.dart';

const String _runningSessionTable = 'RunningSession';

/// Arrastre que lleva la pantalla de la carrera hasta arriba.
const double kSessionScrollToTop = 1000;

void main() {
  useIntegrationTestApp();

  final Finder readyScreen = find.byKey(TrackingKeys.readyScreen);
  final Finder sessionScreen = find.byKey(TrackingKeys.sessionScreen);
  final Finder statusChip = find.byKey(TrackingKeys.statusChip);
  final Finder bottomNav = find.byType(BottomNav);

  Future<void> holdAndSlideToUnlock(WidgetTester tester) async {
    final Finder thumb = find.byKey(TrackingKeys.slideToUnlockThumb);
    // En pantallas chicas el deslizador puede quedar bajo el borde visible.
    await tester.ensureVisible(find.byKey(TrackingKeys.slideToUnlock));
    await tester.pump();
    final double trackWidth = tester
        .getSize(find.byKey(TrackingKeys.slideToUnlock))
        .width;
    const int steps = 12;

    final gesture = await startHeldGesture(
      tester,
      tester.getCenter(thumb),
      kTrackingHoldDurations.unlock,
    );
    for (var step = 0; step < steps; step++) {
      await gesture.moveBy(Offset(trackWidth / steps, 0));
      await tester.pump(kHoldFrame);
    }
    await gesture.up();
    await tester.pump();
  }

  Finder chipShowing(String text) =>
      find.descendant(of: statusChip, matching: find.text(text));

  Future<ActiveRunSession?> readActiveSession() {
    return sl<ExecuteGetActiveRunSessionUseCase>()(const NoParams());
  }

  Future<int> countFinishedRuns() async {
    final rows = await sl<LocalDbClient>().query(_runningSessionTable);

    return rows.length;
  }

  group('Sesión de carrera', () {
    testWidgets(
      'empieza, pausa, reanuda, bloquea y finaliza manteniendo presionado',
      (tester) async {
        await pumpTestApp(
          tester,
          seed: () async {
            final user = await seedUser();
            await seedPet(owner: user);
          },
        );
        await pumpUntilFound(tester, find.byKey(HomeKeys.content));

        // Pestaña «Carrera» en estado lista.
        await tapVisible(tester, find.text(kHomeStrings.startRunLabel));
        await pumpUntilFound(tester, readyScreen);
        expect(find.text('00:00'), findsOneWidget);

        // Empezar: la sesión se abre sin barra inferior, con la mascota.
        await tapVisible(tester, find.byKey(TrackingKeys.startButton));
        await pumpUntilFound(tester, sessionScreen);
        await pumpUntilFound(tester, find.byType(PetAvatar));
        expect(bottomNav, findsNothing);
        expect(chipShowing(kTrackingStrings.activeChip), findsOneWidget);
        await pumpUntilNotification(
          tester,
          kRunNotificationStrings.runningTitle,
        );

        // El cronómetro avanza en vivo.
        await pumpUntilFound(
          tester,
          find.descendant(
            of: find.byKey(TrackingKeys.timer),
            matching: find.textContaining(RegExp(r'^00:0[1-9]$')),
          ),
        );

        // Pausar y reanudar manteniendo presionado.
        await holdControl(
          tester,
          TrackingKeys.pauseResumeButton,
          kTrackingHoldDurations.pauseResume,
        );
        await pumpUntilFound(tester, chipShowing(kTrackingStrings.pausedChip));
        expect((await readActiveSession())?.state, isA<PausedState>());
        await pumpUntilNotification(
          tester,
          kRunNotificationStrings.pausedTitle,
        );

        await holdControl(
          tester,
          TrackingKeys.pauseResumeButton,
          kTrackingHoldDurations.pauseResume,
        );
        await pumpUntilFound(tester, chipShowing(kTrackingStrings.activeChip));
        expect((await readActiveSession())?.state, isA<RunningState>());
        await pumpUntilNotification(
          tester,
          kRunNotificationStrings.runningTitle,
        );

        // Bloquear: finalizar desaparece y aparece el deslizador.
        // En pantallas chicas el candado queda arriba, fuera de la vista.
        await tester.drag(
          find
              .descendant(of: sessionScreen, matching: find.byType(Scrollable))
              .first,
          const Offset(0, kSessionScrollToTop),
        );
        await tester.pump(kHoldFrame);
        await tapVisible(tester, find.byKey(TrackingKeys.lockButton));
        await pumpUntilFound(tester, find.byKey(TrackingKeys.slideToUnlock));
        expect(find.byKey(TrackingKeys.finishButton), findsNothing);

        await holdAndSlideToUnlock(tester);
        await pumpUntilFound(tester, find.byKey(TrackingKeys.finishButton));

        // Finalizar manteniendo presionado: la carrera queda guardada.
        await holdControl(
          tester,
          TrackingKeys.finishButton,
          kTrackingHoldDurations.finish,
        );
        // Sale de la pantalla completa al resumen, con la barra inferior.
        await pumpUntilFound(tester, find.byKey(RewardsKeys.summaryScreen));
        expect(bottomNav, findsOneWidget);
        expect(await countFinishedRuns(), 1);
        expect(await readActiveSession(), isNull);
        await pumpUntilNotification(tester, null);

        // La pestaña «Carrera» queda lista en 00:00.
        await tapVisible(
          tester,
          find.descendant(of: bottomNav, matching: find.text('Carrera')),
        );
        await pumpUntilFound(tester, readyScreen);
        expect(sessionScreen, findsNothing);
        expect(find.text('00:00'), findsOneWidget);
      },
    );
  });
}
