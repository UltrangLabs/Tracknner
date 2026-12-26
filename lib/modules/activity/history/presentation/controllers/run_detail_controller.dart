import '../../../../../core/presentation/controllers/base_controller.dart';
import '../../application/use_cases/get_run_detail_use_case.dart';
import '../../domain/dtos/in/get_run_detail_dto.dart';
import '../../domain/entities/run_record.dart';

class RunDetailController extends BaseController<RunRecord> {
  final ExecuteGetRunDetailUseCase _getRunDetail;

  String? _sessionId;

  RunDetailController({required this._getRunDetail, super.errorLogger});

  /// El mensaje para el usuario, también cuando el id de la ruta es inválido
  /// (un error de validación no llena `errorMessage`).
  String? get failureMessage =>
      errorMessage ?? validationErrors.values.firstOrNull;

  Future<void> load(String sessionId) {
    _sessionId = sessionId;

    return executeUseCase(() async {
      setData(await _getRunDetail({GetRunDetailDto.sessionIdKey: sessionId}));
    });
  }

  Future<void> retry() {
    final String? sessionId = _sessionId;

    return sessionId == null ? Future.value() : load(sessionId);
  }
}
