import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/gamification/gamification_module.dart';
import 'package:running/modules/gamification/rewards/presentation/utils/mission_outcome.dart';

import '../reward_fixtures.dart';

void main() {
  group('missionOutcomeFor', () {
    test('a run that accomplishes the mission shows its coins', () {
      final outcome = missionOutcomeFor(
        reward: rewardWith(missionCoins: 70),
        mission: missionWith(status: DailyMissionStatus.completed),
        activeDuration: const Duration(minutes: 15),
      );

      expect(
        outcome,
        isA<MissionAccomplishedNow>().having(
          (outcome) => outcome.rewardCoins,
          'rewardCoins',
          70,
        ),
      );
    });

    test('a mission completed by an earlier run is already completed', () {
      final outcome = missionOutcomeFor(
        reward: rewardWith(missionCoins: 0, missionAccomplished: false),
        mission: missionWith(status: DailyMissionStatus.completed),
        activeDuration: const Duration(minutes: 20),
      );

      expect(outcome, isA<MissionAlreadyCompleted>());
    });

    test('a pending mission tells the minutes that were missing', () {
      final outcome = missionOutcomeFor(
        reward: rewardWith(missionCoins: 0, missionAccomplished: false),
        mission: missionWith(),
        activeDuration: const Duration(minutes: 10),
      );

      expect(
        outcome,
        isA<MissionStillPending>().having(
          (outcome) => outcome.missingMinutes,
          'missingMinutes',
          5,
        ),
      );
    });

    test('rounds the missing seconds up to a whole minute', () {
      final outcome = missionOutcomeFor(
        reward: rewardWith(missionCoins: 0, missionAccomplished: false),
        mission: missionWith(),
        activeDuration: const Duration(minutes: 14, seconds: 30),
      );

      expect(
        outcome,
        isA<MissionStillPending>().having(
          (outcome) => outcome.missingMinutes,
          'missingMinutes',
          1,
        ),
      );
    });
  });
}
