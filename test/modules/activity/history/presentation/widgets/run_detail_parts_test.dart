import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/history/presentation/constants/history_constants.dart';
import 'package:running/modules/activity/history/presentation/widgets/run_detail_stats.dart';
import 'package:running/modules/activity/history/presentation/widgets/run_history_empty.dart';
import 'package:running/modules/activity/history/presentation/widgets/run_map_placeholder.dart';

void main() {
  final DateTime startedAt = DateTime.utc(2026, 12, 14, 12);

  Future<void> pump(WidgetTester tester, Widget child) {
    return tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  }

  testWidgets(
    'RunDetailStats shows the pause, coins and coming soon GPS stats',
    (tester) async {
      await pump(
        tester,
        RunDetailStats(
          run: RunRecord(
            id: AppUuid('run-id'),
            startedAt: startedAt,
            endedAt: startedAt.add(const Duration(minutes: 30)),
            activeDuration: const Duration(minutes: 25),
            earnedCoins: 30,
            distanceMeters: 0,
          ),
        ),
      );

      expect(find.text('05:00'), findsOneWidget);
      expect(find.text(coinsValueFor(30)), findsOneWidget);
      expect(find.text(kHistoryStrings.noGpsValue), findsNothing);
      expect(find.text(kHistoryStrings.comingSoon), findsNWidgets(2));
    },
  );

  testWidgets('RunMapPlaceholder explains the map comes with GPS', (
    tester,
  ) async {
    await pump(tester, const RunMapPlaceholder());

    expect(find.text(kHistoryStrings.comingSoon), findsOneWidget);
    expect(find.text(kHistoryStrings.mapPlaceholder), findsOneWidget);
  });

  testWidgets('RunHistoryEmpty explains there are no runs yet', (tester) async {
    await pump(tester, const RunHistoryEmpty());

    expect(find.text(kHistoryStrings.emptyTitle), findsOneWidget);
  });
}
