import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../domain/notifications/notification_service.dart';

// Silueta blanca sobre transparente: android/app/src/main/res/drawable/.
const String _defaultIcon = '@drawable/ic_notification';
// Un canal no cambia de importancia después de creado: el id nuevo reemplaza
// al canal anterior, de importancia baja, que Android ocultaba en la pantalla
// de bloqueo por tratarlo como silencioso.
const String _ongoingChannelId = 'ongoing_activity_visible';
const String _ongoingChannelName = 'Actividad en curso';
const String _ongoingChannelDescription =
    'Muestra la actividad que sigue en curso';

/// [NotificationService] con `flutter_local_notifications`. Solo publica en
/// Android; en el resto de plataformas no hace nada.
class LocalNotificationsAdapter implements NotificationService {
  final FlutterLocalNotificationsPlugin _plugin;

  LocalNotificationsAdapter({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  bool get _isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> init({required OnNotificationTap onTap}) async {
    if (!_isSupported) {
      return;
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_defaultIcon),
      ),
      onDidReceiveNotificationResponse: (response) {
        final String? payload = response.payload;
        if (payload != null) {
          onTap(payload);
        }
      },
    );
  }

  @override
  Future<bool> requestPermission() async {
    if (!_isSupported) {
      return false;
    }

    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> showOngoing(OngoingNotification notification) async {
    if (!await _areEnabled()) {
      return;
    }

    final DateTime? chronometerStartsAt = notification.chronometerStartsAt;

    await _plugin.show(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      payload: notification.tapPayload,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _ongoingChannelId,
          _ongoingChannelName,
          channelDescription: _ongoingChannelDescription,
          // Importancia normal sin sonido ni vibración: se ve en la pantalla de
          // bloqueo sin sonar en cada actualización.
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          playSound: false,
          enableVibration: false,
          visibility: NotificationVisibility.public,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          category: AndroidNotificationCategory.workout,
          showWhen: chronometerStartsAt != null,
          when: chronometerStartsAt?.millisecondsSinceEpoch,
          usesChronometer: chronometerStartsAt != null,
        ),
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (!_isSupported) {
      return;
    }

    await _plugin.cancel(id: id);
  }

  @override
  Future<String?> launchPayload() async {
    if (!_isSupported) {
      return null;
    }

    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) {
      return null;
    }

    return details?.notificationResponse?.payload;
  }

  Future<bool> _areEnabled() async {
    if (!_isSupported) {
      return false;
    }

    return await _android?.areNotificationsEnabled() ?? false;
  }
}
