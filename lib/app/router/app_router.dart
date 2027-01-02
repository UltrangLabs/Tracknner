import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../modules/activity/activity_module.dart';
import '../../modules/pet/pet_module.dart';
import '../daily_mission/widgets/today_mission_card.dart';
import '../daily_summary/screens/no_runs_today_screen.dart';
import '../daily_summary/screens/today_summary_screen.dart';
import '../home/home_screen.dart';
import '../layout/main_layout_screen.dart';
import '../run_closing/screens/run_closing_screen.dart';
import '../run_companion/widgets/run_companion.dart';
import '../run_companion/widgets/run_pet_badge.dart';
import 'constants/routes_path_constant.dart';
import 'services/resumen_redirect.dart';

// La sesión activa va en el navigator raíz, fuera del shell: así la barra
// inferior se oculta durante la carrera.
final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

// Ruta hija de /carrera: completa queda en kRoutesPath.carreraSesion.
const String _activeSessionSubpath = 'sesion';

// Ruta hija de /historia: completa la arma runDetailPathFor.
const String _runDetailSubpath = ':$kRunDetailParam';

// Rutas hijas de /resumen; el resumen de una carrera lo arma runSummaryPathFor.
const String _noRunsTodaySubpath = 'sin-carreras';
const String _todaySubpath = 'hoy';
const String _runSummarySubpath = ':$kRunDetailParam';

/// Alimentar en el Inicio o en «Mascota» avisa a la otra pestaña, que sigue
/// viva, para que refresque saldo, nivel y XP.
typedef _PetFedSignals = ({
  Listenable homeRefresh,
  VoidCallback onFedOnHome,
  Listenable petScreenRefresh,
  VoidCallback onFedOnPetScreen,
});

GoRouter createAppRouter({
  String? initialLocation,
  HasRunsToday hasRuns = hasRunsToday,
}) {
  // Las pestañas siguen vivas; esta señal les avisa que se cerró una carrera
  // para que el inicio, «Resumen», el historial y «Hoy» vuelvan a cargar.
  final ValueNotifier<int> runFinishedSignal = ValueNotifier<int>(0);
  final ValueNotifier<int> fedOnHomeSignal = ValueNotifier<int>(0);
  final ValueNotifier<int> fedOnPetScreenSignal = ValueNotifier<int>(0);
  final _PetFedSignals petFedSignals = (
    homeRefresh: Listenable.merge([runFinishedSignal, fedOnPetScreenSignal]),
    onFedOnHome: () => fedOnHomeSignal.value++,
    petScreenRefresh: Listenable.merge([runFinishedSignal, fedOnHomeSignal]),
    onFedOnPetScreen: () => fedOnPetScreenSignal.value++,
  );

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation ?? kRoutesPath.dashboard,
    routes: [_buildMainShellRoute(runFinishedSignal, hasRuns, petFedSignals)],
  );
}

StatefulShellRoute _buildMainShellRoute(
  ValueNotifier<int> runFinishedSignal,
  HasRunsToday hasRuns,
  _PetFedSignals petFedSignals,
) {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        MainLayoutScreen(navigationShell: navigationShell),
    branches: [
      _buildDashboardBranch(petFedSignals),
      _buildCarreraBranch(runFinishedSignal),
      _buildResumenBranch(runFinishedSignal, hasRuns),
      _buildHistoriaBranch(runFinishedSignal),
      _buildMascotaBranch(petFedSignals),
    ],
  );
}

StatefulShellBranch _buildDashboardBranch(_PetFedSignals petFedSignals) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: kRoutesPath.dashboard,
        builder: (context, state) => HomeScreen(
          refreshSignal: petFedSignals.homeRefresh,
          onPetFed: petFedSignals.onFedOnHome,
        ),
      ),
    ],
  );
}

