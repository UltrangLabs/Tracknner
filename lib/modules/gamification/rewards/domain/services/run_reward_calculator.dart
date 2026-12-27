import 'dart:math';

import '../../../missions/domain/entities/daily_mission.dart';
import '../../../missions/domain/entities/mission_attempt.dart';
import '../constants/reward_rules.dart';
import '../entities/daily_reward_totals.dart';
import '../entities/run_reward_breakdown.dart';
import '../strategies/reward_bonus_strategy.dart';

const int _percent = 100;

/// Calcula las monedas de una carrera con las reglas de
/// `.docs/economy-work.md` §2:
///
/// ```
/// base        = 2 por minuto activo (máx. 60 min por día) + misión si la cumple
/// con bonos   = ⌊base × (1 + suma de tasas)⌋, suma de tasas ≤ 0.80
/// acreditadas = mín(con bonos, 350 − lo ya acreditado hoy)
/// ```
class RunRewardCalculator {
  final List<RewardBonusStrategy> _bonusStrategies;

  const RunRewardCalculator({required this._bonusStrategies});

  RunRewardBreakdown calculate({
    required Duration activeDuration,
    required DailyMission mission,
    required DailyRewardTotals rewardedToday,
  }) {
    final int rewardedActiveSeconds = _rewardedActiveSeconds(
      activeDuration: activeDuration,
      rewardedToday: rewardedToday,
    );
    final int timeCoins =
        rewardedActiveSeconds ~/
        Duration.secondsPerMinute *
        kRunRewardRules.coinsPerActiveMinute;

    final bool accomplishesMission =
        !mission.isCompleted &&
        mission.isAccomplishedBy(
          MissionAttempt(activeDuration: activeDuration),
        );
    final int missionCoins = accomplishesMission ? mission.rewardCoins : 0;
    final int baseCoins = timeCoins + missionCoins;

    final int bonusPercent = _bonusPercent(
      RewardContext(
        userId: mission.userId,
        activeDuration: activeDuration,
        accomplishesMission: accomplishesMission,
        baseCoins: baseCoins,
      ),
    );
    final int coinsWithBonus =
        baseCoins * (_percent + bonusPercent) ~/ _percent;

    final int remainingToday = max(
      0,
      kRunRewardRules.dailyCoinsCap - rewardedToday.grantedCoins,
    );

    return RunRewardBreakdown(
      rewardedActiveSeconds: rewardedActiveSeconds,
      timeCoins: timeCoins,
      missionCoins: missionCoins,
      bonusCoins: coinsWithBonus - baseCoins,
      grantedCoins: min(coinsWithBonus, remainingToday),
      missionAccomplished: accomplishesMission,
    );
  }

  int _rewardedActiveSeconds({
    required Duration activeDuration,
    required DailyRewardTotals rewardedToday,
  }) {
    final int remainingSecondsToday = max(
      0,
      kRunRewardRules.maxRewardedActiveSecondsPerDay -
          rewardedToday.rewardedActiveSeconds,
    );

    return min(activeDuration.inSeconds, remainingSecondsToday);
  }

  /// Suma de las tasas en porcentaje entero, para redondear sin errores de
  /// coma flotante (`0.1 + 0.2`).
  int _bonusPercent(RewardContext context) {
    final double totalRate = _bonusStrategies.fold(
      0,
      (total, strategy) => total + strategy.bonusRateFor(context),
    );
    final double cappedRate = totalRate.clamp(0, kRunRewardRules.maxBonusRate);

    return (cappedRate * _percent).round();
  }
}
