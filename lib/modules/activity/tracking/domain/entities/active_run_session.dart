import '../../../../../core/domain/types/app_uuid.dart';
import 'run_session_state.dart';
import 'session_segment.dart';

/// Carrera en curso, representada como una línea de tiempo de tramos. El
/// último tramo está abierto y define el estado de la carrera.
class ActiveRunSession {
  final AppUuid id;
  final AppUuid userId;
  final List<SessionSegment> segments;

  const ActiveRunSession({
    required this.id,
    required this.userId,
    required this.segments,
  });

  DateTime get startedAt => segments.first.startedAt;

  SessionSegment get currentSegment => segments.last;

  RunSessionState get state {
    return switch (currentSegment.type) {
      SegmentType.active => RunningState(currentSegment),
      SegmentType.pause => PausedState(currentSegment),
    };
  }
}
