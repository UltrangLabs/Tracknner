import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/infrastructure/adapters/uuid_adapter.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/activity/history/presentation/constants/history_constants.dart';
import 'package:running/modules/activity/history/presentation/utils/format_run_date.dart';
import 'package:running/modules/pet/pet_module.dart';

import '../../../../../helpers/seeders.dart';
import '../../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  final DateTime startedAt = DateTime.utc(2026, 12, 14, 12);

  // Gives the in-memory database real time to answer, a few rounds in case
  // the machine is busy.
  Future<void> settleWithDatabase(WidgetTester tester) async {
    for (var round = 0; round < 3; round++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  Future<int> pumpDetail(WidgetTester tester, String sessionId) async {
    var backs = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: RunDetailScreen(
          sessionId: sessionId,
          onBack: () => backs++,
          petBuilder: (_, petId) => Text('pet ${petId.value}'),
          controllerFactory: () => sl<RunDetailController>(),
        ),
      ),
    );
    await settleWithDatabase(tester);
    return backs;
  }

  group('RunDetailScreen', () {
    testWidgets('shows the date, times, active time and stats', (tester) async {
      late String runId;
      await tester.runAsync(() async {
        final user = await seedUser();
        final run = await seedRunSession(
          owner: user,
          startedAt: startedAt,
          activeDuration: const Duration(minutes: 25),
          pausedDuration: const Duration(minutes: 5),
          earnedCoins: 30,
        );
        runId = run.id.value;
      });

      await pumpDetail(tester, runId);

      expect(find.text(formatRunDate(startedAt.toLocal())), findsOneWidget);
      expect(
        find.text(
          formatRunTimeRange(
            start: startedAt.toLocal(),
            end: startedAt.add(const Duration(minutes: 30)).toLocal(),
          ),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.byKey(HistoryKeys.detailActiveTime)).data,
        '25:00',
      );
      expect(find.text('05:00'), findsOneWidget);
      expect(find.text(coinsValueFor(30)), findsOneWidget);
      expect(find.byKey(HistoryKeys.mapPlaceholder), findsOneWidget);
    });

    testWidgets('shows the pet that ran that day', (tester) async {
      late String runId;
      late Pet pet;
      await tester.runAsync(() async {
        final user = await seedUser();
        pet = await seedPet(owner: user);
        final run = await seedRunSession(
          owner: user,
          startedAt: startedAt,
          activeDuration: const Duration(minutes: 25),
          pet: pet,
        );
        runId = run.id.value;
      });

      await pumpDetail(tester, runId);

      expect(find.text('pet ${pet.id.value}'), findsOneWidget);
    });

    testWidgets('shows no pet when the user ran alone', (tester) async {
      late String runId;
      await tester.runAsync(() async {
        final user = await seedUser();
        final run = await seedRunSession(
          owner: user,
          startedAt: startedAt,
          activeDuration: const Duration(minutes: 25),
        );
        runId = run.id.value;
      });

      await pumpDetail(tester, runId);

      expect(find.textContaining('pet '), findsNothing);
    });

    testWidgets('explains a missing run and goes back', (tester) async {
      var backs = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: RunDetailScreen(
            sessionId: generateUuidV4().value,
            onBack: () => backs++,
            controllerFactory: () => sl<RunDetailController>(),
          ),
        ),
      );
      await settleWithDatabase(tester);

      expect(find.text('No encontramos esa carrera'), findsOneWidget);

      await tester.tap(find.byKey(HistoryKeys.detailBackButton));
      await tester.tap(find.byKey(HistoryKeys.backButton));

      expect(backs, 2);
    });
  });
}
