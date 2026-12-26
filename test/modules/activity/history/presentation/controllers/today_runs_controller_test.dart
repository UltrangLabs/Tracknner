import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';

import '../../../../../helpers/fake_error_logger.dart';

void main() {
  // Mediodía local: hoy queda lejos de la medianoche en cualquier zona.
  final DateTime noonToday = DateTime(2026, 12, 26, 12);

  RunRecord runAt(DateTime localStart, {required int minutes}) => RunRecord(
    id: AppUuid('run-${localStart.toIso8601String()}'),
    startedAt: localStart.toUtc(),
    endedAt: localStart.add(Duration(minutes: minutes)).toUtc(),
    activeDuration: Duration(minutes: minutes),
    earnedCoins: 0,
    distanceMeters: 0,
  );

  TodayRunsController controllerWith(List<RunRecord> history) =>
      TodayRunsController(
        getRunHistory: (_) async => history,
        getCurrentTime: () => noonToday.toUtc(),
        errorLogger: FakeErrorLogger(),
      );

  group('TodayRunsController', () {
    test('keeps only the runs that started today, from the newest', () async {
      final RunRecord morning = runAt(DateTime(2026, 12, 26, 7), minutes: 25);
      final RunRecord earlyMorning = runAt(
        DateTime(2026, 12, 26, 0, 5),
        minutes: 10,
      );
      final RunRecord yesterday = runAt(
        DateTime(2026, 12, 25, 23, 50),
        minutes: 30,
      );
      final controller = controllerWith([morning, earlyMorning, yesterday]);

      await controller.load();

      expect(controller.data, [morning, earlyMorning]);
      expect(controller.totalActiveDuration, const Duration(minutes: 35));
      controller.dispose();
    });

    test('has no runs and no time when nobody ran today', () async {
      final controller = controllerWith([
        runAt(DateTime(2026, 12, 24, 8), minutes: 20),
      ]);

      await controller.load();

      expect(controller.data, isEmpty);
      expect(controller.totalActiveDuration, Duration.zero);
      controller.dispose();
    });
  });
}
