import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/home/controllers/home_controller.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/modules/gamification/gamification_module.dart';

import '../../helpers/seeders.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  Future<DailyMission> loadHomeMission() async {
    final HomeController controller = sl<HomeController>();
    await controller.load();

    final mission = controller.data?.mission;
    controller.dispose();

    expect(mission, isNotNull);
    return mission!;
  }

  group('HomeController', () {
    test('a beginner pet gets the 15 minute mission', () async {
      final user = await seedUser();
      await seedPet(owner: user);

      final DailyMission mission = await loadHomeMission();

      expect(mission.userId, user.id);
      expect(mission.difficulty, MissionDifficulty.easy);
      expect(
        mission.goal,
        isA<ActiveTimeGoal>().having(
          (goal) => goal.targetDuration,
          'targetDuration',
          const Duration(minutes: 15),
        ),
      );
    });

    test('a level 5 pet gets the 25 minute mission', () async {
      final user = await seedUser();
      await seedPet(owner: user, level: 5);

      final DailyMission mission = await loadHomeMission();

      expect(mission.difficulty, MissionDifficulty.medium);
      expect(
        mission.goal,
        isA<ActiveTimeGoal>().having(
          (goal) => goal.targetDuration,
          'targetDuration',
          const Duration(minutes: 25),
        ),
      );
    });
  });
}
