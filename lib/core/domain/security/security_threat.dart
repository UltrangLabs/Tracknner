/// Amenazas de seguridad que se vigilan en producción.
///
/// Solo están las que la app atiende; las demás detecciones del monitor
/// (bloqueo de pantalla, VPN, Wi-Fi, capturas…) no se activan.
enum SecurityThreat {
  appIntegrity,
  hooks,
  debugger,
  obfuscationIssues,
  privilegedAccess,
  simulator,
  unofficialStore,
  multiInstance,
  bootloader,
  automation,
  devMode,
  adbEnabled,
  timeSpoofing,
  locationSpoofing,
}

/// Qué hace la app ante una amenaza.
enum SecurityReaction { block, record }

/// Amenazas que bloquean la app: la modifican, la inspeccionan o la sacan del
/// entorno previsto. El resto solo se registra, para no echar a usuarios reales.
const Set<SecurityThreat> kBlockingThreats = {
  SecurityThreat.appIntegrity,
  SecurityThreat.hooks,
  SecurityThreat.debugger,
  SecurityThreat.obfuscationIssues,
  SecurityThreat.privilegedAccess,
  SecurityThreat.simulator,
  SecurityThreat.unofficialStore,
};

/// Reacción ante [threat]. Con [allowSideload] (solo el APK local de
/// producción) la instalación fuera de Play se registra en vez de bloquear.
SecurityReaction reactionFor(
  SecurityThreat threat, {
  required bool allowSideload,
}) {
  if (allowSideload && threat == SecurityThreat.unofficialStore) {
    return SecurityReaction.record;
  }

  return kBlockingThreats.contains(threat)
      ? SecurityReaction.block
      : SecurityReaction.record;
}

/// Error que se registra cuando el monitor detecta una amenaza.
class SecurityThreatDetected implements Exception {
  final SecurityThreat threat;

  const SecurityThreatDetected(this.threat);

  @override
  String toString() => 'SecurityThreatDetected(${threat.name})';
}
