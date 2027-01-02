import '../../../../../core/domain/errors/error_logger.dart';
import '../../../../../core/domain/notifications/notification_service.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../../shared/utils/format_elapsed.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/entities/run_session_state.dart';
import '../../domain/services/run_session_rules.dart';
import '../constants/tracking_constants.dart';

/// Lo que recibe la app al tocar la notificación; `app/` lo traduce a la ruta
/// de la sesión activa.
const String kRunNotificationPayload = 'run_session';

const int _runNotificationId = 1;

/// Muestra la carrera en curso en la barra de notificaciones. Nunca lanza: un
/// fallo del sistema se registra y la carrera sigue igual.
class RunNotifier {
  final NotificationService _service;
  final GetCurrentTime _getCurrentTime;
  final ErrorLogger _errorLogger;

  RunNotifier({
    required this._service,
    required this._getCurrentTime,
    required this._errorLogger,
  });

  /// Pide el permiso (Android solo pregunta las primeras veces) y muestra la
  /// carrera. Sin permiso, no muestra nada.
  Future<void> showAfterAskingPermission(ActiveRunSession session) {
    return _safely(() async {
      final bool isGranted = await _service.requestPermission();
      if (isGranted) {
        await _service.showOngoing(_notificationFor(session));
      }
    });
  }

  Future<void> show(ActiveRunSession session) {
    return _safely(() => _service.showOngoing(_notificationFor(session)));
  }

  Future<void> clear() {
    return _safely(() => _service.cancel(_runNotificationId));
  }

  /// Deja la notificación igual que la carrera guardada: la muestra si hay una
  /// en curso y, si no, quita la que haya quedado de antes.
  Future<void> sync(ActiveRunSession? session) {
    return session == null ? clear() : show(session);
  }

  OngoingNotification _notificationFor(ActiveRunSession session) {
    final DateTime now = _getCurrentTime();
    final Duration activeDuration = calculateActiveDuration(
      segments: session.segments,
      now: now,
    );

    return switch (session.state) {
      RunningState() => OngoingNotification(
        id: _runNotificationId,
        title: kRunNotificationStrings.runningTitle,
        body: kRunNotificationStrings.runningBody,
        chronometerStartsAt: now.subtract(activeDuration),
        tapPayload: kRunNotificationPayload,
      ),
      PausedState() => OngoingNotification(
        id: _runNotificationId,
        title: kRunNotificationStrings.pausedTitle,
        body: pausedNotificationBodyFor(formatElapsed(activeDuration)),
        tapPayload: kRunNotificationPayload,
      ),
    };
  }

  Future<void> _safely(Future<void> Function() action) async {
    try {
      await action();
    } catch (error, stackTrace) {
      _errorLogger.record(error, stackTrace, source: ErrorSource.notification);
    }
  }
}
