import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/home/constants/home_constants.dart';
import 'package:running/app/home/constants/home_keys.dart';
import 'package:running/app/layout/widgets/bottom_nav.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/use_cases/interfaces/structure_use_case.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/tracking/presentation/constants/tracking_constants.dart';
import 'package:running/modules/pet/pet_module.dart';

import '../../../../test/helpers/seeders.dart';
import '../../../helpers/notification_helpers.dart';
import '../../../helpers/pump_helpers.dart';
import '../../../helpers/test_app.dart';

const String _runningSessionTable = 'RunningSession';
const Duration _frame = Duration(milliseconds: 50);
const Duration _holdMargin = Duration(milliseconds: 400);

void main() {
  useIntegrationTestApp();

  final Finder readyScreen = find.byKey(TrackingKeys.readyScreen);
  final Finder sessionScreen = find.byKey(TrackingKeys.sessionScreen);
  final Finder statusChip = find.byKey(TrackingKeys.statusChip);
  final Finder bottomNav = find.byType(BottomNav);

  Future<void> holdFor(WidgetTester tester, Duration duration) async {
    for (var elapsed = Duration.zero; elapsed < duration; elapsed += _frame) {
      await tester.pump(_frame);
    }
  }

  Future<void> holdControl(
    WidgetTester tester,
    Key key,
    Duration holdDuration,
  ) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(key)),
    );
    await holdFor(tester, holdDuration + _holdMargin);
    await gesture.up();
    await tester.pump();
  }

  Future<void> holdAndSlideToUnlock(WidgetTester tester) async {
    final Finder thumb = find.byKey(TrackingKeys.slideToUnlockThumb);
    final double trackWidth = tester
        .getSize(find.byKey(TrackingKeys.slideToUnlock))
        .width;
    const int steps = 12;

    final gesture = await tester.startGesture(tester.getCenter(thumb));
    await holdFor(tester, kTrackingHoldDurations.unlock + _holdMargin);
    for (var step = 0; step < steps; step++) {
      await gesture.moveBy(Offset(trackWidth / steps, 0));
      await tester.pump(_frame);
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
        await pumpUntilFound(tester, find.byKey(TrackingKeys.finishedView));
        expect(await countFinishedRuns(), 1);
        expect(await readActiveSession(), isNull);
        await pumpUntilNotification(tester, null);

        // Volver: la pestaña queda lista en 00:00 y vuelve la barra inferior.
        await tapVisible(tester, find.byKey(TrackingKeys.backButton));
        await pumpUntilFound(tester, readyScreen);
        await pumpUntilFound(tester, bottomNav);
        expect(sessionScreen, findsNothing);
        expect(find.text('00:00'), findsOneWidget);
      },
    );
  });
}
