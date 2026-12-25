import '../constants/progression_rules_values.dart';
import '../entities/pet_progress.dart';

/// XP necesaria para pasar de [level] a `level + 1`: `100 + (N - 1) × 50`.
int requiredExperienceFor(int level) =>
    kProgressionRules.baseXpRequirement +
    (level - 1) * kProgressionRules.xpIncrementPerLevel;

bool isMaxLevel(int level) => level >= kProgressionRules.maxLevel;

/// Suma [gainedExperience] y sube todos los niveles que alcance, conservando
/// el remanente. En el nivel máximo la XP queda en 0.
PetProgress applyExperience({
  required int level,
  required int experience,
  required int gainedExperience,
}) {
  var currentLevel = level;
  var currentExperience = experience + gainedExperience;

  while (!isMaxLevel(currentLevel) &&
      currentExperience >= requiredExperienceFor(currentLevel)) {
    currentExperience -= requiredExperienceFor(currentLevel);
    currentLevel++;
  }

  return (
    level: currentLevel,
    experience: isMaxLevel(currentLevel) ? 0 : currentExperience,
    levelsGained: currentLevel - level,
  );
}
