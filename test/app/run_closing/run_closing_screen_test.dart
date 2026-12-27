import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/run_closing/constants/run_closing_constants.dart';
import 'package:running/app/run_closing/controllers/run_closing_controller.dart';
import 'package:running/app/run_closing/run_closing_coordinator.dart';
import 'package:running/app/run_closing/run_closing_result.dart';
import 'package:running/app/run_closing/screens/run_closing_screen.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/gamification/gamification_module.dart';
import 'package:running/modules/pet/pet_module.dart';

import '../../helpers/fake_error_logger.dart';
import '../../modules/gamification/rewards/presentation/reward_fixtures.dart';

/// Coordinador falso: cada cierre consume la siguiente respuesta.
class _FakeCoordinator implements RunClosingCoordinator {
  final List<Future<RunClosingResult> Function()> responses;
  final List<AppUuid> closedSessions = [];

  _FakeCoordinator(this.responses);

  @override
  Future<RunClosingResult> closeRun(AppUuid sessionId) {
    closedSessions.add(sessionId);
    return responses.removeAt(0)();
  }

  @override
  Future<void> completeRun(RunSession run) async {}
}

RunClosingResult _result() {
  return RunClosingResult(
    reward: rewardWith(),
    mission: missionWith(status: DailyMissionStatus.completed),
    activeDuration: const Duration(minutes: 15),
    pet: Pet(
      id: AppUuid('pet-id'),
      userId: AppUuid('user-id'),
      name: 'Toby',
      breed: 'Beagle',
      imageAssetName: kAvailablePets.first.imagePath,
      level: 1,
      experience: 0,
    ),
  );
}

void main() {
  const String sessionId = '0b9f1c2e-7d4a-4c8e-9f3b-2a6d5e8c1f70';
  late int exits;

  setUp(() => exits = 0);

  Future<void> pumpScreen(
    WidgetTester tester,
    _FakeCoordinator coordinator,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RunClosingScreen(
          sessionId: sessionId,
          onExit: () => exits++,
          companion: const Text('companion'),
          controllerFactory: () => RunClosingController(
            coordinator: coordinator,
            errorLogger: FakeErrorLogger(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('RunClosingScreen', () {
    testWidgets('shows a loader while the run is closing', (tester) async {
      final Completer<RunClosingResult> closing = Completer();
      final coordinator = _FakeCoordinator([() => closing.future]);

      await pumpScreen(tester, coordinator);

      expect(find.byKey(RunClosingKeys.loading), findsOneWidget);
      expect(find.text('Calculando tus monedas…'), findsOneWidget);
      expect(coordinator.closedSessions, [AppUuid(sessionId)]);

      closing.complete(_result());
      await tester.pump();
    });

    testWidgets('shows the run summary with the companion once closed', (
      tester,
    ) async {
      await pumpScreen(tester, _FakeCoordinator([() async => _result()]));
      await tester.pump();

      expect(find.byKey(RewardsKeys.summaryScreen), findsOneWidget);
      expect(find.text('companion'), findsOneWidget);
      expect(find.text('¡Misión cumplida!'), findsOneWidget);
    });

    testWidgets('a failure shows a safe message and retry closes again', (
      tester,
    ) async {
      final coordinator = _FakeCoordinator([
        () async => throw CustomError.internalServer(
          message: 'No pudimos guardar los datos',
          path: 'test',
        ),
        () async => _result(),
      ]);

      await pumpScreen(tester, coordinator);
      await tester.pump();

      expect(find.byKey(RunClosingKeys.error), findsOneWidget);
      expect(find.text('No pudimos guardar los datos'), findsOneWidget);

      await tester.tap(find.byKey(RunClosingKeys.retryButton));
      await tester.pump();
      await tester.pump();

      expect(coordinator.closedSessions, hasLength(2));
      expect(find.byKey(RewardsKeys.summaryScreen), findsOneWidget);
    });

    testWidgets('the error can go back home', (tester) async {
      await pumpScreen(
        tester,
        _FakeCoordinator([
          () async => throw CustomError.internalServer(path: 'test'),
        ]),
      );
      await tester.pump();

      await tester.tap(find.byKey(RunClosingKeys.exitButton));

      expect(exits, 1);
    });

    testWidgets('the summary exit button calls onExit', (tester) async {
      await pumpScreen(tester, _FakeCoordinator([() async => _result()]));
      await tester.pump();

      await tester.ensureVisible(find.byKey(RewardsKeys.exitButton));
      await tester.tap(find.byKey(RewardsKeys.exitButton));

      expect(exits, 1);
    });
  });
}
