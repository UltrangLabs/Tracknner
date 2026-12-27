import '../constants/mission_blueprints.dart';
import '../entities/daily_mission.dart';
import '../entities/daily_mission_status.dart';
import '../entities/mission_difficulty.dart';
import '../services/mission_difficulty_policy.dart';
import 'daily_mission_factory.dart';

/// Crea una misión pendiente cuya dificultad sube con el nivel de la mascota.
class PetLevelDailyMissionFactory implements DailyMissionFactory {
  const PetLevelDailyMissionFactory();

  @override
  DailyMission create(MissionCreationContext context) {
    final MissionDifficulty difficulty = missionDifficultyForPetLevel(
      context.petLevel,
    );
    final MissionBlueprint blueprint = missionBlueprintFor(difficulty);

    return DailyMission(
      id: context.missionId,
      userId: context.userId,
      assignedDate: context.assignedDate,
      difficulty: difficulty,
      goal: blueprint.goal,
      rewardCoins: blueprint.rewardCoins,
      status: DailyMissionStatus.pending,
    );
  }
}
