import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../../core/presentation/controllers/base_controller.dart';
import '../../application/use_cases/get_run_history_use_case.dart';
import '../../domain/entities/run_record.dart';

/// Las carreras que empezaron hoy, en hora local, de la más reciente a la
/// más antigua.
class TodayRunsController extends BaseController<List<RunRecord>> {
  final ExecuteGetRunHistoryUseCase _getRunHistory;
  final GetCurrentTime _getCurrentTime;

  TodayRunsController({
    required this._getRunHistory,
    required this._getCurrentTime,
    super.errorLogger,
  });

  Duration get totalActiveDuration => (data ?? const []).fold(
    Duration.zero,
    (total, run) => total + run.activeDuration,
  );

  Future<void> load() {
    return executeUseCase(() async {
      final List<RunRecord> runs = await _getRunHistory(const NoParams());
      final DateTime today = _getCurrentTime().toLocal();

      setData(runs.where((run) => _isSameDay(run.startedAt, today)).toList());
    });
  }

  bool _isSameDay(DateTime startedAt, DateTime today) {
    final DateTime localStart = startedAt.toLocal();

    return localStart.year == today.year &&
        localStart.month == today.month &&
        localStart.day == today.day;
  }
}
