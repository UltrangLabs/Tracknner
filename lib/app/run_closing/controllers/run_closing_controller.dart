import '../../../core/domain/types/app_uuid.dart';
import '../../../core/presentation/controllers/base_controller.dart';
import '../run_closing_coordinator.dart';
import '../run_closing_result.dart';

/// Cierra una carrera al abrir su resumen. Reintentar es seguro: la carrera
/// se paga una sola vez.
class RunClosingController extends BaseController<RunClosingResult> {
  final RunClosingCoordinator _coordinator;

  String? _sessionId;

  RunClosingController({required this._coordinator, super.errorLogger});

  Future<void> load(String sessionId) {
    _sessionId = sessionId;
    return _close(sessionId);
  }

  Future<void> retry() async {
    final String? sessionId = _sessionId;

    if (sessionId != null) {
      await _close(sessionId);
    }
  }

  Future<void> _close(String sessionId) {
    return executeUseCase(
      () async => setData(await _coordinator.closeRun(AppUuid(sessionId))),
    );
  }

  /// Mensaje seguro para el usuario cuando el cierre falló.
  String? get failureMessage =>
      errorMessage ?? validationErrors.values.firstOrNull;
}
