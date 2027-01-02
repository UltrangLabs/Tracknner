import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';

import '../../../../../helpers/custom_error_matchers.dart';

void main() {
  final startedAt = DateTime.utc(2026, 12, 19, 7);

  DateTime minutesAfterStart(int minutes) {
    return startedAt.add(Duration(minutes: minutes));
  }

  ActiveRunSession runningSession() {
    return ActiveRunSession(
      id: AppUuid('session-id'),
      userId: AppUuid('user-id'),
      segments: startTimeline(startedAt),
    );
  }

  group('startTimeline', () {
    test('opens a single active segment at the start', () {
      final session = runningSession();

      expect(session.segments, hasLength(1));
      expect(session.currentSegment.type, SegmentType.active);
      expect(session.currentSegment.isOpen, isTrue);
      expect(session.startedAt, startedAt);
      expect(session.state, isA<RunningState>());
    });
  });

  group('pauseRunSession', () {
    test('closes the active segment and opens a pause', () {
      final session = pauseRunSession(
        session: runningSession(),
        pausedAt: minutesAfterStart(5),
      );

      expect(session.state, isA<PausedState>());
      expect(session.state.since, minutesAfterStart(5));
      expect(session.segments, hasLength(2));
      expect(session.segments.first.endedAt, minutesAfterStart(5));
      expect(session.currentSegment.type, SegmentType.pause);
      expect(session.currentSegment.startedAt, minutesAfterStart(5));
    });

    test('rejects pausing a session that is already paused', () {
      final paused = pauseRunSession(
        session: runningSession(),
        pausedAt: minutesAfterStart(5),
      );

      expect(
        () => pauseRunSession(session: paused, pausedAt: minutesAfterStart(6)),
        throwsCustomError(kErrorCodes.conflict),
      );
    });

    test('rejects a pause before the current segment starts', () {
      expect(
        () => pauseRunSession(
          session: runningSession(),
          pausedAt: minutesAfterStart(-1),
        ),
        throwsValidationError('pausedAt'),
      );
    });
  });

  group('resumeRunSession', () {
    test('closes the pause and opens a new active segment', () {
      final paused = pauseRunSession(
        session: runningSession(),
        pausedAt: minutesAfterStart(5),
      );

      final session = resumeRunSession(
        session: paused,
        resumedAt: minutesAfterStart(8),
      );

      expect(session.state, isA<RunningState>());
      expect(session.segments, hasLength(3));
      expect(session.segments[1].endedAt, minutesAfterStart(8));
      expect(session.currentSegment.type, SegmentType.active);
      expect(session.currentSegment.startedAt, minutesAfterStart(8));
    });

    test('rejects resuming a session that is running', () {
      expect(
        () => resumeRunSession(
          session: runningSession(),
          resumedAt: minutesAfterStart(1),
        ),
        throwsCustomError(kErrorCodes.conflict),
      );
    });

    test('rejects a resume before the pause starts', () {
      final paused = pauseRunSession(
        session: runningSession(),
        pausedAt: minutesAfterStart(5),
      );

      expect(
        () =>
            resumeRunSession(session: paused, resumedAt: minutesAfterStart(4)),
        throwsValidationError('resumedAt'),
      );
    });
  });

  group('closeTimeline', () {
    test('closes the current segment at the end', () {
      final segments = closeTimeline(
        session: runningSession(),
        endedAt: minutesAfterStart(15),
      );

      expect(segments, hasLength(1));
      expect(segments.single.endedAt, minutesAfterStart(15));
      expect(segments.every((segment) => !segment.isOpen), isTrue);
    });

    test('closes a session that ends while paused', () {
      final paused = pauseRunSession(
        session: runningSession(),
        pausedAt: minutesAfterStart(10),
      );

      final segments = closeTimeline(
        session: paused,
        endedAt: minutesAfterStart(12),
      );

      expect(segments, hasLength(2));
      expect(segments.last.type, SegmentType.pause);
      expect(segments.last.endedAt, minutesAfterStart(12));
    });

    test('rejects an end before the current segment starts', () {
      expect(
        () => closeTimeline(
          session: runningSession(),
          endedAt: minutesAfterStart(-1),
        ),
        throwsValidationError('endedAt'),
      );
    });
  });

  group('validateNotInFuture', () {
    test('accepts an instant before or equal to now', () {
      expect(
        () => validateNotInFuture(
          at: minutesAfterStart(5),
          now: minutesAfterStart(5),
          field: 'endedAt',
        ),
        returnsNormally,
      );
    });

    test('rejects an instant after now', () {
      expect(
        () => validateNotInFuture(
          at: minutesAfterStart(6),
          now: minutesAfterStart(5),
          field: 'endedAt',
        ),
        throwsValidationError('endedAt'),
      );
    });
  });

  group('calculateActiveDuration', () {
    test('counts an open active segment until now', () {
      final duration = calculateActiveDuration(
        segments: runningSession().segments,
        now: minutesAfterStart(15),
      );

      expect(duration, const Duration(minutes: 15));
    });

    test('excludes the time spent in pauses', () {
      final paused = pauseRunSession(
        session: runningSession(),
        pausedAt: minutesAfterStart(5),
      );
      final resumed = resumeRunSession(
        session: paused,
        resumedAt: minutesAfterStart(8),
      );

      final duration = calculateActiveDuration(
        segments: closeTimeline(
          session: resumed,
          endedAt: minutesAfterStart(20),
        ),
        now: minutesAfterStart(30),
      );

      expect(duration, const Duration(minutes: 17));
    });

    test('does not grow while the session is paused', () {
      final paused = pauseRunSession(
        session: runningSession(),
        pausedAt: minutesAfterStart(5),
      );

      final duration = calculateActiveDuration(
        segments: paused.segments,
        now: minutesAfterStart(40),
      );

      expect(duration, const Duration(minutes: 5));
    });

    test('compares instants regardless of the time zone', () {
      final duration = calculateActiveDuration(
        segments: runningSession().segments,
        now: minutesAfterStart(10).toLocal(),
      );

      expect(duration, const Duration(minutes: 10));
    });
  });
}
