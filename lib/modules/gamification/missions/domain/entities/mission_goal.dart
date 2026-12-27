import 'mission_attempt.dart';

/// Lo que hay que cumplir en una misión.
///
/// Con el GPS (#37) se suma una meta de distancia sin tocar los casos de uso.
sealed class MissionGoal {
  const MissionGoal();

  bool isAccomplishedBy(MissionAttempt attempt);
}

final class ActiveTimeGoal extends MissionGoal {
  final Duration targetDuration;

  const ActiveTimeGoal({required this.targetDuration});

  @override
  bool isAccomplishedBy(MissionAttempt attempt) {
    return attempt.activeDuration >= targetDuration;
  }
}
