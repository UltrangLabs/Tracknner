import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/daily_summary/constants/daily_summary_constants.dart';
import 'package:running/app/daily_summary/screens/no_runs_today_screen.dart';

void main() {
  group('NoRunsTodayScreen', () {
    testWidgets('invites to run with the mission of today', (tester) async {
      var starts = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: NoRunsTodayScreen(
            onStartRun: () => starts++,
            missionCard: const Text('mission'),
          ),
        ),
      );

      expect(find.text('Aún no corres hoy'), findsOneWidget);
      expect(find.text('mission'), findsOneWidget);

      await tester.tap(find.byKey(DailySummaryKeys.startRunButton));

      expect(starts, 1);
    });
  });
}
