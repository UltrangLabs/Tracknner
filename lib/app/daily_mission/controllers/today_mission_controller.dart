import '../../../core/presentation/controllers/base_controller.dart';
import '../../../modules/gamification/gamification_module.dart';
import '../../../modules/pet/pet_module.dart';
import '../../run_companion/services/user_pet_loader.dart';

/// La misión de hoy, según el nivel de la mascota del usuario. Sin usuario,
/// `data` queda en `null`.
class TodayMissionController extends BaseController<DailyMission> {
  final UserPetLoader _userPetLoader;
  final ExecuteGetDailyMissionUseCase _getDailyMissionAction;

  TodayMissionController({
    required this._userPetLoader,
    required this._getDailyMissionAction,
    super.errorLogger,
  });

  Future<void> load() {
    return executeUseCase(_loadMission);
  }

  Future<void> _loadMission() async {
    final Pet? pet = await _userPetLoader.load();

    if (pet == null) {
      setLoading(isLoading: false);
      return;
    }

    setData(
      await _getDailyMissionAction({
        GetDailyMissionDto.userIdKey: pet.userId.value,
        GetDailyMissionDto.petLevelKey: pet.level,
      }),
    );
  }
}
