import '../../../../../core/domain/types/app_uuid.dart';
import 'session_segment.dart';

/// Carrera finalizada. [duration] es el tiempo activo, sin pausas, y
/// [segments] es su línea de tiempo con todos los tramos cerrados.
class RunSession {
  final AppUuid id;
  final AppUuid userId;
  final DateTime startedAt;
  final DateTime endedAt;
  final Duration duration;
  final List<SessionSegment> segments;

  const RunSession({
    required this.id,
    required this.userId,
    required this.startedAt,
    required this.endedAt,
    required this.duration,
    required this.segments,
  });

  int get durationInSeconds => duration.inSeconds;

  int get durationInMilliseconds => duration.inMilliseconds;
}
