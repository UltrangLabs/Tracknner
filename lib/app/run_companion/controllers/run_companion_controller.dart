import '../../../core/domain/types/app_uuid.dart';
import '../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../core/presentation/controllers/base_controller.dart';
import '../../../modules/pet/pet_module.dart';
import '../../../modules/profile/profile_module.dart';

/// Busca la mascota del usuario para que lo acompañe en la carrera. Sin
/// usuario, `data` queda en `null` y no se muestra ninguna mascota.
class RunCompanionController extends BaseController<Pet> {
  final ExecuteGetUserAlreadyHaveAnAccountUseCase _getUserAction;
  final ExecuteEnsureUserPetUseCase _ensureUserPetAction;

  RunCompanionController({
    required this._getUserAction,
    required this._ensureUserPetAction,
    super.errorLogger,
  });

  Future<void> load() {
    return executeUseCase(_loadPet);
  }

  Future<void> _loadPet() async {
    final User? user = await _getUserAction(const NoParams());

    if (user == null) {
      setLoading(isLoading: false);
      return;
    }

    setData(await _ensurePet(user.id));
  }

  Future<Pet> _ensurePet(AppUuid userId) {
    final PetOption fallbackPet = kAvailablePets.first;

    return _ensureUserPetAction({
      EnsureUserPetDto.userIdKey: userId.value,
      EnsureUserPetDto.nameKey: fallbackPet.name,
      EnsureUserPetDto.breedKey: fallbackPet.breed,
      EnsureUserPetDto.imageAssetNameKey: fallbackPet.imagePath,
    });
  }
}
