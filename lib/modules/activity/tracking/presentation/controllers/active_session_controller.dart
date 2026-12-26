import '../../../../../core/domain/types/unknown_type.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../../core/presentation/controllers/base_controller.dart';
import '../../application/use_cases/finish_run_session_use_case.dart';
import '../../application/use_cases/get_active_run_session_use_case.dart';
import '../../application/use_cases/pause_run_session_use_case.dart';
import '../../application/use_cases/resume_run_session_use_case.dart';
import '../../domain/dtos/in/run_session_action_dto.dart';
import '../../domain/entities/active_run_session.dart';
import '../../domain/entities/run_session.dart';
import '../../domain/services/run_session_rules.dart';
import '../notifications/run_notifier.dart';

sealed class SessionView {
  const SessionView();
}

final class ActiveView extends SessionView {
  final ActiveRunSession session;

  const ActiveView(this.session);
}

final class FinishedView extends SessionView {
  final RunSession run;

  const FinishedView(this.run);
}

typedef _SessionAction = Future<ActiveRunSession> Function(Unknown rawData);

class ActiveSessionController extends BaseController<SessionView> {
  final ExecuteGetActiveRunSessionUseCase _getActiveRunSession;
  final ExecutePauseRunSessionUseCase _pauseRunSession;
  final ExecuteResumeRunSessionUseCase _resumeRunSession;
  final ExecuteFinishRunSessionUseCase _finishRunSession;
  final GetCurrentTime _getCurrentTime;
  final RunNotifier _runNotifier;

  bool _hasLoaded = false;
  bool _isLocked = false;
  Future<void> Function()? _pendingAction;

  ActiveSessionController({
    required this._getActiveRunSession,
    required this._pauseRunSession,
    required this._resumeRunSession,
    required this._finishRunSession,
    required this._getCurrentTime,
    required this._runNotifier,
    super.errorLogger,
  });

  bool get isLocked => _isLocked;

  bool get hasNoActiveRun => _hasLoaded && data == null && !isLoading;

  Future<void> load() {
    _pendingAction = load;

    return executeUseCase(() async {
      final ActiveRunSession? session = await _getActiveRunSession(
        const NoParams(),
      );
      _hasLoaded = true;
      _showSession(session);
      if (session != null) {
        await _runNotifier.show(session);
      }
    });
  }

  Future<void> pause() => _runAction(_pauseRunSession);

  Future<void> resume() => _runAction(_resumeRunSession);

  Future<void> finish() {
    if (_isLocked) {
      return Future.value();
    }

    final DateTime tappedAt = _getCurrentTime();
    _pendingAction = () => _finish(tappedAt);

    return _pendingAction!();
  }

  Future<void> retry() => _pendingAction?.call() ?? Future.value();

  Duration activeDurationNow() {
    return switch (data) {
      ActiveView(:final session) => calculateActiveDuration(
        segments: session.segments,
        now: _getCurrentTime(),
      ),
      FinishedView(:final run) => run.duration,
      null => Duration.zero,
    };
  }

  void lock() {
    _isLocked = true;
    notifyListeners();
  }

  void unlock() {
    _isLocked = false;
    notifyListeners();
  }

  Future<void> _runAction(_SessionAction action) {
    if (_isLocked) {
      return Future.value();
    }

    final DateTime tappedAt = _getCurrentTime();
    _pendingAction = () => _saveAndShow(action: action, tappedAt: tappedAt);

    return _pendingAction!();
  }

  Future<void> _saveAndShow({
    required _SessionAction action,
    required DateTime tappedAt,
  }) {
    return executeUseCase(() async {
      final ActiveRunSession saved = await action(_tappedAtData(tappedAt));
      setData(ActiveView(saved));
      await _runNotifier.show(saved);
    });
  }

  Future<void> _finish(DateTime tappedAt) {
    return executeUseCase(() async {
      final RunSession run = await _finishRunSession(_tappedAtData(tappedAt));
      setData(FinishedView(run));
      await _runNotifier.clear();
    });
  }

  void _showSession(ActiveRunSession? session) {
    if (session == null) {
      setLoading(isLoading: false);
      return;
    }

    setData(ActiveView(session));
  }

  Unknown _tappedAtData(DateTime tappedAt) {
    return {RunSessionActionDto.tappedAtKey: tappedAt};
  }
}
