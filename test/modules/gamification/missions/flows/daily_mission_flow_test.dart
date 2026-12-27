import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/di/app_di.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/gamification/gamification_module.dart';
import 'package:running/modules/profile/profile_module.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/fake_notification_service.dart';
import '../../../../helpers/seeders.dart';

const String _dailyMissionTable = 'DailyMission';

void main() {
  late DateTime fakeNow;

  setUp(() async {
    fakeNow = DateTime(2026, 12, 26, 9);
    await initAppDependencies(
      inMemoryDatabasePath,
      getCurrentTime: () => fakeNow,
      notificationService: FakeNotificationService(),
    );
  });

  tearDown(resetAppDependencies);

  ExecuteGetDailyMissionUseCase getDailyMission() =>
      sl<ExecuteGetDailyMissionUseCase>(
        instanceName: getDailyMissionActionName,
      );
  ExecuteCompleteDailyMissionUseCase completeDailyMission() =>
      sl<ExecuteCompleteDailyMissionUseCase>(
        instanceName: completeDailyMissionActionName,
      );

  Future<DailyMission> missionOf(User user, {int petLevel = 1}) {
    return getDailyMission()({
      GetDailyMissionDto.userIdKey: user.id.value,
      GetDailyMissionDto.petLevelKey: petLevel,
    });
  }

  Future<DailyMission> complete(User user) {
    return completeDailyMission()({
      CompleteDailyMissionDto.userIdKey: user.id.value,
    });
  }

  Future<List<Map<String, Object?>>> readMissionRows(User user) {
    return sl<LocalDbClient>().query(
      _dailyMissionTable,
      conditions: (where: 'userId = ?', whereArgs: [user.id.value]),
      orderBy: 'assignedDate ASC',
    );
  }

  group('GetDailyMission', () {
    test('the same day returns the same saved mission', () async {
      final User user = await seedUser();

      final DailyMission first = await missionOf(user);
      fakeNow = fakeNow.add(const Duration(hours: 8));
      final DailyMission second = await missionOf(user);

      expect(second.id, first.id);
      expect(first.assignedDate, '2026-12-26');
      expect(await readMissionRows(user), hasLength(1));
    });

    test('a new day creates another mission and keeps the old one', () async {
      final User user = await seedUser();

      final DailyMission today = await missionOf(user);
      fakeNow = DateTime(2026, 12, 27, 9);
      final DailyMission tomorrow = await missionOf(user);

      expect(tomorrow.id, isNot(today.id));
      expect(tomorrow.assignedDate, '2026-12-27');
      expect((await readMissionRows(user)).map((row) => row['assignedDate']), [
        '2026-12-26',
        '2026-12-27',
      ]);
    });

    test('23:59 and 00:01 local time are different days', () async {
      final User user = await seedUser();

      fakeNow = DateTime(2026, 12, 26, 23, 59);
      final DailyMission beforeMidnight = await missionOf(user);
      fakeNow = DateTime(2026, 12, 27, 0, 1);
      final DailyMission afterMidnight = await missionOf(user);

      expect(beforeMidnight.assignedDate, '2026-12-26');
      expect(afterMidnight.assignedDate, '2026-12-27');
    });

    final cases = [
      (level: 1, difficulty: 'easy', seconds: 900, coins: 70),
      (level: 5, difficulty: 'medium', seconds: 1500, coins: 100),
      (level: 15, difficulty: 'hard', seconds: 2400, coins: 140),
    ];

    for (final expected in cases) {
      test(
        'pet level ${expected.level} saves a ${expected.difficulty} mission',
        () async {
          final User user = await seedUser();

          final DailyMission mission = await missionOf(
            user,
            petLevel: expected.level,
          );

          expect(mission.difficulty.name, expected.difficulty);
          expect(mission.status, DailyMissionStatus.pending);

          final row = (await readMissionRows(user)).single;
          expect(row['difficulty'], expected.difficulty);
          expect(row['goalType'], 'activeTime');
          expect(row['targetDurationSeconds'], expected.seconds);
          expect(row['rewardCoins'], expected.coins);
          expect(row['isCompleted'], 0);
        },
      );
    }

    test('a pet that levels up keeps today\'s mission', () async {
      final User user = await seedUser();

      final DailyMission easy = await missionOf(user, petLevel: 4);
      final DailyMission sameDay = await missionOf(user, petLevel: 5);

      expect(sameDay.id, easy.id);
      expect(sameDay.difficulty, MissionDifficulty.easy);

      fakeNow = DateTime(2026, 12, 27, 9);
      final DailyMission nextDay = await missionOf(user, petLevel: 5);
      expect(nextDay.difficulty, MissionDifficulty.medium);
    });

    test('an unknown user gets 404 and no mission is saved', () async {
      await expectLater(
        getDailyMission()({
          GetDailyMissionDto.userIdKey: generateUuidV4().value,
          GetDailyMissionDto.petLevelKey: 1,
        }),
        throwsCustomError(kErrorCodes.notFound),
      );
      expect(await sl<LocalDbClient>().query(_dailyMissionTable), isEmpty);
    });

    test('rejects an invalid user id', () async {
      await expectLater(
        getDailyMission()({
          GetDailyMissionDto.userIdKey: 'not-a-uuid',
          GetDailyMissionDto.petLevelKey: 1,
        }),
        throwsValidationError(GetDailyMissionDto.userIdKey),
      );
    });

    test('rejects a pet level below 1', () async {
      final User user = await seedUser();

      await expectLater(
        missionOf(user, petLevel: 0),
        throwsValidationError(GetDailyMissionDto.petLevelKey),
      );
    });

    test('rejects a pet level that is not a number', () async {
      final User user = await seedUser();

      await expectLater(
        getDailyMission()({
          GetDailyMissionDto.userIdKey: user.id.value,
          GetDailyMissionDto.petLevelKey: '5',
        }),
        throwsValidationError(GetDailyMissionDto.petLevelKey),
      );
    });
  });

  group('CompleteDailyMission', () {
    test('marks today\'s mission as completed in the database', () async {
      final User user = await seedUser();
      final DailyMission pending = await missionOf(user);

      final DailyMission completed = await complete(user);

      expect(completed.id, pending.id);
      expect(completed.isCompleted, isTrue);
      expect((await readMissionRows(user)).single['isCompleted'], 1);
      expect((await missionOf(user)).isCompleted, isTrue);
    });

    test('a mission cannot be completed twice on the same day', () async {
      final User user = await seedUser();
      await missionOf(user);
      await complete(user);

      await expectLater(
        complete(user),
        throwsCustomError(kErrorCodes.conflict),
      );
    });

    test('yesterday\'s completed mission does not complete today', () async {
      final User user = await seedUser();
      await missionOf(user);
      await complete(user);

      fakeNow = DateTime(2026, 12, 27, 9);
      final DailyMission today = await missionOf(user);

      expect(today.isCompleted, isFalse);
    });

    test('gives 404 when there is no mission today', () async {
      final User user = await seedUser();

      await expectLater(
        complete(user),
        throwsCustomError(kErrorCodes.notFound),
      );
    });

    test('rejects an invalid user id', () async {
      await expectLater(
        completeDailyMission()({
          CompleteDailyMissionDto.userIdKey: 'not-a-uuid',
        }),
        throwsValidationError(CompleteDailyMissionDto.userIdKey),
      );
    });
  });
}
