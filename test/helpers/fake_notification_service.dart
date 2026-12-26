import 'package:running/core/domain/notifications/notification_service.dart';

/// [NotificationService] en memoria: guarda las notificaciones visibles para
/// revisarlas en los tests sin el plugin del sistema.
class FakeNotificationService implements NotificationService {
  bool isPermissionGranted;

  /// Lo que lanza cada publicación, para simular un fallo del plugin.
  Object? errorOnShow;

  final Map<int, OngoingNotification> visible = {};
  int permissionRequests = 0;
  OnNotificationTap? onTap;
  String? payloadThatLaunchedApp;

  FakeNotificationService({this.isPermissionGranted = true});

  @override
  Future<void> init({required OnNotificationTap onTap}) async {
    this.onTap = onTap;
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;

    return isPermissionGranted;
  }

  @override
  Future<void> showOngoing(OngoingNotification notification) async {
    final Object? error = errorOnShow;
    if (error != null) {
      throw error;
    }
    if (!isPermissionGranted) {
      return;
    }

    visible[notification.id] = notification;
  }

  @override
  Future<void> cancel(int id) async {
    visible.remove(id);
  }

  @override
  Future<String?> launchPayload() async => payloadThatLaunchedApp;
}
