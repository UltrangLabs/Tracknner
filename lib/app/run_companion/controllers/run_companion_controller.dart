import '../../../core/presentation/controllers/base_controller.dart';
import '../../../modules/pet/pet_module.dart';
import '../../../modules/profile/profile_module.dart';
import '../services/user_pet_loader.dart';

/// Busca la mascota del usuario para que lo acompañe en la carrera. Sin
/// usuario, `data` queda en `null` y no se muestra ninguna mascota.
class RunCompanionController extends BaseController<Pet> {
  final UserPetLoader _userPetLoader;

  RunCompanionController({
    required ExecuteGetUserAlreadyHaveAnAccountUseCase getUserAction,
    required ExecuteEnsureUserPetUseCase ensureUserPetAction,
    super.errorLogger,
  }) : _userPetLoader = UserPetLoader(
         getUserAction: getUserAction,
         ensureUserPetAction: ensureUserPetAction,
       );

  Future<void> load() {
    return executeUseCase(_loadPet);
  }

  Future<void> _loadPet() async {
    final Pet? pet = await _userPetLoader.load();

    if (pet == null) {
      setLoading(isLoading: false);
      return;
    }

    setData(pet);
  }
}
