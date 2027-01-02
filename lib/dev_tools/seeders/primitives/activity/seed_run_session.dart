import '../../../../core/di/injection_container.dart';
import '../../../../core/domain/errors/error_logger.dart';
import '../../../../core/infrastructure/adapters/uuid_adapter.dart';
import '../../../../core/infrastructure/database/interfaces/local_db_client.dart';
import '../../../../modules/activity/activity_module.dart';
import '../../../../modules/activity/tracking/infrastructure/mappers/run_session_mapper.dart';
import '../../../../modules/pet/pet_module.dart';
import '../../../../modules/profile/profile_module.dart';

const String _runningSessionTable = 'RunningSession';
const String _segmentTable = 'RunSessionSegment';
const int _halves = 2;

/// Guarda una carrera ya finalizada con el mismo formato que una real. Con
/// [pausedDuration], corre la mitad del tiempo, pausa y corre el resto. Con
/// [pet], la carrera queda acompañada por esa mascota.
Future<RunSession> seedDevRunSession({
  required User owner,
  required DateTime startedAt,
  required Duration activeDuration,
  Duration pausedDuration = Duration.zero,
  int earnedCoins = 0,
  Pet? pet,
}) async {
  final RunSession run = _buildRun(
    owner: owner,
    startedAt: startedAt.toUtc(),
    activeDuration: activeDuration,
    pausedDuration: pausedDuration,
  );
  final mapper = RunSessionMapperImpl(errorLogger: sl<ErrorLogger>());

  await sl<LocalDbClient>().transaction((txn) async {
    await txn.insert(_runningSessionTable, {
      ...mapper.fromRunSessionToDb(run),
      'earnedCoins': earnedCoins,
      'petId': pet?.id.value,
      'isAccompaniedByPet': pet == null ? 0 : 1,
    });
    for (final row in mapper.fromSegmentsToDb(
      sessionId: run.id,
      segments: run.segments,
    )) {
      await txn.insert(_segmentTable, row);
    }
  });

  return run;
}

RunSession _buildRun({
  required User owner,
  required DateTime startedAt,
  required Duration activeDuration,
  required Duration pausedDuration,
}) {
  ActiveRunSession session = ActiveRunSession(
    id: generateUuidV4(),
    userId: owner.id,
    segments: startTimeline(startedAt),
  );

  if (pausedDuration > Duration.zero) {
    final DateTime pausedAt = startedAt.add(activeDuration ~/ _halves);
    session = resumeRunSession(
      session: pauseRunSession(session: session, pausedAt: pausedAt),
      resumedAt: pausedAt.add(pausedDuration),
    );
  }

  final DateTime endedAt = startedAt.add(activeDuration + pausedDuration);
  final segments = closeTimeline(session: session, endedAt: endedAt);

  return RunSession(
    id: session.id,
    userId: owner.id,
    startedAt: startedAt,
    endedAt: endedAt,
    duration: calculateActiveDuration(segments: segments, now: endedAt),
    segments: segments,
  );
}
