import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/use_cases/interfaces/structure_use_case.dart';
import 'package:running/dev_tools/seeders/scenarios/activity/history/run_history_scenarios.dart';
import 'package:running/modules/activity/activity_module.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  Future<List<RunRecord>> seedAndReadHistory(String scenarioId) async {
    final scenario = runHistoryScenarios.singleWhere(
      (scenario) => scenario.id == scenarioId,
    );
    await scenario.seed();

    return sl<ExecuteGetRunHistoryUseCase>()(const NoParams());
  }

  group('Run history scenarios', () {
    test(
      'several-runs loads five runs from the newest, three with the pet',
      () async {
        final history = await seedAndReadHistory('run-history.several-runs');

        expect(history, hasLength(5));
        expect(history.where((run) => run.petId != null), hasLength(3));
        final List<DateTime> starts = history
            .map((run) => run.startedAt)
            .toList();
        final List<DateTime> newestFirst = [...starts]
          ..sort((a, b) => b.compareTo(a));
        expect(starts, newestFirst);
      },
    );

    test('latest-today loads a 25 minute run from 2 hours ago', () async {
      final history = await seedAndReadHistory('run-history.latest-today');
      final run = history.single;

      expect(run.activeDuration, const Duration(minutes: 25));
      expect(run.petId, isNotNull);
      expect(
        DateTime.now().toUtc().difference(run.endedAt).inMinutes,
        inInclusiveRange(119, 121),
      );
    });
  });
}
