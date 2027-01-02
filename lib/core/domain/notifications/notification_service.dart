/// Una notificación fija, que el usuario no puede descartar, para una
/// actividad que sigue en curso.
class OngoingNotification {
  final int id;
  final String title;
  final String body;

  /// Desde cuándo cuenta el cronómetro nativo. `null` lo oculta.
  final DateTime? chronometerStartsAt;

  /// Lo que recibe la app cuando el usuario toca la notificación.
  final String tapPayload;

  const OngoingNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.tapPayload,
    this.chronometerStartsAt,
  });
}

typedef OnNotificationTap = void Function(String payload);

/// Notificaciones locales del sistema. Sin permiso, ningún método falla: solo
/// no se muestra nada.
abstract class NotificationService {
  Future<void> init({required OnNotificationTap onTap});

  /// Pide el permiso si hace falta. `false` si el usuario no lo concede.
  Future<bool> requestPermission();

  Future<void> showOngoing(OngoingNotification notification);

  Future<void> cancel(int id);

  /// El payload de la notificación que abrió la app, si la abrió una.
  Future<String?> launchPayload();
}
