import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/domain/types/unknown_type.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/tracking/presentation/constants/tracking_constants.dart';

import '../../../../../helpers/fake_error_logger.dart';
import '../../../../../helpers/fake_notification_service.dart';
import '../../../../../helpers/gesture_helpers.dart';

void main() {
  final DateTime startedAt = DateTime.utc(2026, 12, 19, 7);
  final DateTime now = startedAt.add(const Duration(minutes: 10));

  late ActiveRunSession? storedSession;
  late bool saveFails;
  late int actions;
  late List<RunSession> finishedRuns;
  late int exits;

  DateTime tappedAtOf(Unknown rawData) {
    actions++;
    if (saveFails) {
      throw CustomError.internalServer(
        message: kUserErrorMessages.storage,
        path: 'test',
      );
    }
    return rawData[RunSessionActionDto.tappedAtKey] as DateTime;
  }

  ActiveSessionController createController() => ActiveSessionController(
    getActiveRunSession: (_) async => storedSession,
    pauseRunSession: (rawData) async =>
        pauseRunSession(session: storedSession!, pausedAt: tappedAtOf(rawData)),
    resumeRunSession: (rawData) async => resumeRunSession(
      session: storedSession!,
      resumedAt: tappedAtOf(rawData),
    ),
    finishRunSession: (rawData) async {
      final DateTime endedAt = tappedAtOf(rawData);
      return RunSession(
        id: storedSession!.id,
        userId: storedSession!.userId,
        startedAt: startedAt,
        endedAt: endedAt,
        duration: endedAt.difference(startedAt),
        segments: closeTimeline(session: storedSession!, endedAt: endedAt),
      );
    },
    getCurrentTime: () => now,
    runNotifier: RunNotifier(
      service: FakeNotificationService(),
      getCurrentTime: () => now,
      errorLogger: FakeErrorLogger(),
    ),
    errorLogger: FakeErrorLogger(),
  );

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ActiveSessionScreen(
          onRunFinished: finishedRuns.add,
          onExit: () => exits++,
          controllerFactory: createController,
          companionBuilder: (_, state) => Text('companion:${state.name}'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> holdControl(WidgetTester tester, Key key, Duration hold) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(key)),
    );
    await holdFor(tester, hold + const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pump();
    await tester.pump();
  }

  Finder chipText(String text) => find.descendant(
    of: find.byKey(TrackingKeys.statusChip),
    matching: find.text(text),
  );

  // El cronómetro corriendo deja un Timer periódico: se quita la pantalla
  // al final para que el test no termine con timers pendientes.
  Future<void> disposeScreen(WidgetTester tester) {
    return tester.pumpWidget(const SizedBox());
  }

  setUp(() {
    storedSession = ActiveRunSession(
      id: AppUuid('session-id'),
      userId: AppUuid('user-id'),
      segments: startTimeline(startedAt),
    );
    saveFails = false;
    actions = 0;
    finishedRuns = [];
    exits = 0;
  });

  group('ActiveSessionScreen', () {
    testWidgets('shows the running session with its time', (tester) async {
      await pumpScreen(tester);

      expect(chipText(kTrackingStrings.activeChip), findsOneWidget);
      expect(find.text('10:00'), findsOneWidget);
      expect(find.text('companion:running'), findsOneWidget);
      await disposeScreen(tester);
    });

    testWidgets('pauses after holding the button', (tester) async {
      await pumpScreen(tester);

      await holdControl(
        tester,
        TrackingKeys.pauseResumeButton,
        kTrackingHoldDurations.pauseResume,
      );

      expect(chipText(kTrackingStrings.pausedChip), findsOneWidget);
      expect(find.text('companion:paused'), findsOneWidget);
      await disposeScreen(tester);
    });

    testWidgets('keeps the state and shows the error when saving fails', (
      tester,
    ) async {
      saveFails = true;
      await pumpScreen(tester);

      await holdControl(
        tester,
        TrackingKeys.pauseResumeButton,
        kTrackingHoldDurations.pauseResume,
      );

      expect(chipText(kTrackingStrings.activeChip), findsOneWidget);
      expect(find.byKey(TrackingKeys.errorBanner), findsOneWidget);
      expect(find.text(kUserErrorMessages.storage), findsOneWidget);
      await disposeScreen(tester);
    });

    testWidgets('ignores the controls while locked', (tester) async {
      await pumpScreen(tester);

      await tester.tap(find.byKey(TrackingKeys.lockButton));
      await tester.pump();
      await holdControl(
        tester,
        TrackingKeys.pauseResumeButton,
        kTrackingHoldDurations.pauseResume,
      );

      expect(find.byKey(TrackingKeys.slideToUnlock), findsOneWidget);
      expect(find.byKey(TrackingKeys.finishButton), findsNothing);
      expect(actions, 0);
      await disposeScreen(tester);
    });

    testWidgets('finishes after holding and reports the run once', (
      tester,
    ) async {
      await pumpScreen(tester);

      await holdControl(
        tester,
        TrackingKeys.finishButton,
        kTrackingHoldDurations.finish,
      );
      await tester.pump();

      expect(find.byKey(TrackingKeys.finishedView), findsOneWidget);
      expect(find.text('companion:finished'), findsOneWidget);
      expect(finishedRuns, hasLength(1));

      await tester.tap(find.byKey(TrackingKeys.backButton));
      await tester.pump();
      expect(exits, 1);
    });

    testWidgets('exits when there is no run in progress', (tester) async {
      storedSession = null;

      await pumpScreen(tester);
      await tester.pump();

      expect(exits, 1);
    });
  });
}
