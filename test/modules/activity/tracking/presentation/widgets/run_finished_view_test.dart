import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/tracking/presentation/constants/tracking_keys.dart';
import 'package:running/modules/activity/tracking/presentation/widgets/run_finished_view.dart';

void main() {
  testWidgets('shows the active time and goes back on tap', (tester) async {
    final DateTime startedAt = DateTime.utc(2026, 12, 19, 7);
    final RunSession run = RunSession(
      id: AppUuid('session-id'),
      userId: AppUuid('user-id'),
      startedAt: startedAt,
      endedAt: startedAt.add(const Duration(minutes: 30)),
      duration: const Duration(minutes: 25),
      segments: const [],
    );
    var backs = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RunFinishedView(run: run, onBack: () => backs++),
        ),
      ),
    );

    expect(find.text('25:00'), findsOneWidget);

    await tester.tap(find.byKey(TrackingKeys.backButton));

    expect(backs, 1);
  });
}
