import 'session_segment.dart';

/// Estado de una carrera en curso. Cada estado nuevo (descanso, auto-pausa…)
/// es una subclase más, y los `switch` exhaustivos obligan a manejarlo.
sealed class RunSessionState {
  /// Tramo abierto que define el estado.
  final SessionSegment segment;

  const RunSessionState(this.segment);

  DateTime get since => segment.startedAt;
}

final class RunningState extends RunSessionState {
  const RunningState(super.segment);
}

final class PausedState extends RunSessionState {
  const PausedState(super.segment);
}
