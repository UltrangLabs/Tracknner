import 'package:running/core/domain/types/app_uuid.dart';
import 'package:running/modules/gamification/gamification_module.dart';

/// Datos de prueba del resumen post-carrera.
RunReward rewardWith({
  int timeCoins = 30,
  int missionCoins = 70,
  int bonusCoins = 0,
  int? grantedCoins,
  bool missionAccomplished = true,
}) {
  return RunReward(
    id: AppUuid('reward-id'),
    sessionId: AppUuid('session-id'),
    userId: AppUuid('user-id'),
    rewardDate: '2026-12-26',
    rewardedAt: DateTime.utc(2026, 12, 26, 12),
    breakdown: RunRewardBreakdown(
      rewardedActiveSeconds: 900,
      timeCoins: timeCoins,
      missionCoins: missionCoins,
      bonusCoins: bonusCoins,
      grantedCoins: grantedCoins ?? timeCoins + missionCoins + bonusCoins,
      missionAccomplished: missionAccomplished,
    ),
  );
}

DailyMission missionWith({
  Duration target = const Duration(minutes: 15),
  DailyMissionStatus status = DailyMissionStatus.pending,
}) {
  return DailyMission(
    id: AppUuid('mission-id'),
    userId: AppUuid('user-id'),
    assignedDate: '2026-12-26',
    difficulty: MissionDifficulty.easy,
    goal: ActiveTimeGoal(targetDuration: target),
    rewardCoins: 70,
    status: status,
  );
}
