import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../domain/entities/run_record.dart';
import '../../domain/repositories/query_run_history_repository.dart';

typedef ExecuteGetLatestRunUseCase = Future<RunRecord?> Function(
  NoParams params,
);

/// La carrera guardada más reciente; `null` si aún no hay ninguna.
class GetLatestRunUseCase implements UseCaseStructure<RunRecord?, NoParams> {
  final QueryRunHistoryRepository _queryRepository;

  GetLatestRunUseCase({required this._queryRepository});

  @override
  Future<RunRecord?> execute(NoParams params) {
    return _queryRepository.queryLatestRun();
  }
}
