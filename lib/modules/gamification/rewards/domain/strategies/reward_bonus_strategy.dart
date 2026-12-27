import '../../../../../core/domain/types/app_uuid.dart';

/// Lo que puede mirar un bono para decidir su tasa.
///
/// Es una clase para sumar datos (días de racha, premium, calidad de la
/// mascota) sin cambiar la firma de las estrategias.
class RewardContext {
  final AppUuid userId;
  final Duration activeDuration;
  final bool accomplishesMission;
  final int baseCoins;

  const RewardContext({
    required this.userId,
    required this.activeDuration,
    required this.accomplishesMission,
    required this.baseCoins,
  });
}

/// Un bono sobre las monedas base de una carrera (racha, anuncio, premium…).
///
/// Devuelve solo su tasa (`0.10` es +10 %): [RunRewardCalculator] las suma,
/// limita el total y redondea, así ningún bono multiplica a otro.
abstract interface class RewardBonusStrategy {
  double bonusRateFor(RewardContext context);
}
