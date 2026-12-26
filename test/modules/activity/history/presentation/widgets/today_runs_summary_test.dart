import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/history/presentation/constants/history_constants.dart';

import '../../../../../helpers/fake_error_logger.dart';

void main() {
  final DateTime noonToday = DateTime(2026, 12, 26, 12);
  late List<RunRecord> history;

  RunRecord todayRunAt(int hour, {required int minutes}) {
    final DateTime start = DateTime(2026, 12, 26, hour);
    return RunRecord(
      id: AppUuid('run-$hour'),
      startedAt: start.toUtc(),
      endedAt: start.add(Duration(minutes: minutes)).toUtc(),
      activeDuration: Duration(minutes: minutes),
      earnedCoins: 0,
      distanceMeters: 0,
    );
  }

  Future<void> pumpSummary(WidgetTester tester, {Listenable? signal}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodayRunsSummary(
            refreshSignal: signal,
            controllerFactory: () => TodayRunsController(
              getRunHistory: (_) async => history,
              getCurrentTime: () => noonToday.toUtc(),
              errorLogger: FakeErrorLogger(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  setUp(() => history = []);

  group('TodayRunsSummary', () {
    testWidgets('lists today runs with the total time', (tester) async {
      history = [todayRunAt(9, minutes: 10), todayRunAt(7, minutes: 25)];

      await pumpSummary(tester);

      expect(find.text(kTodayRunsStrings.title), findsOneWidget);
      expect(find.text(todayTotalFor('35:00')), findsOneWidget);
      expect(find.text('10:00'), findsOneWidget);
      expect(find.text('25:00'), findsOneWidget);
    });

    testWidgets('shows a few runs and sums up the rest', (tester) async {
      history = [
        for (var hour = 11; hour >= 7; hour--) todayRunAt(hour, minutes: 5),
      ];

      await pumpSummary(tester);

      expect(find.text('05:00'), findsNWidgets(kTodayRunsVisibleLimit));
      expect(find.text(moreTodayRunsFor(2)), findsOneWidget);
    });

    testWidgets('shows nothing when nobody ran today', (tester) async {
      await pumpSummary(tester);

      expect(find.byKey(HistoryKeys.todayRunsSummary), findsNothing);
    });

    testWidgets('loads again when a run finishes', (tester) async {
      final signal = ValueNotifier<int>(0);
      await pumpSummary(tester, signal: signal);
      expect(find.byKey(HistoryKeys.todayRunsSummary), findsNothing);

      history = [todayRunAt(11, minutes: 15)];
      signal.value++;
      await tester.pump();

      expect(find.text('15:00'), findsOneWidget);
      signal.dispose();
    });
  });
}
