import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/run_closing/run_closing_coordinator.dart';
import 'package:running/app/run_closing/run_closing_result.dart';
import 'package:running/app/run_companion/services/user_pet_loader.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/database/run_in_transaction.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/errors/error_logger.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/gamification/gamification_module.dart';
import 'package:running/modules/pet/pet_module.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../helpers/custom_error_matchers.dart';
import '../../helpers/database_reader.dart';
import '../../helpers/fake_error_logger.dart';
import '../../helpers/seeders.dart';
import '../../helpers/test_dependencies.dart';

const String _runRewardTable = 'RunReward';

void main() {
  useTestDependencies();

  final DateTime startedAt = DateTime.utc(2026, 12, 19, 7);
  late FakeErrorLogger errorLogger;

  setUp(() => errorLogger = FakeErrorLogger());

  RunClosingCoordinator createCoordinator({
    ExecuteRecordEarnedCoinsUseCase? recordEarnedCoinsAction,
  }) {
    return RunClosingCoordinator(
      userPetLoader: UserPetLoader(
        getUserAction: sl<ExecuteGetUserAlreadyHaveAnAccountUseCase>(),
        ensureUserPetAction: sl<ExecuteEnsureUserPetUseCase>(),
      ),
      getRunDetailAction: sl<ExecuteGetRunDetailUseCase>(),
      recordRunPetAction: sl<ExecuteRecordRunPetUseCase>(
        instanceName: recordRunPetActionName,
      ),
      closeRunRewardsAction: sl<ExecuteCloseRunRewardsUseCase>(),
      recordEarnedCoinsAction:
          recordEarnedCoinsAction ??
          sl<ExecuteRecordEarnedCoinsUseCase>(
            instanceName: recordEarnedCoinsActionName,
          ),
      getDailyMissionAction: sl<ExecuteGetDailyMissionUseCase>(
        instanceName: getDailyMissionActionName,
      ),
      runInTransaction: sl<RunInTransaction>(),
      errorLogger: errorLogger,
    );
  }

  Future<RunSession> seedFifteenMinuteRun(User owner, {Pet? pet}) {
    return seedRunSession(
      owner: owner,
      startedAt: startedAt,
      activeDuration: const Duration(minutes: 15),
      pet: pet,
    );
  }

  Future<RunRecord> readRun(RunSession run) {
    return sl<ExecuteGetRunDetailUseCase>()({
      GetRunDetailDto.sessionIdKey: run.id.value,
    });
  }

  Future<int?> readCoins(User user) async {
    return (await readUserById(user.id))?.virtualCoins;
  }

  group('RunClosingCoordinator.closeRun', () {
    test('a 15 minute run pays 100 coins and completes the mission', () async {
      final User user = await seedUser(virtualCoins: 30);
      final Pet pet = await seedPet(owner: user);
      final RunSession run = await seedFifteenMinuteRun(user);

      final RunClosingResult result = await createCoordinator().closeRun(
        run.id,
      );

      expect(result.reward.breakdown.grantedCoins, 100);
      expect(result.mission.isCompleted, isTrue);
      expect(result.activeDuration, const Duration(minutes: 15));
      expect(result.pet.id, pet.id);
      expect(await readCoins(user), 130);

      final RunRecord saved = await readRun(run);
      expect(saved.earnedCoins, 100);
      expect(saved.petId, pet.id);
    });

    test('closing the same run again does not pay twice', () async {
      final User user = await seedUser(virtualCoins: 0);
      await seedPet(owner: user);
      final RunSession run = await seedFifteenMinuteRun(user);

      final RunClosingResult first = await createCoordinator().closeRun(run.id);
      final RunClosingResult second = await createCoordinator().closeRun(
        run.id,
      );

      expect(second.reward.id, first.reward.id);
      expect(await readCoins(user), 100);
      expect((await readRun(run)).earnedCoins, 100);
    });

    test('keeps the pet of a run that already had one', () async {
      final User user = await seedUser();
      await seedPet(owner: user);
      final User otherUser = await seedUser(name: 'Otro');
      final Pet runPet = await seedPet(owner: otherUser);
      final RunSession run = await seedFifteenMinuteRun(user, pet: runPet);

      await createCoordinator().closeRun(run.id);

      expect((await readRun(run)).petId, runPet.id);
    });

    test('if a step fails, nothing of the close is kept', () async {
      final User user = await seedUser(virtualCoins: 0);
      await seedPet(owner: user);
      final RunSession run = await seedFifteenMinuteRun(user);
      final CustomError failure = CustomError.internalServer(path: 'test');

      await expectLater(
        createCoordinator(recordEarnedCoinsAction: (_) async => throw failure)
            .closeRun(run.id),
        throwsA(failure),
      );

      expect(await readCoins(user), 0);
      expect(await sl<LocalDbClient>().query(_runRewardTable), isEmpty);
      final RunRecord saved = await readRun(run);
      expect(saved.petId, isNull);
      expect(saved.earnedCoins, 0);
    });

    test('without an account gives 404', () async {
      final User user = await seedUser();
      final RunSession run = await seedFifteenMinuteRun(user);
      await sl<LocalDbClient>().delete(
        'User',
        conditions: (where: 'userId = ?', whereArgs: [user.id.value]),
      );

      await expectLater(
        createCoordinator().closeRun(run.id),
        throwsCustomError(kErrorCodes.notFound),
      );
    });
  });

  group('RunClosingCoordinator.completeRun', () {
    test('closes the run in the background', () async {
      final User user = await seedUser(virtualCoins: 0);
      await seedPet(owner: user);
      final RunSession run = await seedFifteenMinuteRun(user);

      await createCoordinator().completeRun(run);

      expect(await readCoins(user), 100);
      expect(errorLogger.records, isEmpty);
    });

    test('logs a failure instead of throwing', () async {
      final User user = await seedUser();
      await seedPet(owner: user);
      final RunSession run = await seedFifteenMinuteRun(user);
      final CustomError failure = CustomError.internalServer(path: 'test');

      await createCoordinator(
        recordEarnedCoinsAction: (_) async => throw failure,
      ).completeRun(run);

      expect(errorLogger.records.single.error, failure);
      expect(errorLogger.records.single.source, ErrorSource.runClosing);
    });
  });
}
