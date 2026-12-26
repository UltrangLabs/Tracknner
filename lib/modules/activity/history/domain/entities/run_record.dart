import '../../../../../core/domain/types/app_uuid.dart';

/// Una carrera ya finalizada, tal como la muestran el historial y su detalle.
class RunRecord {
  final AppUuid id;
  final DateTime startedAt;
  final DateTime endedAt;
  final Duration activeDuration;
  final int earnedCoins;

  /// `0` mientras no se mida la distancia con GPS (#37).
  final double distanceMeters;

  /// La mascota que acompañó la carrera; `null` si corrió sin mascota.
  final AppUuid? petId;

  const RunRecord({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.activeDuration,
    required this.earnedCoins,
    required this.distanceMeters,
    this.petId,
  });

  /// Lo que estuvo en pausa entre el inicio y el final.
  Duration get pausedDuration => endedAt.difference(startedAt) - activeDuration;
}
