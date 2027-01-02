import 'security_threat.dart';

typedef SecurityThreatListener = void Function(SecurityThreat threat);

/// Vigila el dispositivo y la app en ejecución. La librería que lo hace vive
/// solo en `core/infrastructure/security/`; el resto de la app usa este
/// contrato.
abstract class SecurityMonitor {
  /// Empieza a vigilar y avisa a [onThreat] cada vez que detecta una amenaza.
  Future<void> start({required SecurityThreatListener onThreat});
}
