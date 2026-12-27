import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/daily_summary/constants/daily_summary_constants.dart';
import 'package:running/app/daily_summary/screens/today_summary_screen.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';

import '../../helpers/fake_error_logger.dart';

void main() {
  final DateTime noonToday = DateTime(2026, 12, 26, 12);
  late List<RunRecord> history;

  RunRecord runAt(DateTime start, {required int coins}) {
    return RunRecord(
      id: AppUuid('run-${start.day}-${start.hour}'),
      startedAt: start.toUtc(),
      endedAt: start.add(const Duration(minutes: 15)).toUtc(),
      activeDuration: const Duration(minutes: 15),
      earnedCoins: coins,
      distanceMeters: 0,
    );
  }

  setUp(() => history = []);

  Future<List<AppUuid>> pumpScreen(
    WidgetTester tester, {
    Listenable? signal,
  }) async {
    final List<AppUuid> openedRuns = [];

    await tester.pumpWidget(
      MaterialApp(
        home: TodaySummaryScreen(
          onOpenRun: openedRuns.add,
          refreshSignal: signal,
          missionCard: const Text('mission'),
          controllerFactory: () => TodayRunsController(
            getRunHistory: (_) async => history,
            getCurrentTime: () => noonToday.toUtc(),
            errorLogger: FakeErrorLogger(),
          ),
        ),
      ),
    );
    await tester.pump();
    return openedRuns;
  }

  String coinsText(WidgetTester tester) {
    return tester.widget<Text>(find.byKey(DailySummaryKeys.todayCoins)).data ??
        '';
  }

  group('TodaySummaryScreen', () {
    testWidgets('sums the coins of today and lists only today runs', (
      tester,
    ) async {
      history = [
        runAt(DateTime(2026, 12, 26, 9), coins: 100),
        runAt(DateTime(2026, 12, 26, 7), coins: 70),
        runAt(DateTime(2026, 12, 25, 8), coins: 90),
      ];

      await pumpScreen(tester);

      expect(find.text('Tu día'), findsOneWidget);
      expect(coinsText(tester), '170 / 350');
      expect(find.text('mission'), findsOneWidget);
      expect(find.byType(RunHistoryCard), findsNWidgets(2));
    });

    testWidgets('tapping a run opens its summary', (tester) async {
      final RunRecord run = runAt(DateTime(2026, 12, 26, 9), coins: 100);
      history = [run];

      final List<AppUuid> openedRuns = await pumpScreen(tester);
      await tester.tap(find.byType(RunHistoryCard));

      expect(openedRuns, [run.id]);
    });

    testWidgets('loads again when a run is closed', (tester) async {
      final signal = ValueNotifier<int>(0);
      history = [runAt(DateTime(2026, 12, 26, 7), coins: 70)];
      await pumpScreen(tester, signal: signal);
      expect(coinsText(tester), '70 / 350');

      history = [runAt(DateTime(2026, 12, 26, 9), coins: 100), ...history];
      signal.value++;
      await tester.pump();
      await tester.pump();

      expect(coinsText(tester), '170 / 350');
      expect(find.byType(RunHistoryCard), findsNWidgets(2));
    });
  });
}
