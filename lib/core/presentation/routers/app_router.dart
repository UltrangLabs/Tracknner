import 'package:go_router/go_router.dart';

import '../../../modules/profile/presentation/screens/my_profile_screen.dart';
import '../../../shared/layout/main_layout_screen.dart';
import '../../../shared/screens/dashboard_screen.dart';
import 'constants/routes_path_constant.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: kRoutesPath.dashboard,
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
        builder: (context, state) => const MyProfileScreen(),
      ),
    ],
  );
}

StatefulShellBranch _buildCarreraBranch() {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: kRoutesPath.carrera,
        builder: (context, state) => const DashboardScreen(),
      ),
    ],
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
