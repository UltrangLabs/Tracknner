import '../constants/mission_blueprints.dart';
import '../entities/mission_difficulty.dart';

/// Dificultad de la misión según el nivel de la mascota del usuario.
MissionDifficulty missionDifficultyForPetLevel(int petLevel) {
  if (petLevel >= kMissionDifficultyPetLevels.hardFrom) {
    return MissionDifficulty.hard;
  }

  if (petLevel >= kMissionDifficultyPetLevels.mediumFrom) {
    return MissionDifficulty.medium;
  }

  return MissionDifficulty.easy;
}
