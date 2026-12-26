import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/presentation/controllers/base_controller.dart';
import '../../application/use_cases/get_run_history_use_case.dart';
import '../../domain/entities/run_record.dart';

class RunHistoryController extends BaseController<List<RunRecord>> {
  final ExecuteGetRunHistoryUseCase _getRunHistory;

  RunHistoryController({required this._getRunHistory, super.errorLogger});

  /// Mientras carga de nuevo (p. ej. tras una carrera nueva) sigue mostrando
  /// la lista anterior.
  Future<void> load() {
    return executeUseCase(() async {
      setData(await _getRunHistory(const NoParams()));
    });
  }

  Future<void> retry() => load();
}
