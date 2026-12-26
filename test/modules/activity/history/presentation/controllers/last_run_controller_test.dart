import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/history/presentation/constants/history_constants.dart';

import '../../../../../helpers/fake_error_logger.dart';
import '../../../../../helpers/seeders.dart';
import '../../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  final DateTime startedAt = DateTime.utc(2026, 12, 26, 15);
  late DateTime now;
  late LastRunController controller;

  setUp(() {
    now = startedAt.add(const Duration(hours: 2, minutes: 25));
    controller = LastRunController(
      getLatestRun: sl<ExecuteGetLatestRunUseCase>(),
      getCurrentTime: () => now,
      errorLogger: FakeErrorLogger(),
    );
  });
  tearDown(() => controller.dispose());

  group('LastRunController', () {
    test('describes the newest run and how long ago it ended', () async {
      final user = await seedUser();
      await seedRunSession(
        owner: user,
        startedAt: startedAt,
        activeDuration: const Duration(minutes: 25),
      );

      await controller.load();

      expect(
        controller.summaryLine,
        lastRunLineFor(elapsed: '25:00', timeAgo: hoursAgoFor(2)),
      );
    });

    test('updates how long ago with the current time', () async {
      final user = await seedUser();
      await seedRunSession(
        owner: user,
        startedAt: startedAt,
        activeDuration: const Duration(minutes: 25),
      );
      await controller.load();

      now = now.add(const Duration(days: 1));

      expect(
        controller.summaryLine,
        lastRunLineFor(elapsed: '25:00', timeAgo: kTimeAgoStrings.yesterday),
      );
    });

    test('has no line without runs', () async {
      await controller.load();

      expect(controller.data, isNull);
      expect(controller.summaryLine, isNull);
    });
  });
}
