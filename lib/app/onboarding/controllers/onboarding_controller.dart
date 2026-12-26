import '../../../core/domain/types/app_uuid.dart';
import '../../../core/presentation/controllers/base_controller.dart';
import '../../../modules/pet/pet_module.dart';
import '../../../modules/profile/profile_module.dart';

/// Coordina el alta: crea el usuario en `profile` y, con su id, la mascota en
/// `pet`.
class OnboardingController extends BaseController<AppUuid> {
  final ExecuteCreateUserUseCase _createUserAction;
  final ExecuteEnsureUserPetUseCase _ensureUserPetAction;

  PetOption _chosenPet = kAvailablePets.first;

  OnboardingController({
    required this._createUserAction,
    required this._ensureUserPetAction,
  });

  PetOption get chosenPet => _chosenPet;

  void choosePet(String imagePath) {
    _chosenPet = kAvailablePets.firstWhere(
      (pet) => pet.imagePath == imagePath,
      orElse: () => kAvailablePets.first,
    );

    notifyListeners();
  }

  Future<void> submit({required String userName}) async {
    return executeUseCase(() => _registerUser(userName));
  }

  Future<void> _registerUser(String userName) async {
    final userId = await _createUserAction({CreateUserDto.nameKey: userName});
    await _adoptChosenPet(userId);
    setData(userId);
  }

  Future<void> _adoptChosenPet(AppUuid userId) async {
    await _ensureUserPetAction({
      EnsureUserPetDto.userIdKey: userId.value,
      EnsureUserPetDto.nameKey: _chosenPet.name,
      EnsureUserPetDto.breedKey: _chosenPet.breed,
      EnsureUserPetDto.imageAssetNameKey: _chosenPet.imagePath,
    });
  }
}
