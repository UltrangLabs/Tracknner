import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../../core/presentation/controllers/base_controller.dart';
import '../../../../../shared/utils/format_elapsed.dart';
import '../../application/use_cases/get_latest_run_use_case.dart';
import '../../domain/entities/run_record.dart';
import '../constants/history_constants.dart';
import '../utils/format_time_ago.dart';

class LastRunController extends BaseController<RunRecord?> {
  final ExecuteGetLatestRunUseCase _getLatestRun;
  final GetCurrentTime _getCurrentTime;

  LastRunController({
    required this._getLatestRun,
    required this._getCurrentTime,
    super.errorLogger,
  });

  /// «Última carrera: 25:00 · hace 2 h»; `null` si no hay carreras.
  String? get summaryLine {
    final RunRecord? run = data;
    if (run == null) {
      return null;
    }

    return lastRunLineFor(
      elapsed: formatElapsed(run.activeDuration),
      timeAgo: formatTimeAgo(since: run.endedAt, now: _getCurrentTime()),
    );
  }

  Future<void> load() {
    return executeUseCase(() async {
      setData(await _getLatestRun(const NoParams()));
    });
  }
}
