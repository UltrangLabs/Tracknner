import '../../../../../core/domain/errors/custom_error.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/presentation/controllers/base_controller.dart';
import '../../../../profile/profile_module.dart';
import '../../application/use_cases/ensure_user_pet_use_case.dart';
import '../../application/use_cases/get_pet_food_catalog_use_case.dart';
import '../../domain/dtos/in/ensure_user_pet_dto.dart';
import '../../domain/entities/pet.dart';
import '../../domain/entities/pet_food.dart';
import '../constants/pet_constants.dart';
import '../constants/pet_options.dart';

const String _errorPath = 'modules.pet.pet_core.pet_screen_controller';

typedef PetScreenData = ({User user, Pet pet, List<PetFood> foods});

/// Junta el usuario, su mascota y el catálogo de comida de la pestaña
/// «Mascota».
class PetScreenController extends BaseController<PetScreenData> {
  final ExecuteGetUserAlreadyHaveAnAccountUseCase _getUser;
  final ExecuteEnsureUserPetUseCase _ensureUserPet;
  final ExecuteGetPetFoodCatalogUseCase _getPetFoodCatalog;

  PetScreenController({
    required this._getUser,
    required this._ensureUserPet,
    required this._getPetFoodCatalog,
    super.errorLogger,
  });

  Future<void> load() => executeUseCase(_loadScreenData);

  /// Vuelve a leer los datos sin pasar por la pantalla de carga, para no
  /// destruir lo que está abierto, como la celebración de subida de nivel.
  /// Si falla, recarga con [load], que muestra y registra el error.
  Future<void> refresh() async {
    try {
      setData(await _readScreenData());
    } catch (_) {
      await load();
    }
  }

  Future<void> _loadScreenData() async {
    setData(await _readScreenData());
  }

  Future<PetScreenData> _readScreenData() async {
    final User? user = await _getUser(const NoParams());

    if (user == null) {
      throw CustomError.notFound(
        message: kPetStrings.accountNotFound,
        path: _errorPath,
      );
    }

    final Pet pet = await _ensurePet(user);
    final List<PetFood> foods = await _getPetFoodCatalog(const NoParams());

    return (user: user, pet: pet, foods: foods);
  }

  Future<Pet> _ensurePet(User user) {
    final PetOption fallbackPet = kAvailablePets.first;

    return _ensureUserPet({
      EnsureUserPetDto.userIdKey: user.id.value,
      EnsureUserPetDto.nameKey: fallbackPet.name,
      EnsureUserPetDto.breedKey: fallbackPet.breed,
      EnsureUserPetDto.imageAssetNameKey: fallbackPet.imagePath,
    });
  }
}
