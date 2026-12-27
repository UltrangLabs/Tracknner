import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/di/app_di.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/database/run_in_transaction.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/domain/types/unknown_type.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/core/infrastructure/adapters/validator_adapter.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/gamification/gamification_module.dart';
import 'package:running/modules/gamification/rewards/application/validators/schemas/close_run_rewards_schema.dart';
import 'package:running/modules/gamification/rewards/domain/services/run_reward_calculator.dart';
import 'package:running/modules/gamification/rewards/infrastructure/datasources/mutation_run_reward_local_datasource.dart';
import 'package:running/modules/gamification/rewards/infrastructure/datasources/query_run_reward_local_datasource.dart';
import 'package:running/modules/gamification/rewards/infrastructure/mappers/run_reward_mapper.dart';
import 'package:running/modules/gamification/rewards/infrastructure/repositories/mutation_run_reward_repository.dart';
import 'package:running/modules/gamification/rewards/infrastructure/repositories/query_run_reward_repository.dart';
import 'package:running/modules/profile/profile_module.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/database_reader.dart';
import '../../../../helpers/fake_notification_service.dart';
import '../../../../helpers/seeders.dart';

const String _runRewardTable = 'RunReward';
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

  ExecuteCloseRunRewardsUseCase closeRunRewards() =>
      sl<ExecuteCloseRunRewardsUseCase>();

  Unknown runOf(
    User user, {
    required Duration activeDuration,
    int petLevel = 1,
    AppUuid? sessionId,
  }) {
    return {
      CloseRunRewardsDto.userIdKey: user.id.value,
      CloseRunRewardsDto.sessionIdKey: (sessionId ?? generateUuidV4()).value,
      CloseRunRewardsDto.activeDurationSecondsKey: activeDuration.inSeconds,
      CloseRunRewardsDto.petLevelKey: petLevel,
    };
  }

  Future<RunReward> close(
    User user, {
    required Duration activeDuration,
    int petLevel = 1,
    AppUuid? sessionId,
  }) {
    return closeRunRewards()(
      runOf(
        user,
        activeDuration: activeDuration,
        petLevel: petLevel,
        sessionId: sessionId,
      ),
    );
  }

  Future<int?> readCoins(User user) async {
    return (await readUserById(user.id))?.virtualCoins;
  }

  Future<int?> readMissionCompletedFlag(User user) async {
    final rows = await sl<LocalDbClient>().query(
      _dailyMissionTable,
      conditions: (where: 'userId = ?', whereArgs: [user.id.value]),
      limit: 1,
    );

    return rows.isEmpty ? null : rows.single['isCompleted'] as int;
  }

  Future<List<Unknown>> readRewardRows(User user) {
    return sl<LocalDbClient>().query(
      _runRewardTable,
      conditions: (where: 'userId = ?', whereArgs: [user.id.value]),
    );
  }

  group('CloseRunRewards', () {
    test('level 1 and 15 minutes complete the easy mission: +100', () async {
      final User user = await seedUser(virtualCoins: 30);

      final RunReward reward = await close(
        user,
        activeDuration: const Duration(minutes: 15),
      );

      expect(reward.breakdown.timeCoins, 30);
      expect(reward.breakdown.missionCoins, 70);
      expect(reward.breakdown.grantedCoins, 100);
      expect(reward.breakdown.missionAccomplished, isTrue);
      expect(reward.rewardDate, '2026-12-26');
      expect(await readCoins(user), 130);
      expect(await readMissionCompletedFlag(user), 1);
      expect(await readRewardRows(user), hasLength(1));
    });

    test('level 5 and 25 minutes complete the medium mission: +150', () async {
      final User user = await seedUser(virtualCoins: 0);

      final RunReward reward = await close(
        user,
        activeDuration: const Duration(minutes: 25),
        petLevel: 5,
      );

      expect(reward.breakdown.timeCoins, 50);
      expect(reward.breakdown.missionCoins, 100);
      expect(await readCoins(user), 150);
    });

    test(
      'a shorter run pays only time and keeps the mission pending',
      () async {
        final User user = await seedUser(virtualCoins: 0);

        final RunReward reward = await close(
          user,
          activeDuration: const Duration(minutes: 10),
        );

        expect(reward.breakdown.grantedCoins, 20);
        expect(reward.breakdown.missionAccomplished, isFalse);
        expect(await readCoins(user), 20);
        expect(await readMissionCompletedFlag(user), 0);
      },
    );

    test('a second run that day does not pay the mission again', () async {
      final User user = await seedUser(virtualCoins: 0);
      await close(user, activeDuration: const Duration(minutes: 15));

      final RunReward second = await close(
        user,
        activeDuration: const Duration(minutes: 20),
      );

      expect(second.breakdown.missionCoins, 0);
      expect(second.breakdown.grantedCoins, 40);
      expect(await readCoins(user), 140);
    });

    test('time stops paying after 60 minutes in the same day', () async {
      final User user = await seedUser(virtualCoins: 0);
      await close(user, activeDuration: const Duration(minutes: 50));

      final RunReward second = await close(
        user,
        activeDuration: const Duration(minutes: 30),
      );

      expect(second.breakdown.rewardedActiveSeconds, 10 * 60);
      expect(second.breakdown.timeCoins, 20);
      expect(await readCoins(user), 100 + 70 + 20);
    });

    test('a new day pays time and a new mission again', () async {
      final User user = await seedUser(virtualCoins: 0);
      await close(user, activeDuration: const Duration(minutes: 60));

      fakeNow = DateTime(2026, 12, 27, 9);
      final RunReward nextDay = await close(
        user,
        activeDuration: const Duration(minutes: 15),
      );

      expect(nextDay.rewardDate, '2026-12-27');
      expect(nextDay.breakdown.grantedCoins, 100);
      expect(await readCoins(user), 120 + 70 + 100);
    });

    test('grants only what is left of the 350 daily cap', () async {
      final User user = await seedUser(virtualCoins: 0);
      await MutationRunRewardLocalDatasource(
        dbClient: sl<LocalDbClient>(),
        runRewardMapper: RunRewardMapperImpl(),
      ).saveReward(
        RunReward(
          id: generateUuidV4(),
          sessionId: generateUuidV4(),
          userId: user.id,
          rewardDate: '2026-12-26',
          rewardedAt: fakeNow.toUtc(),
          breakdown: const RunRewardBreakdown(
            rewardedActiveSeconds: 0,
            timeCoins: 0,
            missionCoins: 0,
            bonusCoins: 300,
            grantedCoins: 300,
            missionAccomplished: false,
          ),
        ),
      );

      final RunReward reward = await close(
        user,
        activeDuration: const Duration(minutes: 15),
      );

      expect(reward.breakdown.grantedCoins, 50);
      expect(reward.breakdown.reachedDailyCap, isTrue);
      expect(await readCoins(user), 50);
    });

    test('closing the same run again does not pay twice', () async {
      final User user = await seedUser(virtualCoins: 0);
      final AppUuid sessionId = generateUuidV4();

      final RunReward first = await close(
        user,
        activeDuration: const Duration(minutes: 15),
        sessionId: sessionId,
      );
      final RunReward retried = await close(
        user,
        activeDuration: const Duration(minutes: 15),
        sessionId: sessionId,
      );

      expect(retried.id, first.id);
      expect(retried.breakdown.grantedCoins, 100);
      expect(await readCoins(user), 100);
      expect(await readRewardRows(user), hasLength(1));
    });

    test('if crediting the coins fails, nothing is kept', () async {
      final User user = await seedUser(virtualCoins: 0);
      final dbClient = sl<LocalDbClient>();
      final mapper = RunRewardMapperImpl();
      final failingClose = CloseRunRewardsUseCase(
        queryRepository: QueryRunRewardRepositoryImpl(
          queryDatasource: QueryRunRewardLocalDatasource(
            dbClient: dbClient,
            runRewardMapper: mapper,
          ),
        ),
        mutationRepository: MutationRunRewardRepositoryImpl(
          mutationDatasource: MutationRunRewardLocalDatasource(
            dbClient: dbClient,
            runRewardMapper: mapper,
          ),
        ),
        calculator: const RunRewardCalculator(bonusStrategies: []),
        getDailyMission: sl<ExecuteGetDailyMissionUseCase>(
          instanceName: getDailyMissionActionName,
        ),
        completeDailyMission: sl<ExecuteCompleteDailyMissionUseCase>(
          instanceName: completeDailyMissionActionName,
        ),
        addCoins: (_) async => throw StateError('the wallet failed'),
        runInTransaction: sl<RunInTransaction>(),
        validator: ValidatorAdapter<CloseRunRewardsDto>(
          CloseRunRewardsValidateSchema(),
        ),
        getCurrentTime: () => fakeNow,
      );

      await expectLater(
        failingClose.execute(
          runOf(user, activeDuration: const Duration(minutes: 15)),
        ),
        throwsStateError,
      );

      expect(await readCoins(user), 0);
      expect(await readRewardRows(user), isEmpty);
      expect(await readMissionCompletedFlag(user), isNull);
    });

    test('an unknown user gets 404 and nothing is saved', () async {
      final User stranger = User(
        id: generateUuidV4(),
        name: 'Nadie',
        virtualCoins: 0,
        currentStreak: 0,
        highestStreak: 0,
        isPremium: false,
      );

      await expectLater(
        close(stranger, activeDuration: const Duration(minutes: 15)),
        throwsCustomError(kErrorCodes.notFound),
      );
      expect(await sl<LocalDbClient>().query(_runRewardTable), isEmpty);
    });
  });

  group('CloseRunRewards validation', () {
    late User user;

    setUp(() async => user = await seedUser());

    Future<void> expectInvalid(String field, Object? value) {
      return expectLater(
        closeRunRewards()({
          ...runOf(user, activeDuration: const Duration(minutes: 15)),
          field: value,
        }),
        throwsValidationError(field),
      );
    }

    test('rejects an invalid user id', () {
      return expectInvalid(CloseRunRewardsDto.userIdKey, 'not-a-uuid');
    });

    test('rejects an invalid session id', () {
      return expectInvalid(CloseRunRewardsDto.sessionIdKey, 'not-a-uuid');
    });

    test('rejects a negative active duration', () {
      return expectInvalid(CloseRunRewardsDto.activeDurationSecondsKey, -1);
    });

    test('rejects an active duration that is not a number', () {
      return expectInvalid(CloseRunRewardsDto.activeDurationSecondsKey, '900');
    });

    test('rejects a pet level below 1', () {
      return expectInvalid(CloseRunRewardsDto.petLevelKey, 0);
    });
  });
}
