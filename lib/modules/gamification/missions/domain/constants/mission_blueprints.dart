import '../entities/mission_difficulty.dart';
import '../entities/mission_goal.dart';

/// Meta y monedas de una misión según su dificultad.
typedef MissionBlueprint = ({MissionGoal goal, int rewardCoins});

/// Niveles de la mascota desde los que sube la dificultad, alineados con sus
/// etapas de `.docs/economy-work.md` (Joven desde el 5, Adulto desde el 15).
const kMissionDifficultyPetLevels = (mediumFrom: 5, hardFrom: 15);

/// Valores de `.docs/economy-work.md` para cada dificultad.
MissionBlueprint missionBlueprintFor(MissionDifficulty difficulty) {
  return switch (difficulty) {
    MissionDifficulty.easy => (
      goal: const ActiveTimeGoal(targetDuration: Duration(minutes: 15)),
      rewardCoins: 70,
    ),
    MissionDifficulty.medium => (
      goal: const ActiveTimeGoal(targetDuration: Duration(minutes: 25)),
      rewardCoins: 100,
    ),
    MissionDifficulty.hard => (
      goal: const ActiveTimeGoal(targetDuration: Duration(minutes: 40)),
      rewardCoins: 140,
    ),
  };
}
