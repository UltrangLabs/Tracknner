import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/custom_error.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/core/infrastructure/database/interfaces/local_db_client.dart';
import 'package:running/modules/gamification/rewards/domain/entities/run_reward.dart';
import 'package:running/modules/gamification/rewards/domain/entities/run_reward_breakdown.dart';
import 'package:running/modules/gamification/rewards/infrastructure/datasources/mutation_run_reward_local_datasource.dart';
import 'package:running/modules/gamification/rewards/infrastructure/datasources/query_run_reward_local_datasource.dart';
import 'package:running/modules/gamification/rewards/infrastructure/mappers/run_reward_mapper.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../../../helpers/seeders.dart';
import '../../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  late User user;
  late QueryRunRewardLocalDatasource queryDatasource;
  late MutationRunRewardLocalDatasource mutationDatasource;

  setUp(() async {
    user = await seedUser();
    final mapper = RunRewardMapperImpl();
    queryDatasource = QueryRunRewardLocalDatasource(
      dbClient: sl<LocalDbClient>(),
      runRewardMapper: mapper,
    );
    mutationDatasource = MutationRunRewardLocalDatasource(
      dbClient: sl<LocalDbClient>(),
      runRewardMapper: mapper,
    );
  });

  RunReward rewardOf({
    required String sessionId,
    String rewardDate = '2026-12-26',
    int activeSeconds = 900,
    int grantedCoins = 100,
  }) {
    return RunReward(
      id: AppUuid('reward-$sessionId'),
      sessionId: AppUuid(sessionId),
      userId: user.id,
      rewardDate: rewardDate,
      rewardedAt: DateTime.utc(2026, 12, 26, 12),
      breakdown: RunRewardBreakdown(
        rewardedActiveSeconds: activeSeconds,
        timeCoins: grantedCoins,
        missionCoins: 0,
        bonusCoins: 0,
        grantedCoins: grantedCoins,
        missionAccomplished: false,
      ),
    );
  }

  group('Run reward local datasources', () {
    test('finds the saved reward of a run', () async {
      await mutationDatasource.saveReward(rewardOf(sessionId: 'session-1'));

      final RunReward? found = await queryDatasource.queryRewardBySession(
        AppUuid('session-1'),
      );

      expect(found?.breakdown.grantedCoins, 100);
      expect(
        await queryDatasource.queryRewardBySession(AppUuid('session-2')),
        isNull,
      );
    });

    test('adds up only the rewards of that user and day', () async {
      await mutationDatasource.saveReward(
        rewardOf(sessionId: 'session-1', activeSeconds: 900, grantedCoins: 100),
      );
      await mutationDatasource.saveReward(
        rewardOf(sessionId: 'session-2', activeSeconds: 600, grantedCoins: 20),
      );
      await mutationDatasource.saveReward(
        rewardOf(sessionId: 'session-3', rewardDate: '2026-12-25'),
      );

      final totals = await queryDatasource.queryTotalsForDate(
        userId: user.id,
        rewardDate: '2026-12-26',
      );

      expect(totals.rewardedActiveSeconds, 1500);
      expect(totals.grantedCoins, 120);
    });

    test('a day without rewards has zero totals', () async {
      final totals = await queryDatasource.queryTotalsForDate(
        userId: user.id,
        rewardDate: '2026-12-26',
      );

      expect(totals.grantedCoins, 0);
    });

    test(
      'a second reward for the same run fails instead of replacing it',
      () async {
        await mutationDatasource.saveReward(rewardOf(sessionId: 'session-1'));

        await expectLater(
          mutationDatasource.saveReward(
            rewardOf(sessionId: 'session-1', grantedCoins: 5),
          ),
          throwsA(isA<CustomError>()),
        );
        expect(
          (await queryDatasource.queryRewardBySession(AppUuid('session-1')))
              ?.breakdown
              .grantedCoins,
          100,
        );
      },
    );
  });
}
