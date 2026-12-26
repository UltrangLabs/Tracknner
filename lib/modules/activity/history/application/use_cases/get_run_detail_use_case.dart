import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../domain/dtos/in/get_run_detail_dto.dart';
import '../../domain/entities/run_record.dart';
import '../../domain/repositories/query_run_history_repository.dart';
import '../dtos/in/get_run_detail_dto.dart';

typedef ExecuteGetRunDetailUseCase = Future<RunRecord> Function(
  Unknown rawData,
);

/// Una carrera guardada por su id.
class GetRunDetailUseCase implements UseCaseStructure<RunRecord, Unknown> {
  final QueryRunHistoryRepository _queryRepository;
  final ValidatorGetRunDetailDto _validator;

  GetRunDetailUseCase({
    required this._queryRepository,
    required this._validator,
  });

  @override
  Future<RunRecord> execute(Unknown rawData) async {
    final GetRunDetailDto dto = GetRunDetailDtoImpl.create(
      rawData: rawData,
      validator: _validator,
    );

    return _queryRepository.queryRunById(dto.sessionId);
  }
}
