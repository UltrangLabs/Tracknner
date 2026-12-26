import '../../core/domain/errors/error_logger.dart';
import '../../modules/activity/activity_module.dart';
import '../../modules/pet/pet_module.dart';
import '../run_companion/services/user_pet_loader.dart';

/// Lo que pasa después de terminar una carrera y que cruza módulos: anota la
/// mascota que corrió con el usuario. #43 suma aquí las monedas y la XP.
///
/// Nunca lanza: la carrera ya quedó guardada, así que un fallo solo se
/// registra en el log y la carrera queda sin mascota.
class RunClosingCoordinator {
  final UserPetLoader _userPetLoader;
  final ExecuteRecordRunPetUseCase _recordRunPetAction;
  final ErrorLogger _errorLogger;

  RunClosingCoordinator({
    required this._userPetLoader,
    required this._recordRunPetAction,
    required this._errorLogger,
  });

  Future<void> completeRun(RunSession run) async {
    try {
      final Pet? pet = await _userPetLoader.load();
      if (pet == null) {
        return;
      }

      await _recordRunPetAction({
        RecordRunPetDto.sessionIdKey: run.id.value,
        RecordRunPetDto.petIdKey: pet.id.value,
      });
    } catch (error, stackTrace) {
      _errorLogger.record(error, stackTrace, source: ErrorSource.runClosing);
    }
  }
}
