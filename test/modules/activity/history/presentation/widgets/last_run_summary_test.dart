import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/history/presentation/constants/history_constants.dart';

import '../../../../../helpers/fake_error_logger.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 12, 26, 18);
  late RunRecord? latestRun;

  RunRecord runEndedAgo(Duration ago, Duration activeDuration) {
    final DateTime endedAt = now.subtract(ago);
    return RunRecord(
      id: AppUuid('run-id'),
      startedAt: endedAt.subtract(activeDuration),
      endedAt: endedAt,
      activeDuration: activeDuration,
      earnedCoins: 0,
      distanceMeters: 0,
    );
  }

  LastRunController createController() => LastRunController(
    getLatestRun: (_) async => latestRun,
    getCurrentTime: () => now,
    errorLogger: FakeErrorLogger(),
  );

  Future<void> pumpSummary(WidgetTester tester, {Listenable? signal}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LastRunSummary(
            refreshSignal: signal,
            controllerFactory: createController,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  setUp(() => latestRun = null);

  group('LastRunSummary', () {
    testWidgets('shows the newest run and how long ago it was', (tester) async {
      latestRun = runEndedAgo(
        const Duration(hours: 2),
        const Duration(minutes: 25),
      );

      await pumpSummary(tester);

      expect(
        find.text(lastRunLineFor(elapsed: '25:00', timeAgo: hoursAgoFor(2))),
        findsOneWidget,
      );
    });

    testWidgets('shows nothing without runs', (tester) async {
      await pumpSummary(tester);

      expect(find.byKey(HistoryKeys.lastRunSummary), findsNothing);
    });

    testWidgets('loads again when a run finishes', (tester) async {
      final signal = ValueNotifier<int>(0);
      await pumpSummary(tester, signal: signal);
      expect(find.byKey(HistoryKeys.lastRunSummary), findsNothing);

      latestRun = runEndedAgo(
        const Duration(minutes: 1),
        const Duration(minutes: 10),
      );
      signal.value++;
      await tester.pump();

      expect(
        find.text(lastRunLineFor(elapsed: '10:00', timeAgo: minutesAgoFor(1))),
        findsOneWidget,
      );
      signal.dispose();
    });
  });
}
