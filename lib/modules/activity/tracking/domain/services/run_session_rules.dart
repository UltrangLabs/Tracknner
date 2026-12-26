import '../../../../../core/domain/errors/custom_error.dart';
import '../entities/active_run_session.dart';
import '../entities/run_session_state.dart';
import '../entities/session_segment.dart';

const String _errorPath = 'modules.activity.tracking.run_session_rules';

/// Línea de tiempo de una carrera que empieza en [startedAt].
List<SessionSegment> startTimeline(DateTime startedAt) {
  return [SessionSegment(type: SegmentType.active, startedAt: startedAt)];
}

/// Pausa la carrera en [pausedAt]: cierra el tramo activo y abre una pausa.
ActiveRunSession pauseRunSession({
  required ActiveRunSession session,
  required DateTime pausedAt,
}) {
  _validateCanPause(session.state);

  return _switchSegment(
    session: session,
    type: SegmentType.pause,
    at: pausedAt,
    field: 'pausedAt',
  );
}

/// Reanuda la carrera en [resumedAt]: cierra la pausa y abre un tramo activo.
ActiveRunSession resumeRunSession({
  required ActiveRunSession session,
  required DateTime resumedAt,
}) {
  _validateCanResume(session.state);

  return _switchSegment(
    session: session,
    type: SegmentType.active,
    at: resumedAt,
    field: 'resumedAt',
  );
}

/// Línea de tiempo final de la carrera: cierra el tramo en curso en
/// [endedAt].
List<SessionSegment> closeTimeline({
  required ActiveRunSession session,
  required DateTime endedAt,
}) {
  _validateNotBeforeCurrentSegment(
    session: session,
    at: endedAt,
    field: 'endedAt',
  );

  return [
    ...session.segments.take(session.segments.length - 1),
    session.currentSegment.closeAt(endedAt),
  ];
}

/// Valida que la hora en que el corredor tocó una acción ([at]) no sea
/// futura. La hora se captura al tocar el botón para que, si el guardado
/// falla y el corredor reintenta, la acción conserve su hora original.
void validateNotInFuture({
  required DateTime at,
  required DateTime now,
  required String field,
}) {
  if (at.isAfter(now)) {
    throw CustomError.badRequest(
      payload: [(message: 'La hora no puede ser futura', path: field)],
      path: _errorPath,
    );
  }
}

/// Tiempo activo de la carrera: la suma de los tramos activos, sin pausas.
/// Un tramo abierto cuenta hasta [now].
Duration calculateActiveDuration({
  required List<SessionSegment> segments,
  required DateTime now,
}) {
  return segments
      .where((segment) => segment.type == SegmentType.active)
      .fold(
        Duration.zero,
        (total, segment) => total + segment.durationUntil(now),
      );
}

ActiveRunSession _switchSegment({
  required ActiveRunSession session,
  required SegmentType type,
  required DateTime at,
  required String field,
}) {
  _validateNotBeforeCurrentSegment(session: session, at: at, field: field);

  return ActiveRunSession(
    id: session.id,
    userId: session.userId,
    segments: [
      ...session.segments.take(session.segments.length - 1),
      session.currentSegment.closeAt(at),
      SessionSegment(type: type, startedAt: at),
    ],
  );
}

void _validateCanPause(RunSessionState state) {
  switch (state) {
    case RunningState():
      return;
    case PausedState():
      throw CustomError.conflict(
        message: 'La carrera ya está pausada',
        path: _errorPath,
      );
  }
}

void _validateCanResume(RunSessionState state) {
  switch (state) {
    case PausedState():
      return;
    case RunningState():
      throw CustomError.conflict(
        message: 'La carrera no está pausada',
        path: _errorPath,
      );
  }
}

void _validateNotBeforeCurrentSegment({
  required ActiveRunSession session,
  required DateTime at,
  required String field,
}) {
  if (at.isBefore(session.currentSegment.startedAt)) {
    throw CustomError.badRequest(
      payload: [
        (
          message: 'La hora no puede ser anterior al tramo en curso',
          path: field,
        ),
      ],
      path: _errorPath,
    );
  }
}
