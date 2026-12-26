import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/user_error_messages.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/domain/types/unknown_type.dart';
import 'package:running/modules/activity/activity_module.dart';

import '../../../../../helpers/fake_error_logger.dart';

void main() {
  final DateTime startedAt = DateTime.utc(2026, 12, 19, 7);
  DateTime minutesAfterStart(int minutes) =>
      startedAt.add(Duration(minutes: minutes));

  late DateTime now;
  late ActiveRunSession? storedSession;
  late List<DateTime> actionTimes;
  late bool saveFails;
  late ActiveSessionController controller;

  DateTime tappedAtOf(Unknown rawData) {
    final DateTime tappedAt =
        rawData[RunSessionActionDto.tappedAtKey] as DateTime;
    actionTimes.add(tappedAt);

    if (saveFails) {
      throw CustomError.internalServer(
        message: kUserErrorMessages.storage,
        path: 'test',
      );
    }

    return tappedAt;
  }

  setUp(() {
    now = minutesAfterStart(10);
    storedSession = ActiveRunSession(
      id: AppUuid('session-id'),
      userId: AppUuid('user-id'),
      segments: startTimeline(startedAt),
    );
    actionTimes = [];
    saveFails = false;
    controller = ActiveSessionController(
      getActiveRunSession: (_) async => storedSession,
      pauseRunSession: (rawData) async => pauseRunSession(
        session: storedSession!,
        pausedAt: tappedAtOf(rawData),
      ),
      resumeRunSession: (rawData) async => resumeRunSession(
        session: storedSession!,
        resumedAt: tappedAtOf(rawData),
      ),
      finishRunSession: (rawData) async {
        final DateTime endedAt = tappedAtOf(rawData);
        final segments = closeTimeline(
          session: storedSession!,
          endedAt: endedAt,
        );
        return RunSession(
          id: storedSession!.id,
          userId: storedSession!.userId,
          startedAt: startedAt,
          endedAt: endedAt,
          duration: calculateActiveDuration(segments: segments, now: endedAt),
          segments: segments,
        );
      },
      getCurrentTime: () => now,
      errorLogger: FakeErrorLogger(),
    );
  });
  tearDown(() => controller.dispose());

  ActiveRunSession? shownSession() => switch (controller.data) {
    ActiveView(:final session) => session,
    _ => null,
  };

  group('ActiveSessionController.load', () {
    test('recovers the run in progress with its time', () async {
      await controller.load();

      expect(shownSession()?.id, storedSession!.id);
      expect(controller.activeDurationNow(), const Duration(minutes: 10));
      expect(controller.hasNoActiveRun, isFalse);
    });

    test('reports when there is no run in progress', () async {
      storedSession = null;

      await controller.load();

      expect(controller.data, isNull);
      expect(controller.hasNoActiveRun, isTrue);
    });
  });

  group('ActiveSessionController actions', () {
    setUp(() => controller.load());

    test('shows the paused run after saving it', () async {
      await controller.pause();

      expect(shownSession()?.state, isA<PausedState>());
      expect(actionTimes, [minutesAfterStart(10)]);
    });

    test(
      'keeps the running state and shows the error when saving fails',
      () async {
        saveFails = true;

        await controller.pause();

        expect(shownSession()?.state, isA<RunningState>());
        expect(controller.errorMessage, kUserErrorMessages.storage);
      },
    );

    test('retries with the original tap time', () async {
      saveFails = true;
      await controller.pause();
      now = minutesAfterStart(12);
      saveFails = false;

      await controller.retry();

      expect(shownSession()?.state, isA<PausedState>());
      expect(shownSession()?.state.since, minutesAfterStart(10));
      expect(actionTimes, [minutesAfterStart(10), minutesAfterStart(10)]);
    });

    test('shows the finished run with its active time', () async {
      now = minutesAfterStart(25);

      await controller.finish();

      final view = controller.data;
      expect(view, isA<FinishedView>());
      expect((view! as FinishedView).run.duration, const Duration(minutes: 25));
      expect(controller.activeDurationNow(), const Duration(minutes: 25));
    });
  });

  group('ActiveSessionController lock', () {
    setUp(() => controller.load());

    test('ignores every action while locked', () async {
      controller.lock();

      await controller.pause();
      await controller.resume();
      await controller.finish();

      expect(controller.isLocked, isTrue);
      expect(actionTimes, isEmpty);
      expect(shownSession()?.state, isA<RunningState>());
    });

    test('accepts actions again after unlocking', () async {
      controller.lock();
      controller.unlock();

      await controller.pause();

      expect(shownSession()?.state, isA<PausedState>());
    });
  });
}
