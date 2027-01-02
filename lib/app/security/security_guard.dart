import '../../core/domain/errors/error_logger.dart';
import '../../core/domain/security/security_monitor.dart';
import '../../core/domain/security/security_threat.dart';

/// Aplica la reacción a cada amenaza que avisa el [SecurityMonitor]: todas se
/// registran y las de [kBlockingThreats] bloquean la app una sola vez.
class SecurityGuard {
  final SecurityMonitor monitor;
  final ErrorLogger errorLogger;
  final bool allowSideload;

  /// Reemplaza la app por la pantalla de bloqueo.
  final void Function() onBlock;

  bool _isBlocked = false;

  SecurityGuard({
    required this.monitor,
    required this.errorLogger,
    required this.allowSideload,
    required this.onBlock,
  });

  /// `true` desde la primera amenaza que bloquea: el arranque no debe volver a
  /// mostrar la app.
  bool get isBlocked => _isBlocked;

  Future<void> start() => monitor.start(onThreat: _handle);

  /// Bloquea sin esperar una amenaza, p. ej. si el monitor no pudo arrancar.
  void block() {
    if (_isBlocked) return;

    _isBlocked = true;
    onBlock();
  }

  void _handle(SecurityThreat threat) {
    errorLogger.record(
      SecurityThreatDetected(threat),
      StackTrace.current,
      source: ErrorSource.security,
    );

    final reaction = reactionFor(threat, allowSideload: allowSideload);
    if (reaction == SecurityReaction.block) block();
  }
}
