import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/use_cases/interfaces/structure_use_case.dart';
import 'package:running/modules/gamification/gamification_module.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  ExecuteGetDailyMissionUseCase getDailyMission() =>
      sl<ExecuteGetDailyMissionUseCase>();
  ExecuteValidateMissionUseCase validateMission() =>
      sl<ExecuteValidateMissionUseCase>();

  group('GetDailyMission → ValidateMission', () {
    test(
      'marks the mission as successful when the target is reached',
      () async {
        final mission = await getDailyMission()(const NoParams());

        final result = await validateMission()(mission.targetDurationSeconds);

        expect(result.status, MissionStatus.success);
        expect(result.isRewardEligible, isTrue);
        expect(result.targetDurationSeconds, mission.targetDurationSeconds);
      },
    );

    test('marks the mission as failed below the target', () async {
      final mission = await getDailyMission()(const NoParams());

      final result = await validateMission()(mission.targetDurationSeconds - 1);

      expect(result.status, MissionStatus.failed);
      expect(result.isRewardEligible, isFalse);
    });

    test('rejects a negative duration', () async {
      await expectLater(
        validateMission()(-1),
        throwsValidationError('completedDurationSeconds'),
      );
    });
  });
}
