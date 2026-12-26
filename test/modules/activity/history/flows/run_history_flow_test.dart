import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/domain/use_cases/interfaces/structure_use_case.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/seeders.dart';
import '../../../../helpers/test_dependencies.dart';

const String _runningSessionTable = 'RunningSession';

void main() {
  useTestDependencies();

  final DateTime monday = DateTime.utc(2026, 12, 14, 7);
  DateTime daysAfterMonday(int days) => monday.add(Duration(days: days));

  late User user;

  ExecuteGetRunHistoryUseCase getRunHistory() =>
      sl<ExecuteGetRunHistoryUseCase>();
  ExecuteGetRunDetailUseCase getRunDetail() => sl<ExecuteGetRunDetailUseCase>();
  ExecuteGetLatestRunUseCase getLatestRun() => sl<ExecuteGetLatestRunUseCase>();

  Map<String, Object?> detailOf(AppUuid sessionId) => {
    GetRunDetailDto.sessionIdKey: sessionId.value,
  };

  /// Tres carreras guardadas fuera de orden: miércoles, lunes y viernes.
  Future<List<RunSession>> seedThreeRuns() async {
    return [
      await seedRunSession(
        owner: user,
        startedAt: daysAfterMonday(2),
        activeDuration: const Duration(minutes: 30),
      ),
      await seedRunSession(
        owner: user,
        startedAt: monday,
        activeDuration: const Duration(minutes: 20),
      ),
      await seedRunSession(
        owner: user,
        startedAt: daysAfterMonday(4),
        activeDuration: const Duration(minutes: 40),
      ),
    ];
  }

  setUp(() async {
    user = await seedUser();
  });

  group('GetRunHistory', () {
    test('lists the runs from the newest to the oldest', () async {
      final runs = await seedThreeRuns();
      final wednesday = runs[0];
      final mondayRun = runs[1];
      final friday = runs[2];

      final history = await getRunHistory()(const NoParams());

      expect(history.map((run) => run.id), [
        friday.id,
        wednesday.id,
        mondayRun.id,
      ]);
    });

    test('is empty without runs', () async {
      expect(await getRunHistory()(const NoParams()), isEmpty);
    });

    test('does not include the run in progress', () async {
      await seedRunSession(
        owner: user,
        startedAt: monday,
        activeDuration: const Duration(minutes: 20),
      );
      await sl<ExecuteStartRunSessionUseCase>(
        instanceName: startRunSessionActionName,
      )({
        StartRunSessionDto.userIdKey: user.id.value,
        StartRunSessionDto.startedAtKey: DateTime.now().toUtc(),
      });

      expect(await getRunHistory()(const NoParams()), hasLength(1));
    });
  });

  group('GetRunDetail', () {
    test('returns the run with its times and coins', () async {
      final seeded = await seedRunSession(
        owner: user,
        startedAt: monday,
        activeDuration: const Duration(minutes: 25),
        pausedDuration: const Duration(minutes: 5),
        earnedCoins: 30,
      );

      final run = await getRunDetail()(detailOf(seeded.id));

      expect(run.id, seeded.id);
      expect(run.startedAt, monday);
      expect(run.endedAt, monday.add(const Duration(minutes: 30)));
      expect(run.activeDuration, const Duration(minutes: 25));
      expect(run.pausedDuration, const Duration(minutes: 5));
      expect(run.earnedCoins, 30);
      expect(run.distanceMeters, 0);
    });

    test('returns the pet that ran along', () async {
      final pet = await seedPet(owner: user);
      final seeded = await seedRunSession(
        owner: user,
        startedAt: monday,
        activeDuration: const Duration(minutes: 20),
        pet: pet,
      );

      final run = await getRunDetail()(detailOf(seeded.id));

      expect(run.petId, pet.id);
    });

    test('has no pet when the run had none', () async {
      final seeded = await seedRunSession(
        owner: user,
        startedAt: monday,
        activeDuration: const Duration(minutes: 20),
      );

      final run = await getRunDetail()(detailOf(seeded.id));

      expect(run.petId, isNull);
    });

    test('rejects a run that does not exist', () async {
      await expectLater(
        getRunDetail()(detailOf(generateUuidV4())),
        throwsCustomError(kErrorCodes.notFound),
      );
    });

    test('rejects an invalid id', () async {
      await expectLater(
        getRunDetail()({GetRunDetailDto.sessionIdKey: 'not-a-uuid'}),
        throwsValidationError(GetRunDetailDto.sessionIdKey),
      );
    });
  });

  group('GetLatestRun', () {
    test('returns the newest run', () async {
      final runs = await seedThreeRuns();
      final friday = runs[2];

      final latest = await getLatestRun()(const NoParams());

      expect(latest?.id, friday.id);
    });

    test('is null without runs', () async {
      expect(await getLatestRun()(const NoParams()), isNull);
    });
  });

  group('Corrupted rows', () {
    test('fail with a controlled storage error', () async {
      final seeded = await seedRunSession(
        owner: user,
        startedAt: monday,
        activeDuration: const Duration(minutes: 20),
      );
      await sl<LocalDbClient>().update(
        _runningSessionTable,
        {'startTime': 'not-a-date'},
        conditions: (where: 'sessionId = ?', whereArgs: [seeded.id.value]),
      );

      await expectLater(
        getRunHistory()(const NoParams()),
        throwsCustomError(kErrorCodes.internalServer),
      );
    });
  });
}
