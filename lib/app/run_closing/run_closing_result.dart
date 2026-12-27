import '../../modules/gamification/gamification_module.dart';
import '../../modules/pet/pet_module.dart';

/// Lo que muestra el resumen de una carrera ya cerrada.
class RunClosingResult {
  final RunReward reward;
  final DailyMission mission;
  final Duration activeDuration;
  final Pet pet;

  const RunClosingResult({
    required this.reward,
    required this.mission,
    required this.activeDuration,
    required this.pet,
  });
}
