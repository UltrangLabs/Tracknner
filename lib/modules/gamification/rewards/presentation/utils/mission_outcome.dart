import '../../../missions/domain/entities/daily_mission.dart';
import '../../../missions/domain/entities/mission_goal.dart';
import '../../domain/entities/run_reward.dart';

/// Lo que pasó con la misión del día al terminar una carrera.
sealed class MissionOutcome {
  const MissionOutcome();
}

/// La carrera cumplió la misión y pagó sus [rewardCoins].
final class MissionAccomplishedNow extends MissionOutcome {
  final int rewardCoins;

  const MissionAccomplishedNow({required this.rewardCoins});
}

/// Ya estaba cumplida por una carrera anterior del mismo día.
final class MissionAlreadyCompleted extends MissionOutcome {
  const MissionAlreadyCompleted();
}

/// Sigue pendiente; le faltaron [missingMinutes] (redondeado hacia arriba).
final class MissionStillPending extends MissionOutcome {
  final int missingMinutes;

  const MissionStillPending({required this.missingMinutes});
}

MissionOutcome missionOutcomeFor({
  required RunReward reward,
  required DailyMission mission,
  required Duration activeDuration,
}) {
  if (reward.breakdown.missionAccomplished) {
    return MissionAccomplishedNow(rewardCoins: reward.breakdown.missionCoins);
  }

  if (mission.isCompleted) {
    return const MissionAlreadyCompleted();
  }

  return MissionStillPending(
    missingMinutes: _missingMinutes(
      goal: mission.goal,
      activeDuration: activeDuration,
    ),
  );
}

int _missingMinutes({
  required MissionGoal goal,
  required Duration activeDuration,
}) {
  final Duration missing = switch (goal) {
    ActiveTimeGoal(:final targetDuration) => targetDuration - activeDuration,
  };

  return (missing.inSeconds / Duration.secondsPerMinute).ceil();
}
