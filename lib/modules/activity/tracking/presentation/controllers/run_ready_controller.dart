import 'dart:async';

import '../../../../../core/domain/errors/custom_error.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/infrastructure/adapters/clock_adapter.dart';
import '../../../../../core/presentation/controllers/base_controller.dart';
import '../../../../profile/profile_module.dart';
import '../../application/use_cases/get_active_run_session_use_case.dart';
import '../../application/use_cases/start_run_session_use_case.dart';
import '../../domain/dtos/in/start_run_session_dto.dart';
import '../../domain/entities/active_run_session.dart';
import '../notifications/run_notifier.dart';

const String _errorPath = 'modules.activity.tracking.run_ready_controller';

class RunReadyController extends BaseController<ActiveRunSession?> {
  final ExecuteGetActiveRunSessionUseCase _getActiveRunSession;
  final ExecuteStartRunSessionUseCase _startRunSession;
  final ExecuteGetUserAlreadyHaveAnAccountUseCase _getUser;
  final GetCurrentTime _getCurrentTime;
  final RunNotifier _runNotifier;

  Future<void> Function()? _pendingAction;

  RunReadyController({
    required this._getActiveRunSession,
    required this._startRunSession,
    required this._getUser,
    required this._getCurrentTime,
    required this._runNotifier,
    super.errorLogger,
  });

  Future<void> loadActiveSession() {
    _pendingAction = loadActiveSession;

    return executeUseCase(() async {
      setData(await _getActiveRunSession(const NoParams()));
    });
  }

  Future<void> start() {
    final DateTime startedAt = _getCurrentTime();
    _pendingAction = () => _start(startedAt);

    return _pendingAction!();
  }

  Future<void> retry() => _pendingAction?.call() ?? Future.value();

  /// La pantalla ya entró a la carrera: al volver, la pestaña queda lista.
  void clearRunInProgress() {
    _pendingAction = null;
    setData(null);
  }

  Future<void> _start(DateTime startedAt) {
    return executeUseCase(() async {
      final AppUuid userId = await _findUserId();
      final ActiveRunSession session = await _startRunSession({
        StartRunSessionDto.userIdKey: userId.value,
        StartRunSessionDto.startedAtKey: startedAt,
      });
      setData(session);
      // Sin await: el diálogo del permiso no debe frenar la navegación.
      unawaited(_runNotifier.showAfterAskingPermission(session));
    });
  }

  Future<AppUuid> _findUserId() async {
    final User? user = await _getUser(const NoParams());

    if (user == null) {
      throw CustomError.notFound(
        message: 'No encontramos tu cuenta',
        path: _errorPath,
      );
    }

    return user.id;
  }
}
