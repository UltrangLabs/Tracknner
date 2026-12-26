import 'package:go_router/go_router.dart';

import '../../core/di/injection_container.dart';
import '../../core/domain/errors/error_logger.dart';
import '../../core/domain/notifications/notification_service.dart';
import '../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../modules/activity/activity_module.dart';
import '../router/constants/routes_path_constant.dart';
import '../router/notification_routes.dart';

/// La ruta inicial: la sesión si la app se abrió tocando la notificación de la
/// carrera, o el inicio.
Future<String> initialLocationFromNotification() async {
  try {
    final String? payload = await sl<NotificationService>().launchPayload();

    return routeForNotificationPayload(payload) ?? kRoutesPath.dashboard;
  } catch (error, stackTrace) {
    _record(error, stackTrace);

    return kRoutesPath.dashboard;
  }
}

/// Abre la sesión al tocar la notificación con la app abierta, y vuelve a
/// mostrar la carrera recuperada. Nunca impide que la app arranque.
Future<void> setUpRunNotification(GoRouter router) async {
  try {
    await sl<NotificationService>().init(
      onTap: (payload) {
        final String? route = routeForNotificationPayload(payload);
        if (route != null) {
          router.go(route);
        }
      },
    );

    final ActiveRunSession? session =
        await sl<ExecuteGetActiveRunSessionUseCase>()(const NoParams());
    await sl<RunNotifier>().sync(session);
  } catch (error, stackTrace) {
    _record(error, stackTrace);
  }
}

void _record(Object error, StackTrace stackTrace) {
  sl<ErrorLogger>().record(error, stackTrace, source: ErrorSource.notification);
}
