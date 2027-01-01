import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:running/app/daily_summary/constants/daily_summary_constants.dart';
import 'package:running/app/router/app_router.dart';
import 'package:running/app/router/constants/routes_path_constant.dart';
import 'package:running/app/router/services/resumen_redirect.dart';
import 'package:running/modules/activity/activity_module.dart';
import 'package:running/modules/gamification/gamification_module.dart';

import '../../helpers/seeders.dart';
import '../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  Future<void> settleWithDatabase(WidgetTester tester) async {
    for (var round = 0; round < 6; round++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  /// Cerrar una carrera es una transacción real: con la máquina cargada no
  /// alcanza un número fijo de rondas, así que se espera a [isReady].
  Future<void> settleUntil(WidgetTester tester, bool Function() isReady) async {
    const int maxRounds = 20;

    for (var round = 0; round < maxRounds && !isReady(); round++) {
      await settleWithDatabase(tester);
    }
  }

  // Los indicadores de carga siguen animando hasta que responde la base, así
  // que la transición se avanza un tiempo fijo en vez de pumpAndSettle.
  Future<void> navigate(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await settleWithDatabase(tester);
  }

  Future<GoRouter> pumpApp(WidgetTester tester, String location) async {
    final GoRouter router = createAppRouter(initialLocation: location);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await settleWithDatabase(tester);
    await settleWithDatabase(tester);
    return router;
  }

  String currentPath(GoRouter router) =>
      router.routeInformationProvider.value.uri.path;

  /// Usuario con mascota y, con [withRun], una carrera de 15 minutos hoy.
  Future<RunSession?> seedToday(
    WidgetTester tester, {
    bool withRun = false,
  }) async {
    RunSession? run;

    await tester.runAsync(() async {
      final user = await seedUser();
      await seedPet(owner: user);
      if (withRun) {
        run = await seedRunSession(
          owner: user,
          startedAt: _startOfTodayUtc(),
          activeDuration: const Duration(minutes: 15),
        );
      }
    });

    return run;
  }

  String todayCoins(WidgetTester tester) {
    return tester.widget<Text>(find.byKey(DailySummaryKeys.todayCoins)).data ??
        '';
  }

  group('Resumen routes', () {
    testWidgets('without runs today it invites to run', (tester) async {
      await seedToday(tester);
      final GoRouter router = await pumpApp(tester, kRoutesPath.resumen);

      expect(currentPath(router), kRoutesPath.resumenSinCarreras);
      expect(find.byKey(DailySummaryKeys.noRunsScreen), findsOneWidget);

      await tester.tap(find.byKey(DailySummaryKeys.startRunButton));
      await navigate(tester);

      expect(currentPath(router), kRoutesPath.carrera);
    });

    testWidgets('with a run today it shows Tu día and opens the run summary', (
      tester,
    ) async {
      await seedToday(tester, withRun: true);
      final GoRouter router = await pumpApp(tester, kRoutesPath.resumen);

      expect(currentPath(router), kRoutesPath.resumenHoy);
      expect(todayCoins(tester), '0 / 350');

      await tester.tap(find.byType(RunHistoryCard));
      await navigate(tester);
      await settleUntil(
        tester,
        () => find.byKey(RewardsKeys.summaryScreen).evaluate().isNotEmpty,
      );

      expect(find.byKey(RewardsKeys.summaryScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('+100'), findsWidgets);

      await tester.binding.handlePopRoute();
      await navigate(tester);
      await settleUntil(
        tester,
        () => find.text('100 / 350').evaluate().isNotEmpty,
      );

      expect(currentPath(router), kRoutesPath.resumenHoy);
      expect(todayCoins(tester), '100 / 350');
    });

    testWidgets('a run summary opened directly closes the run once', (
      tester,
    ) async {
      final RunSession? run = await seedToday(tester, withRun: true);
      final GoRouter router = await pumpApp(
        tester,
        runSummaryPathFor(run!.id.value),
      );

      expect(find.byKey(RewardsKeys.summaryScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(RewardsKeys.exitButton),
        200,
        scrollable: find
            .descendant(
              of: find.byKey(RewardsKeys.summaryScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.byKey(RewardsKeys.exitButton));
      await navigate(tester);

      expect(currentPath(router), kRoutesPath.dashboard);
      await navigate(tester);
      expect(find.text('MISIÓN CUMPLIDA'), findsOneWidget);
    });
  });

  group('resumenRedirectFor', () {
    Future<bool> withRuns() async => true;
    Future<bool> withoutRuns() async => false;

    test('chooses Tu día when there are runs today', () async {
      expect(
        await resumenRedirectFor(kRoutesPath.resumen, hasRuns: withRuns),
        kRoutesPath.resumenHoy,
      );
      expect(
        await resumenRedirectFor(
          kRoutesPath.resumenSinCarreras,
          hasRuns: withRuns,
        ),
        kRoutesPath.resumenHoy,
      );
      expect(
        await resumenRedirectFor(kRoutesPath.resumenHoy, hasRuns: withRuns),
        isNull,
      );
    });

    test('chooses the invitation when nobody ran today', () async {
      expect(
        await resumenRedirectFor(kRoutesPath.resumenHoy, hasRuns: withoutRuns),
        kRoutesPath.resumenSinCarreras,
      );
      expect(
        await resumenRedirectFor(
          kRoutesPath.resumenSinCarreras,
          hasRuns: withoutRuns,
        ),
        isNull,
      );
    });

    test('never redirects the summary of a run', () async {
      expect(
        await resumenRedirectFor(
          runSummaryPathFor('session-id'),
          hasRuns: withoutRuns,
        ),
        isNull,
      );
    });
  });
}

/// Un minuto después de la medianoche local: siempre es «hoy», aunque el test
/// corra justo después de medianoche.
DateTime _startOfTodayUtc() {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day, 0, 1).toUtc();
}
