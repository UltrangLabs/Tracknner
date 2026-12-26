import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../modules/activity/activity_module.dart';
import '../home/dashboard_screen.dart';
import '../home/home_screen.dart';
import '../layout/main_layout_screen.dart';
import '../run_companion/widgets/run_companion.dart';
import 'constants/routes_path_constant.dart';

// La sesión activa va en el navigator raíz, fuera del shell: así la barra
// inferior se oculta durante la carrera.
final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

// Ruta hija de /carrera: completa queda en kRoutesPath.carreraSesion.
const String _activeSessionSubpath = 'sesion';

GoRouter createAppRouter({String? initialLocation}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation ?? kRoutesPath.dashboard,
    routes: [_buildMainShellRoute()],
  );
}

StatefulShellRoute _buildMainShellRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        MainLayoutScreen(navigationShell: navigationShell),
    branches: [
      _buildDashboardBranch(),
      _buildCarreraBranch(),
      _buildResumenBranch(),
      _buildHistoriaBranch(),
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

StatefulShellBranch _buildCarreraBranch() {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: kRoutesPath.carrera,
        builder: (context, state) => RunReadyScreen(
          onRunInProgress: () => context.go(kRoutesPath.carreraSesion),
          companionBuilder: buildRunCompanion,
        ),
        routes: [_buildActiveSessionRoute()],
      ),
    ],
  );
}

GoRoute _buildActiveSessionRoute() {
  return GoRoute(
    path: _activeSessionSubpath,
    parentNavigatorKey: _rootNavigatorKey,
    builder: (context, state) => ActiveSessionScreen(
      // #43 conecta aquí el cierre de la carrera (monedas y resumen).
      onRunFinished: (_) {},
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

StatefulShellBranch _buildHistoriaBranch() {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: kRoutesPath.historia,
        builder: (context, state) => const DashboardScreen(),
      ),
    ],
  );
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
