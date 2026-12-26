import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

// En CI se sube con E2E_TIMEOUT_SECONDS (.env.test), igual que pump_helpers.
const int _timeoutSeconds = int.fromEnvironment(
  'E2E_TIMEOUT_SECONDS',
  defaultValue: 10,
);
const Duration _pumpInterval = Duration(milliseconds: 100);

/// Las notificaciones solo se publican en Android: en el escritorio estas
/// comprobaciones no aplican.
bool get canCheckNotifications =>
    defaultTargetPlatform == TargetPlatform.android;

/// El título de la notificación de la app que está visible, o `null`.
Future<String?> visibleNotificationTitle() async {
  final notifications = await FlutterLocalNotificationsPlugin()
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.getActiveNotifications();

  return notifications?.singleOrNull?.title;
}

/// Espera a que la notificación visible tenga [title] (`null`: que no haya
/// ninguna). En el escritorio no hace nada.
Future<void> pumpUntilNotification(WidgetTester tester, String? title) async {
  if (!canCheckNotifications) {
    return;
  }

  final deadline = DateTime.now().add(const Duration(seconds: _timeoutSeconds));
  String? lastTitle;

  while ((lastTitle = await visibleNotificationTitle()) != title) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure(
        'Tiempo agotado esperando la notificación "$title"; '
        'se ve "$lastTitle".',
      );
    }
    await tester.pump(_pumpInterval);
  }
}
