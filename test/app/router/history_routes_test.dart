import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:running/app/router/app_router.dart';
import 'package:running/app/router/constants/routes_path_constant.dart';
import 'package:running/modules/activity/activity_module.dart';

import '../../helpers/seeders.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  Future<void> settleWithDatabase(WidgetTester tester) async {
    for (var round = 0; round < 3; round++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  // The loading spinner keeps animating until the database answers, so the
  // transition is pumped for a fixed time instead of pumpAndSettle.
  Future<void> navigate(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await settleWithDatabase(tester);
  }

  Future<GoRouter> pumpApp(WidgetTester tester, String location) async {
    final GoRouter router = createAppRouter(initialLocation: location);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await settleWithDatabase(tester);
    return router;
  }

  Future<void> seedOneRun(WidgetTester tester) {
    return tester
        .runAsync(() async {
          final user = await seedUser();
          await seedRunSession(
            owner: user,
            startedAt: DateTime.now().toUtc().subtract(
              const Duration(hours: 3),
            ),
            activeDuration: const Duration(minutes: 25),
          );
        })
        .then((_) {});
  }

  group('history routes', () {
    testWidgets('the Historial tab opens a run and comes back', (tester) async {
      await seedOneRun(tester);
      await pumpApp(tester, kRoutesPath.historia);
      expect(find.byKey(HistoryKeys.historyList), findsOneWidget);

      await tester.tap(find.text('25:00'));
      await navigate(tester);
      expect(find.byKey(HistoryKeys.detailActiveTime), findsOneWidget);

      await tester.tap(find.byKey(HistoryKeys.backButton));
      await navigate(tester);
      expect(find.byKey(HistoryKeys.historyList), findsOneWidget);
    });

    testWidgets('a detail opened directly goes back to the history', (
      tester,
    ) async {
      await pumpApp(tester, runDetailPathFor('not-a-uuid'));
      expect(find.byKey(HistoryKeys.detailError), findsOneWidget);

      await tester.tap(find.byKey(HistoryKeys.detailBackButton));
      await navigate(tester);

      expect(find.byKey(HistoryKeys.historyScreen), findsOneWidget);
    });

    testWidgets('the Carrera tab shows the last run', (tester) async {
      await seedOneRun(tester);
      await pumpApp(tester, kRoutesPath.carrera);

      expect(find.byKey(HistoryKeys.lastRunSummary), findsOneWidget);
    });
  });
}
