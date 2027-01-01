import '../../../core/domain/types/app_uuid.dart';
import '../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../core/presentation/controllers/base_controller.dart';
import '../../../modules/gamification/gamification_module.dart';
import '../../../modules/pet/pet_module.dart';
import '../../../modules/profile/profile_module.dart';

typedef HomeData = ({User user, Pet pet, DailyMission mission});

/// Junta los datos del inicio desde `profile`, `pet` y `gamification`.
class HomeController extends BaseController<HomeData> {
  final ExecuteGetUserAlreadyHaveAnAccountUseCase _getUserAction;
  final ExecuteEnsureUserPetUseCase _ensureUserPetAction;
  final ExecuteGetDailyMissionUseCase _getDailyMissionAction;

  bool _hasCheckedAccount = false;

  HomeController({
    required this._getUserAction,
    required this._ensureUserPetAction,
    required this._getDailyMissionAction,
  });

  bool get hasCheckedAccount => _hasCheckedAccount;

  Future<void> load() async {
    return executeUseCase(_loadHomeData);
  }

  /// Vuelve a leer usuario, mascota y misión sin pasar por la pantalla de
  /// carga, para no destruir lo que está abierto, como la celebración de
  /// subida de nivel. Si falla, recarga con [load], que muestra y registra
  /// el error.
  Future<void> refresh() async {
    try {
      final User? user = await _getUserAction(const NoParams());

      if (user == null) {
        await load();
        return;
      }

      setData(await _buildHomeData(user));
    } catch (_) {
      await load();
    }
  }

  Future<void> _loadHomeData() async {
    final user = await _getUserAction(const NoParams());
    _hasCheckedAccount = true;

    if (user == null) {
      setLoading(isLoading: false);
      return;
    }

    setData(await _buildHomeData(user));
  }

  Future<HomeData> _buildHomeData(User user) async {
    final pet = await _loadPet(user.id);
    final mission = await _getDailyMissionAction({
      GetDailyMissionDto.userIdKey: user.id.value,
      GetDailyMissionDto.petLevelKey: pet.level,
    });

    return (user: user, pet: pet, mission: mission);
  }

  Future<Pet> _loadPet(AppUuid userId) {
    final PetOption fallbackPet = kAvailablePets.first;

    return _ensureUserPetAction({
      EnsureUserPetDto.userIdKey: userId.value,
      EnsureUserPetDto.nameKey: fallbackPet.name,
      EnsureUserPetDto.breedKey: fallbackPet.breed,
      EnsureUserPetDto.imageAssetNameKey: fallbackPet.imagePath,
    });
  }
}
