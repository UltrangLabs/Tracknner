import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection_container.dart';
import '../../modules/activity/activity_module.dart';
import '../home/dashboard_screen.dart';
import '../home/home_screen.dart';
import '../layout/main_layout_screen.dart';
import '../run_closing/run_closing_coordinator.dart';
import '../run_companion/widgets/run_companion.dart';
import '../run_companion/widgets/run_pet_badge.dart';
import 'constants/routes_path_constant.dart';

// La sesión activa va en el navigator raíz, fuera del shell: así la barra
// inferior se oculta durante la carrera.
final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

// Ruta hija de /carrera: completa queda en kRoutesPath.carreraSesion.
const String _activeSessionSubpath = 'sesion';

// Ruta hija de /historia: completa la arma runDetailPathFor.
const String _runDetailSubpath = ':$kRunDetailParam';

GoRouter createAppRouter({String? initialLocation}) {
  // Las pestañas siguen vivas; esta señal les avisa que terminó una carrera
  // para que el historial y «Última carrera» vuelvan a cargar.
  final ValueNotifier<int> runFinishedSignal = ValueNotifier<int>(0);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation ?? kRoutesPath.dashboard,
    routes: [_buildMainShellRoute(runFinishedSignal)],
  );
}

StatefulShellRoute _buildMainShellRoute(ValueNotifier<int> runFinishedSignal) {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        MainLayoutScreen(navigationShell: navigationShell),
    branches: [
      _buildDashboardBranch(),
      _buildCarreraBranch(runFinishedSignal),
      _buildResumenBranch(),
      _buildHistoriaBranch(runFinishedSignal),
      _buildMascotaBranch(),
    ],
  );
}

StatefulShellBranch _buildDashboardBranch() {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: kRoutesPath.dashboard,
        builder: (context, state) => const HomeScreen(),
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
      // Anota lo que cruza módulos y luego avisa a las pestañas que recarguen.
      onRunFinished: (run) => unawaited(
        sl<RunClosingCoordinator>()
            .completeRun(run)
            .whenComplete(() => runFinishedSignal.value++),
      ),
      onExit: () => context.go(kRoutesPath.carrera),
      companionBuilder: buildRunCompanion,
    ),
  );
}

StatefulShellBranch _buildResumenBranch() {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: kRoutesPath.resumen,
        builder: (context, state) => const DashboardScreen(),
      ),
    ],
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
        onBack: () => _backToHistory(context),
      ),
    ),
  );
}

void _backToHistory(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(kRoutesPath.historia);
  }
}

StatefulShellBranch _buildMascotaBranch() {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: kRoutesPath.mascota,
        builder: (context, state) => const DashboardScreen(),
      ),
    ],
  );
}
