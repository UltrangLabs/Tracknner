import '../../../../../core/domain/types/app_uuid.dart';
import 'daily_mission_status.dart';
import 'mission_attempt.dart';
import 'mission_difficulty.dart';
import 'mission_goal.dart';

/// La misión de un usuario para un día local (`YYYY-MM-DD`).
class DailyMission {
  final AppUuid id;
  final AppUuid userId;
  final String assignedDate;
  final MissionDifficulty difficulty;
  final MissionGoal goal;
  final int rewardCoins;
  final DailyMissionStatus status;

  const DailyMission({
    required this.id,
    required this.userId,
    required this.assignedDate,
    required this.difficulty,
    required this.goal,
    required this.rewardCoins,
    required this.status,
  });

  bool get isCompleted => status == DailyMissionStatus.completed;

  bool isAccomplishedBy(MissionAttempt attempt) {
    return goal.isAccomplishedBy(attempt);
  }
}
