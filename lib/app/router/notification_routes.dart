import '../../modules/activity/activity_module.dart';
import 'constants/routes_path_constant.dart';

/// La ruta que abre cada notificación. `null` si la app no la conoce.
String? routeForNotificationPayload(String? payload) {
  return switch (payload) {
    kRunNotificationPayload => kRoutesPath.carreraSesion,
    _ => null,
  };
}
