import '../../../../../core/domain/errors/custom_error.dart';
import '../../../../../core/domain/types/app_uuid.dart';
import '../../../../../core/domain/use_cases/interfaces/structure_use_case.dart';
import '../../../../../core/presentation/controllers/base_controller.dart';
import '../../application/use_cases/feed_pet_use_case.dart';
import '../../application/use_cases/get_available_foods_use_case.dart';
import '../../domain/dtos/in/feed_pet_dto.dart';
import '../../domain/entities/pet_food.dart';
import '../../domain/entities/pet_progress.dart';
import '../constants/pet_constants.dart';

const String _errorPath = 'modules.pet.pet_core.feed_pet_controller';

/// Carga la comida que ofrece el botón «Alimentar» y alimenta a la mascota.
class FeedPetController extends BaseController<PetFood> {
  final ExecuteGetAvailableFoodsUseCase _getAvailableFoods;
  final ExecuteFeedPetUseCase _feedPet;

  String? _notice;

  FeedPetController({
    required this._getAvailableFoods,
    required this._feedPet,
    super.errorLogger,
  });

  /// Aviso que no es un error, como la falta de monedas.
  String? get notice => _notice;

  Future<void> load() {
    return executeUseCase(() async {
      final List<PetFood> foods = await _getAvailableFoods(const NoParams());

      if (foods.isEmpty) {
        throw CustomError.notFound(
          message: kPetStrings.noFoodAvailable,
          path: _errorPath,
        );
      }

      setData(foods.first);
    });
  }

  /// Alimenta con [food], o con la comida cargada si no se indica. Devuelve
  /// el progreso de la mascota, o `null` si no se pudo alimentar.
  Future<PetProgress?> feed({
    required AppUuid userId,
    required int coins,
    PetFood? food,
  }) async {
    final PetFood? chosenFood = food ?? data;

    if (chosenFood == null || isLoading) {
      return null;
    }

    if (coins < chosenFood.price) {
      _notice = kPetStrings.notEnoughCoins;
      notifyListeners();
      return null;
    }

    _notice = null;
    PetProgress? progress;

    await executeUseCase(() async {
      progress = await _feedPet({
        FeedPetDto.userIdKey: userId.value,
        FeedPetDto.foodIdKey: chosenFood.foodId,
      });
      setData(chosenFood);
    });

    return progress;
  }
}
