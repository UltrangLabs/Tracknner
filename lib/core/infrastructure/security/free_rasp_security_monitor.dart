import 'package:freerasp/freerasp.dart';

import '../../domain/security/security_monitor.dart';
import '../../domain/security/security_threat.dart';

/// Id de la app de producción que freeRASP compara con la app instalada.
const String kReleasePackageName = 'com.ultrang.tracknner';

/// [SecurityMonitor] con freeRASP (Talsec). Es el único archivo que importa
/// `freerasp`: cambiar de librería solo toca este adaptador.
class FreeRaspSecurityMonitor implements SecurityMonitor {
  final String packageName;

  /// Hashes Base64 del SHA-256 de los certificados de firma esperados.
  final List<String> certificateHashes;

  /// Correo que recibe los reportes de seguridad de Talsec.
  final String watcherMail;

  const FreeRaspSecurityMonitor({
    required this.packageName,
    required this.certificateHashes,
    required this.watcherMail,
  });

  @override
  Future<void> start({required SecurityThreatListener onThreat}) async {
    await Talsec.instance.attachListener(threatCallbackFor(onThreat));
    await Talsec.instance.start(
      TalsecConfig(
        androidConfig: AndroidConfig(
          packageName: packageName,
          certificateHashes: certificateHashes,
        ),
        watcherMail: watcherMail,
        // Si alguien logra saltarse los avisos, freeRASP cierra la app.
        killOnBypass: true,
      ),
    );
  }
}

/// Traduce los avisos de freeRASP a [SecurityThreat]. Las detecciones que la
/// app no atiende quedan sin callback.
ThreatCallback threatCallbackFor(SecurityThreatListener onThreat) {
  return ThreatCallback(
    onAppIntegrity: () => onThreat(SecurityThreat.appIntegrity),
    onHooks: () => onThreat(SecurityThreat.hooks),
    onDebug: () => onThreat(SecurityThreat.debugger),
    onObfuscationIssues: () => onThreat(SecurityThreat.obfuscationIssues),
    onPrivilegedAccess: () => onThreat(SecurityThreat.privilegedAccess),
    onSimulator: () => onThreat(SecurityThreat.simulator),
    onUnofficialStore: () => onThreat(SecurityThreat.unofficialStore),
    onMultiInstance: () => onThreat(SecurityThreat.multiInstance),
    onBootloader: () => onThreat(SecurityThreat.bootloader),
    onAutomation: () => onThreat(SecurityThreat.automation),
    onDevMode: () => onThreat(SecurityThreat.devMode),
    onAdbEnabled: () => onThreat(SecurityThreat.adbEnabled),
    onTimeSpoofing: () => onThreat(SecurityThreat.timeSpoofing),
    onLocationSpoofing: () => onThreat(SecurityThreat.locationSpoofing),
  );
}
