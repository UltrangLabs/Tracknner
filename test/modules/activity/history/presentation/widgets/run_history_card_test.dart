import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/history/presentation/constants/history_constants.dart';
import 'package:running/modules/activity/history/presentation/utils/format_run_date.dart';
import 'package:running/modules/activity/history/presentation/widgets/run_history_card.dart';

void main() {
  final DateTime startedAt = DateTime.utc(2026, 12, 14, 12);
  final AppUuid petId = AppUuid('pet-id');
  const Key petKey = Key('pet');

  RunRecord runWith({AppUuid? petId}) => RunRecord(
    id: AppUuid('run-id'),
    startedAt: startedAt,
    endedAt: startedAt.add(const Duration(minutes: 30)),
    activeDuration: const Duration(minutes: 25),
    earnedCoins: 30,
    distanceMeters: 0,
    petId: petId,
  );

  Future<void> pumpCard(
    WidgetTester tester, {
    required RunRecord run,
    VoidCallback? onTap,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RunHistoryCard(
            run: run,
            onTap: onTap ?? () {},
            petBuilder: (_, _) => const SizedBox(key: petKey),
          ),
        ),
      ),
    );
  }

  group('RunHistoryCard', () {
    testWidgets('shows the date, time, coins and distance', (tester) async {
      await pumpCard(tester, run: runWith());

      expect(find.text(formatRunDate(startedAt.toLocal())), findsOneWidget);
      expect(find.text('25:00'), findsOneWidget);
      expect(find.text(coinsValueFor(30)), findsOneWidget);
      expect(find.text(kHistoryStrings.noGpsValue), findsOneWidget);
    });

    testWidgets('shows the pet only when the run had one', (tester) async {
      await pumpCard(tester, run: runWith());
      expect(find.byKey(petKey), findsNothing);

      await pumpCard(tester, run: runWith(petId: petId));
      expect(find.byKey(petKey), findsOneWidget);
    });

    testWidgets('opens the run when tapped', (tester) async {
      var taps = 0;
      await pumpCard(tester, run: runWith(), onTap: () => taps++);

      await tester.tap(find.byType(RunHistoryCard));

      expect(taps, 1);
    });
  });
}
