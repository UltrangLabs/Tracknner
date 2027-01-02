import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/repositories/query_run_session_repository.dart';

typedef ExecuteGetActiveRunSessionUseCase = Future<ActiveRunSession?> Function(
  NoParams params,
);

/// La carrera en curso, para recuperarla al abrir la app; `null` si no hay.
class GetActiveRunSessionUseCase
    implements UseCaseStructure<ActiveRunSession?, NoParams> {
  final QueryRunSessionRepository _queryRepository;

  GetActiveRunSessionUseCase({required this._queryRepository});

  @override
  Future<ActiveRunSession?> execute(NoParams params) {
    return _queryRepository.queryActiveSession();
  }
}
