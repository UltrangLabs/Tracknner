import '../../../../../core/domain/errors/custom_error.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/repositories/query_run_session_repository.dart';

const String _errorPath = 'modules.activity.tracking.active_session_finder';

/// La carrera en curso, o un 404 si no hay ninguna.
Future<ActiveRunSession> findActiveSessionOrThrow(
  QueryRunSessionRepository queryRepository,
) async {
  final ActiveRunSession? session = await queryRepository.queryActiveSession();

  if (session == null) {
    throw CustomError.notFound(
      message: 'No hay una carrera en curso',
      path: _errorPath,
    );
  }

  return session;
}
