import '../../core/domain/database/run_in_transaction.dart';
import '../../core/domain/errors/custom_error.dart';
import '../../core/domain/errors/error_logger.dart';
import '../../core/domain/types/app_uuid.dart';
import '../../modules/activity/activity_module.dart';
import '../../modules/gamification/gamification_module.dart';
import '../../modules/pet/pet_module.dart';
import '../run_companion/services/user_pet_loader.dart';
import 'run_closing_result.dart';

const String _errorPath = 'app.run_closing.run_closing_coordinator';

/// Cierra una carrera ya guardada cruzando módulos: anota la mascota, paga
/// las monedas y la misión (`gamification`) y guarda las monedas en la
/// carrera (`activity`), todo en una sola transacción.
///
/// Se puede repetir sin pagar dos veces: la recompensa es una por carrera,
/// así que abrir el resumen de una carrera ya cerrada solo la vuelve a leer.
class RunClosingCoordinator {
  final UserPetLoader _userPetLoader;
  final ExecuteGetRunDetailUseCase _getRunDetailAction;
  final ExecuteRecordRunPetUseCase _recordRunPetAction;
  final ExecuteCloseRunRewardsUseCase _closeRunRewardsAction;
  final ExecuteRecordEarnedCoinsUseCase _recordEarnedCoinsAction;
  final ExecuteGetDailyMissionUseCase _getDailyMissionAction;
  final RunInTransaction _runInTransaction;
  final ErrorLogger _errorLogger;

  RunClosingCoordinator({
    required this._userPetLoader,
    required this._getRunDetailAction,
    required this._recordRunPetAction,
    required this._closeRunRewardsAction,
    required this._recordEarnedCoinsAction,
    required this._getDailyMissionAction,
    required this._runInTransaction,
    required this._errorLogger,
  });

  /// Cierra la carrera [sessionId] y devuelve lo que muestra su resumen.
  /// Si un paso falla no queda nada a medias, y el error llega a quien llama.
  Future<RunClosingResult> closeRun(AppUuid sessionId) async {
    final Pet pet = await _loadPet();
    final RunRecord run = await _getRunDetailAction({
      GetRunDetailDto.sessionIdKey: sessionId.value,
    });

    final RunReward reward = await _runInTransaction(() async {
      if (run.petId == null) {
        await _recordRunPetAction({
          RecordRunPetDto.sessionIdKey: sessionId.value,
          RecordRunPetDto.petIdKey: pet.id.value,
        });
      }

      final RunReward reward = await _closeRunRewardsAction({
        CloseRunRewardsDto.userIdKey: pet.userId.value,
        CloseRunRewardsDto.sessionIdKey: sessionId.value,
        CloseRunRewardsDto.activeDurationSecondsKey:
            run.activeDuration.inSeconds,
        CloseRunRewardsDto.petLevelKey: pet.level,
      });

      await _recordEarnedCoinsAction({
        RecordEarnedCoinsDto.sessionIdKey: sessionId.value,
        RecordEarnedCoinsDto.earnedCoinsKey: reward.breakdown.grantedCoins,
      });

      return reward;
    });

    final DailyMission mission = await _getDailyMissionAction({
      GetDailyMissionDto.userIdKey: pet.userId.value,
      GetDailyMissionDto.petLevelKey: pet.level,
    });

    return RunClosingResult(
      reward: reward,
      mission: mission,
      activeDuration: run.activeDuration,
      pet: pet,
    );
  }

  /// Cierra la carrera en segundo plano, sin mostrar nada: un fallo solo se
  /// registra en el log y la carrera se puede cerrar después abriendo su
  /// resumen.
  Future<void> completeRun(RunSession run) async {
    try {
      await closeRun(run.id);
    } catch (error, stackTrace) {
      _errorLogger.record(error, stackTrace, source: ErrorSource.runClosing);
    }
  }

  Future<Pet> _loadPet() async {
    final Pet? pet = await _userPetLoader.load();

    if (pet == null) {
      throw CustomError.notFound(
        message: 'No encontramos tu cuenta',
        path: _errorPath,
      );
    }

    return pet;
  }
}
