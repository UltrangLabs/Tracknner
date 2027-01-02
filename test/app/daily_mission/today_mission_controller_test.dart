import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/daily_mission/controllers/today_mission_controller.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/modules/gamification/gamification_module.dart';

import '../../helpers/seeders.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  Future<TodayMissionController> loadController() async {
    final TodayMissionController controller = sl<TodayMissionController>();
    addTearDown(controller.dispose);
    await controller.load();
    return controller;
  }

  group('TodayMissionController', () {
    test('loads the mission that fits the pet level', () async {
      final user = await seedUser();
      await seedPet(owner: user, level: 5);

      final TodayMissionController controller = await loadController();

      expect(controller.data?.userId, user.id);
      expect(controller.data?.difficulty, MissionDifficulty.medium);
      expect(controller.data?.isCompleted, isFalse);
    });

    test('without an account there is no mission', () async {
      final TodayMissionController controller = await loadController();

      expect(controller.data, isNull);
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
    });
  });
}
