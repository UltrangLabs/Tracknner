import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/gamification/missions/domain/entities/mission_attempt.dart';
import 'package:running/modules/gamification/missions/domain/entities/mission_goal.dart';

void main() {
  const ActiveTimeGoal fifteenMinutes = ActiveTimeGoal(
    targetDuration: Duration(minutes: 15),
  );

  MissionAttempt attemptOf(Duration activeDuration) {
    return MissionAttempt(activeDuration: activeDuration);
  }

  group('ActiveTimeGoal', () {
    test('is accomplished when the active time reaches the target', () {
      expect(
        fifteenMinutes.isAccomplishedBy(attemptOf(const Duration(minutes: 15))),
        isTrue,
      );
    });

    test('is not accomplished one second below the target', () {
      expect(
        fifteenMinutes.isAccomplishedBy(
          attemptOf(const Duration(minutes: 14, seconds: 59)),
        ),
        isFalse,
      );
    });
  });
}
