import '../../../core/domain/types/app_uuid.dart';
import '../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../modules/pet/pet_module.dart';
import '../../../modules/profile/profile_module.dart';

/// Busca la mascota del usuario. Si aún no tiene, le asegura la primera de
/// [kAvailablePets]. Sin usuario devuelve `null`.
class UserPetLoader {
  final ExecuteGetUserAlreadyHaveAnAccountUseCase _getUserAction;
  final ExecuteEnsureUserPetUseCase _ensureUserPetAction;

  UserPetLoader({
    required this._getUserAction,
    required this._ensureUserPetAction,
  });

  Future<Pet?> load() async {
    final User? user = await _getUserAction(const NoParams());

    return user == null ? null : _ensurePet(user.id);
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