StatefulShellBranch _buildCarreraBranch(ValueNotifier<int> runFinishedSignal) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: kRoutesPath.carrera,
        builder: (context, state) => RunReadyScreen(
          onRunInProgress: () => context.go(kRoutesPath.carreraSesion),
          companionBuilder: buildRunCompanion,
          belowStartButton: [
            TodayRunsSummary(refreshSignal: runFinishedSignal),
          ],
        ),
        routes: [_buildActiveSessionRoute(runFinishedSignal)],
      ),
    ],
  );
}

GoRoute _buildActiveSessionRoute(ValueNotifier<int> runFinishedSignal) {
  return GoRoute(
    path: _activeSessionSubpath,
    parentNavigatorKey: _rootNavigatorKey,
    builder: (context, state) => ActiveSessionScreen(
      // Sale de la pantalla completa al resumen, que cierra la carrera.
      onRunFinished: (run) => context.go(runSummaryPathFor(run.id.value)),
      onExit: () => context.go(kRoutesPath.carrera),
      companionBuilder: buildRunCompanion,
      extraCards: [TodayMissionCard(refreshSignal: runFinishedSignal)],
    ),
  );
}

StatefulShellBranch _buildResumenBranch(
  ValueNotifier<int> runFinishedSignal,
  HasRunsToday hasRuns,
) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: kRoutesPath.resumen,
        redirect: (context, state) =>
            resumenRedirectFor(state.uri.path, hasRuns: hasRuns),
        routes: [
          GoRoute(
            path: _noRunsTodaySubpath,
            builder: (context, state) => NoRunsTodayScreen(
              onStartRun: () => context.go(kRoutesPath.carrera),
              refreshSignal: runFinishedSignal,
            ),
          ),
          GoRoute(
            path: _todaySubpath,
            builder: (context, state) => RunPetScope(
              child: TodaySummaryScreen(
                onOpenRun: (sessionId) =>
                    context.push(runSummaryPathFor(sessionId.value)),
                petBuilder: buildRunPetBadge,
                refreshSignal: runFinishedSignal,
              ),
            ),
            routes: [_buildRunSummaryRoute(runFinishedSignal)],
          ),
        ],
      ),
    ],
  );
}

GoRoute _buildRunSummaryRoute(ValueNotifier<int> runFinishedSignal) {
  return GoRoute(
    path: _runSummarySubpath,
    builder: (context, state) => RunClosingScreen(
      sessionId: state.pathParameters[kRunDetailParam] ?? '',
      onExit: () => context.go(kRoutesPath.dashboard),
      onBack: () => _backTo(context, kRoutesPath.resumenHoy),
      onClosed: () => runFinishedSignal.value++,
      companion: const RunCompanion(state: RunCompanionState.finished),
    ),
  );
}

StatefulShellBranch _buildHistoriaBranch(ValueNotifier<int> runFinishedSignal) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: kRoutesPath.historia,
        builder: (context, state) => RunPetScope(
          child: RunHistoryScreen(
            onOpenRun: (sessionId) =>
                context.push(runDetailPathFor(sessionId.value)),
            petBuilder: buildRunPetBadge,
            refreshSignal: runFinishedSignal,
          ),
        ),
        routes: [_buildRunDetailRoute()],
      ),
    ],
  );
}

GoRoute _buildRunDetailRoute() {
  return GoRoute(
    path: _runDetailSubpath,
    builder: (context, state) => RunPetScope(
      child: RunDetailScreen(
        sessionId: state.pathParameters[kRunDetailParam] ?? '',
        petBuilder: buildRunPetBadge,
        onBack: () => _backTo(context, kRoutesPath.historia),
      ),
    ),
  );
}

void _backTo(BuildContext context, String fallbackPath) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallbackPath);
  }
}

StatefulShellBranch _buildMascotaBranch(_PetFedSignals petFedSignals) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: kRoutesPath.mascota,
        builder: (context, state) => PetScreen(
          refreshSignal: petFedSignals.petScreenRefresh,
          onFed: petFedSignals.onFedOnPetScreen,
        ),
      ),
    ],
  );
}
