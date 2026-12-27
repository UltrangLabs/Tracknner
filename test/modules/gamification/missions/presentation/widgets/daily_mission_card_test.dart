import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/modules/gamification/gamification_module.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, {bool isCompleted = false}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DailyMissionCard(
            targetDurationSeconds: 900,
            isCompleted: isCompleted,
          ),
        ),
      ),
    );
  }

  group('DailyMissionCard', () {
    testWidgets('a pending mission shows the goal and a flag', (tester) async {
      await pumpCard(tester);

      expect(find.text('MISIÓN DIARIA'), findsOneWidget);
      expect(find.text('Objetivo de hoy: Corre 15 minutos'), findsOneWidget);
      expect(find.byIcon(Icons.flag_rounded), findsOneWidget);
    });

    testWidgets('a completed mission shows a check instead of the flag', (
      tester,
    ) async {
      await pumpCard(tester, isCompleted: true);

      expect(find.text('MISIÓN CUMPLIDA'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byIcon(Icons.flag_rounded), findsNothing);
    });
  });
}
