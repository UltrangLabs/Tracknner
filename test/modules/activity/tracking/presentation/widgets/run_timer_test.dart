import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/activity/tracking/presentation/widgets/run_timer.dart';

Future<void> _pumpTimer(
  WidgetTester tester, {
  required Duration Function() activeDurationNow,
  required bool isRunning,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: RunTimer(
          activeDurationNow: activeDurationNow,
          isRunning: isRunning,
        ),
      ),
    ),
  );
}

void main() {
  group('RunTimer', () {
    testWidgets('refreshes every second while running', (tester) async {
      var elapsed = const Duration(minutes: 12, seconds: 48);
      await _pumpTimer(
        tester,
        activeDurationNow: () => elapsed,
        isRunning: true,
      );
      expect(find.text('12:48'), findsOneWidget);

      elapsed += const Duration(seconds: 1);
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('12:49'), findsOneWidget);
    });

    testWidgets('does not refresh while paused', (tester) async {
      var elapsed = const Duration(minutes: 5);
      await _pumpTimer(
        tester,
        activeDurationNow: () => elapsed,
        isRunning: false,
      );

      elapsed += const Duration(seconds: 3);
      await tester.pump(const Duration(seconds: 3));

      expect(find.text('05:00'), findsOneWidget);
    });

    testWidgets('shows the hours after the first hour', (tester) async {
      await _pumpTimer(
        tester,
        activeDurationNow: () => const Duration(hours: 1, seconds: 5),
        isRunning: false,
      );

      expect(find.text('1:00:05'), findsOneWidget);
    });
  });
}
