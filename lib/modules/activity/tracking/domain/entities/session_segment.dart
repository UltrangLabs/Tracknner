/// Tipo de tramo de la línea de tiempo de una carrera. Nuevos tipos
/// (descanso, auto-pausa…) se agregan aquí sin cambiar los existentes.
enum SegmentType { active, pause }

/// Tramo de la línea de tiempo de una carrera. Un tramo sin [endedAt] está
/// abierto: es el tramo en curso.
class SessionSegment {
  final SegmentType type;
  final DateTime startedAt;
  final DateTime? endedAt;

  const SessionSegment({
    required this.type,
    required this.startedAt,
    this.endedAt,
  });

  bool get isOpen => endedAt == null;

  SessionSegment closeAt(DateTime endedAt) {
    return SessionSegment(type: type, startedAt: startedAt, endedAt: endedAt);
  }

  /// Duración del tramo; si está abierto, hasta [now].
  Duration durationUntil(DateTime now) {
    return (endedAt ?? now).toUtc().difference(startedAt.toUtc());
  }
}
