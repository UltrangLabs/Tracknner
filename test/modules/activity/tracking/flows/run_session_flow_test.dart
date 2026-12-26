import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/di/app_di.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/use_cases/interfaces/structure_use_case.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/profile/account/domain/entities/user_entity.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/fake_notification_service.dart';
import '../../../../helpers/seeders.dart';
import '../../../../helpers/test_dependencies.dart';

const String _runningSessionTable = 'RunningSession';
const String _segmentTable = 'RunSessionSegment';

void main() {
  useTestDependencies();

  ExecuteStartRunSessionUseCase startRunSession() =>
      sl<ExecuteStartRunSessionUseCase>(
        instanceName: startRunSessionActionName,
      );
  ExecutePauseRunSessionUseCase pauseRunSession() =>
      sl<ExecutePauseRunSessionUseCase>(
        instanceName: pauseRunSessionActionName,
      );
  ExecuteResumeRunSessionUseCase resumeRunSession() =>
      sl<ExecuteResumeRunSessionUseCase>(
        instanceName: resumeRunSessionActionName,
      );
  ExecuteFinishRunSessionUseCase finishRunSession() =>
      sl<ExecuteFinishRunSessionUseCase>();
  ExecuteGetActiveRunSessionUseCase getActiveRunSession() =>
      sl<ExecuteGetActiveRunSessionUseCase>();

  // Horas en el pasado: los casos de uso rechazan las futuras.
  final DateTime runStartedAt = DateTime.utc(2026, 12, 19, 7);
  DateTime minutesAfterStart(int minutes) =>
      runStartedAt.add(Duration(minutes: minutes));

  Future<ActiveRunSession> startFor(User user, {DateTime? startedAt}) {
    return startRunSession()({
      StartRunSessionDto.userIdKey: user.id.value,
      StartRunSessionDto.startedAtKey: startedAt ?? runStartedAt,
    });
  }

  Map<String, Object?> tappedAtAction(DateTime tappedAt) => {
    RunSessionActionDto.tappedAtKey: tappedAt,
  };

  Future<int> countRows(String table) async {
    final rows = await sl<LocalDbClient>().query(table);

    return rows.length;
  }

  group('Start → Pause → Resume → Finish', () {
    test('saves the run with its active time, without pauses', () async {
      final user = await seedUser();
      final active = await startFor(user);
      await pauseRunSession()(tappedAtAction(minutesAfterStart(10)));
      await resumeRunSession()(tappedAtAction(minutesAfterStart(15)));

      final run = await finishRunSession()(
        tappedAtAction(minutesAfterStart(30)),
      );

      expect(run.id, active.id);
      expect(run.userId, user.id);
      expect(run.startedAt, runStartedAt);
      expect(run.endedAt, minutesAfterStart(30));
      expect(run.duration, const Duration(minutes: 25));
      expect(run.segments.map((segment) => segment.type), [
        SegmentType.active,
        SegmentType.pause,
        SegmentType.active,
      ]);
      expect(run.segments.every((segment) => !segment.isOpen), isTrue);
      expect(await countRows(_runningSessionTable), 1);
      expect(await countRows(_segmentTable), 3);
      expect(await getActiveRunSession()(const NoParams()), isNull);
    });

    test('recovers the active session with its state', () async {
      final user = await seedUser();
      final active = await startFor(user);
      await pauseRunSession()(tappedAtAction(minutesAfterStart(10)));

      final recovered = await getActiveRunSession()(const NoParams());

      expect(recovered, isNotNull);
      expect(recovered!.id, active.id);
      expect(recovered.startedAt, runStartedAt);
      expect(recovered.state, isA<PausedState>());
      expect(recovered.state.since, minutesAfterStart(10));
      expect(
        calculateActiveDuration(
          segments: recovered.segments,
          now: minutesAfterStart(20),
        ),
        const Duration(minutes: 10),
      );
    });

    test('returns null when there is no active session', () async {
      expect(await getActiveRunSession()(const NoParams()), isNull);
    });
  });

  group('Retry with the same time', () {
    test('a second finish gives 404 and does not duplicate the run', () async {
      final user = await seedUser();
      await startFor(user);
      final endedAt = minutesAfterStart(15);
      await finishRunSession()(tappedAtAction(endedAt));

      await expectLater(
        finishRunSession()(tappedAtAction(endedAt)),
        throwsCustomError(kErrorCodes.notFound),
      );
      expect(await countRows(_runningSessionTable), 1);
    });
  });

  group('Errors', () {
    test('rejects starting while a run is active', () async {
      final user = await seedUser();
      await startFor(user);

      await expectLater(
        startFor(user, startedAt: minutesAfterStart(1)),
        throwsCustomError(kErrorCodes.conflict),
      );
    });

    test('rejects pausing a run that is already paused', () async {
      final user = await seedUser();
      await startFor(user);
      await pauseRunSession()(tappedAtAction(minutesAfterStart(5)));

      await expectLater(
        pauseRunSession()(tappedAtAction(minutesAfterStart(6))),
        throwsCustomError(kErrorCodes.conflict),
      );
    });

    test('rejects pause, resume and finish without an active run', () async {
      final action = tappedAtAction(minutesAfterStart(5));

      await expectLater(
        pauseRunSession()(action),
        throwsCustomError(kErrorCodes.notFound),
      );
      await expectLater(
        resumeRunSession()(action),
        throwsCustomError(kErrorCodes.notFound),
      );
      await expectLater(
        finishRunSession()(action),
        throwsCustomError(kErrorCodes.notFound),
      );
    });

    test('rejects a future time', () async {
      final user = await seedUser();
      final future = DateTime.now().toUtc().add(const Duration(hours: 1));

      await expectLater(
        startFor(user, startedAt: future),
        throwsValidationError(StartRunSessionDto.startedAtKey),
      );
    });

    test('rejects a missing or invalid time', () async {
      final user = await seedUser();
      await startFor(user);

      await expectLater(
        pauseRunSession()({RunSessionActionDto.tappedAtKey: 'no es una hora'}),
        throwsValidationError(RunSessionActionDto.tappedAtKey),
      );
      await expectLater(
        finishRunSession()({}),
        throwsValidationError(RunSessionActionDto.tappedAtKey),
      );
    });

    test('rejects an invalid user id', () async {
      await expectLater(
        startRunSession()({
          StartRunSessionDto.userIdKey: 'not-a-uuid',
          StartRunSessionDto.startedAtKey: runStartedAt,
        }),
        throwsValidationError(StartRunSessionDto.userIdKey),
      );
    });
  });

  group('Clock from sl', () {
    final DateTime fakeNow = DateTime.utc(2026, 12, 19, 7, 20);

    setUp(() async {
      await resetAppDependencies();
      await initAppDependencies(
        inMemoryDatabasePath,
        getCurrentTime: () => fakeNow,
        notificationService: FakeNotificationService(),
      );
    });

    test('accepts a time up to the clock and rejects a later one', () async {
      final user = await seedUser();
      await startFor(user);

      await expectLater(
        pauseRunSession()(tappedAtAction(minutesAfterStart(21))),
        throwsValidationError(RunSessionActionDto.tappedAtKey),
      );
      final paused = await pauseRunSession()(
        tappedAtAction(minutesAfterStart(20)),
      );
      expect(paused.state, isA<PausedState>());
    });
  });

  group('All or nothing', () {
    test('a failed finish keeps the active session intact', () async {
      final user = await seedUser();
      final active = await startFor(user);
      // Hace fallar el último paso de la transacción de finalizar.
      await sl<LocalDbClient>().rawQuery('''
        CREATE TRIGGER fail_finish BEFORE DELETE ON ActiveRunSession
        BEGIN SELECT RAISE(ABORT, 'forced failure'); END
      ''');

      await expectLater(
        finishRunSession()(tappedAtAction(minutesAfterStart(15))),
        throwsCustomError(kErrorCodes.internalServer),
      );

      final recovered = await getActiveRunSession()(const NoParams());
      expect(recovered?.id, active.id);
      expect(recovered?.state, isA<RunningState>());
      expect(recovered?.currentSegment.isOpen, isTrue);
      expect(await countRows(_runningSessionTable), 0);
    });
  });
}
