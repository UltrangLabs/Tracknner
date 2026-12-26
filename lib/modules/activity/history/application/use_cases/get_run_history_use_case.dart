import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../domain/entities/run_record.dart';
import '../../domain/repositories/query_run_history_repository.dart';

typedef ExecuteGetRunHistoryUseCase = Future<List<RunRecord>> Function(
  NoParams params,
);

/// Las carreras guardadas, de la más reciente a la más antigua.
class GetRunHistoryUseCase
    implements UseCaseStructure<List<RunRecord>, NoParams> {
  final QueryRunHistoryRepository _queryRepository;

  GetRunHistoryUseCase({required this._queryRepository});

  @override
  Future<List<RunRecord>> execute(NoParams params) {
    return _queryRepository.queryRunHistory();
  }
}
